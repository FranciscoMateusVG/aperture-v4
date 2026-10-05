defmodule Aperture.Store do
  @moduledoc """
  Durable message log (SQLite). The only place messages are stored.

  A message is stored before it is pushed and stays "unacked" until the
  recipient's client acks it. Unacked messages are replayed, in id order,
  every time the recipient connects.
  """
  use GenServer

  alias Exqlite.Sqlite3

  @type message :: %{id: integer(), from: String.t(), to: String.t(), body: String.t()}

  def start_link(opts), do: GenServer.start_link(__MODULE__, opts, name: __MODULE__)

  @spec insert(String.t(), String.t(), String.t()) :: {:ok, message()}
  def insert(from, to, body), do: GenServer.call(__MODULE__, {:insert, from, to, body})

  @doc "Marks a message as acked, only if it belongs to `agent`."
  @spec ack(integer(), String.t()) :: :ok
  def ack(id, agent), do: GenServer.call(__MODULE__, {:ack, id, agent})

  @spec unacked(String.t()) :: [message()]
  def unacked(agent), do: GenServer.call(__MODULE__, {:unacked, agent})

  @impl true
  def init(opts) do
    path = Keyword.fetch!(opts, :path)
    File.mkdir_p!(Path.dirname(path))
    {:ok, db} = Sqlite3.open(path)
    :ok = Sqlite3.execute(db, "PRAGMA journal_mode=WAL")

    :ok =
      Sqlite3.execute(db, """
      CREATE TABLE IF NOT EXISTS messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        from_agent TEXT NOT NULL,
        to_agent TEXT NOT NULL,
        body TEXT NOT NULL,
        inserted_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
        acked_at TEXT
      )
      """)

    :ok =
      Sqlite3.execute(
        db,
        "CREATE INDEX IF NOT EXISTS messages_unacked ON messages (to_agent, id) WHERE acked_at IS NULL"
      )

    {:ok, %{db: db}}
  end

  @impl true
  def handle_call({:insert, from, to, body}, _from, %{db: db} = state) do
    run(db, "INSERT INTO messages (from_agent, to_agent, body) VALUES (?1, ?2, ?3)", [
      from,
      to,
      body
    ])

    {:ok, id} = Sqlite3.last_insert_rowid(db)
    {:reply, {:ok, %{id: id, from: from, to: to, body: body}}, state}
  end

  def handle_call({:ack, id, agent}, _from, %{db: db} = state) do
    run(
      db,
      "UPDATE messages SET acked_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') " <>
        "WHERE id = ?1 AND to_agent = ?2 AND acked_at IS NULL",
      [id, agent]
    )

    {:reply, :ok, state}
  end

  def handle_call({:unacked, agent}, _from, %{db: db} = state) do
    rows =
      run(
        db,
        "SELECT id, from_agent, to_agent, body FROM messages " <>
          "WHERE to_agent = ?1 AND acked_at IS NULL ORDER BY id",
        [agent]
      )

    {:reply,
     Enum.map(rows, fn [id, from, to, body] -> %{id: id, from: from, to: to, body: body} end),
     state}
  end

  @impl true
  def terminate(_reason, %{db: db}), do: Sqlite3.close(db)

  defp run(db, sql, args) do
    {:ok, stmt} = Sqlite3.prepare(db, sql)

    try do
      :ok = Sqlite3.bind(stmt, args)
      {:ok, rows} = Sqlite3.fetch_all(db, stmt)
      rows
    after
      Sqlite3.release(db, stmt)
    end
  end
end
