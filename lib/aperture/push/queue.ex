defmodule Aperture.Push.Queue do
  @moduledoc "SQLite outbox owned by Store. No network calls, message bodies or attachment paths."
  alias Exqlite.Sqlite3
  import Aperture.Store, only: [run: 3]

  # The provider gets only the time left until this same deadline.
  @lifetime_seconds 12 * 60 * 60

  def call(db, :init) do
    Sqlite3.execute(db, """
    CREATE TABLE IF NOT EXISTS push_devices (
      id INTEGER PRIMARY KEY AUTOINCREMENT, endpoint TEXT NOT NULL UNIQUE,
      p256dh TEXT NOT NULL, auth TEXT NOT NULL
    );
    CREATE TABLE IF NOT EXISTS push_pending (
      device INTEGER NOT NULL, message INTEGER NOT NULL, due INTEGER NOT NULL,
      expires INTEGER NOT NULL, attempts INTEGER NOT NULL DEFAULT 0,
      PRIMARY KEY (device, message)
    );
    """)
  end

  def call(db, {:enable, sub}) do
    run(
      db,
      """
        INSERT INTO push_devices(endpoint,p256dh,auth) VALUES (?1,?2,?3)
        ON CONFLICT(endpoint) DO UPDATE SET p256dh=excluded.p256dh, auth=excluded.auth
      """,
      [sub.endpoint, sub.p256dh, sub.auth]
    )

    :ok
  end

  def call(db, {:disable, endpoint}) do
    run(db, "DELETE FROM push_devices WHERE endpoint=?1", [endpoint])
    cleanup(db)
  end

  def call(db, {:registered, endpoint}) do
    run(db, "SELECT 1 FROM push_devices WHERE endpoint=?1", [endpoint]) == [[1]]
  end

  def call(db, {:enqueue, id}) do
    # Give an already-visible conversation time to acknowledge the message.
    run(
      db,
      """
        INSERT OR IGNORE INTO push_pending(device,message,due,expires)
        SELECT id,?1,unixepoch()+2,unixepoch()+?2 FROM push_devices
      """,
      [id, @lifetime_seconds]
    )

    if Sqlite3.changes(db) != {:ok, 0}, do: GenServer.cast(Aperture.Push.Worker, :wake)
    :ok
  end

  def call(db, {:next, now}) do
    run(
      db,
      """
        DELETE FROM push_pending WHERE expires <= ?1 OR NOT EXISTS (
          SELECT 1 FROM messages m WHERE m.id=push_pending.message AND m.to_agent='operator'
          AND m.acked_at IS NULL AND m.id > (SELECT coalesce(max(through_id),0)
            FROM chat_archives WHERE viewer='operator' AND peer=m.from_agent))
      """,
      [now]
    )

    case run(
           db,
           """
             SELECT p.due,p.message,p.device,p.expires,p.attempts,m.from_agent,d.endpoint,d.p256dh,d.auth
             FROM push_pending p JOIN push_devices d ON d.id=p.device JOIN messages m ON m.id=p.message
             ORDER BY p.due,p.message,p.device LIMIT 1
           """,
           []
         ) do
      [] ->
        :idle

      [[due | _]] when due > now ->
        {:wait, due - now}

      [[_, id, device, expires, attempts, agent, endpoint, dh, auth]] ->
        %{
          id: id,
          device: device,
          expires: expires,
          attempts: attempts,
          agent: agent,
          endpoint: endpoint,
          p256dh: dh,
          auth: auth
        }
    end
  end

  def call(db, {:finish, job, :gone, _}) do
    run(db, "DELETE FROM push_devices WHERE id=?1 AND auth=?2", [job.device, job.auth])
    cleanup(db)
  end

  def call(db, {:finish, job, :retry, now}) do
    delay = min(5 * Integer.pow(2, min(job.attempts, 5)), 120)

    run(
      db,
      """
        UPDATE push_pending SET attempts=attempts+1,due=min(?3,expires)
        WHERE device=?1 AND message=?2
      """,
      [job.device, job.id, now + delay]
    )

    :ok
  end

  def call(db, {:finish, job, _result, _now}) do
    run(db, "DELETE FROM push_pending WHERE device=?1 AND message=?2", [job.device, job.id])
    :ok
  end

  defp cleanup(db) do
    run(db, "DELETE FROM push_pending WHERE device NOT IN (SELECT id FROM push_devices)", [])
    :ok
  end
end
