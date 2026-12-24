// Aperture launcher page: LiveView client. No build step: Phoenix and
// LiveView come as globals from /assets/vendor.
(() => {
  const Hooks = {};
  const phone = window.matchMedia("(max-width: 700px)");

  // Chat composer: Enter sends (Shift+Enter is a new line), pasted images go
  // to the upload (previewed before sending), the field clears once sent.
  // The text is a draft per conversation: switching agents saves it and
  // brings back the other one's (the server never sees unsent text).
  const drafts = {};
  Hooks.ChatInput = {
    mounted() {
      this.agent = this.el.dataset.agent;
      this.el.value = drafts[this.agent] || "";
      this.desktopHint = this.el.placeholder;
      // The on-screen keyboard can pan and resize only the visual viewport.
      this.fit = () => {
        const viewport = window.visualViewport;
        const style = document.documentElement.style;
        if (phone.matches && viewport) {
          style.setProperty("--chat-top", viewport.offsetTop + "px");
          style.setProperty("--chat-height", viewport.height + "px");
        }
        this.el.placeholder = phone.matches ? "Message…" : this.desktopHint;
        this.grow();
      };
      window.visualViewport?.addEventListener("resize", this.fit);
      window.visualViewport?.addEventListener("scroll", this.fit);
      phone.addEventListener("change", this.fit);
      this.fit();
      if (!phone.matches) this.el.focus();
      this.el.addEventListener("keydown", (e) => {
        if (e.key === "Enter" && !e.shiftKey && !e.isComposing) {
          e.preventDefault();
          this.el.form.requestSubmit();
        }
      });
      this.el.addEventListener("input", () => {
        drafts[this.agent] = this.el.value;
        this.grow();
      });
      this.el.addEventListener("paste", (e) => {
        const files = [...(e.clipboardData?.files || [])].filter((f) => f.type.startsWith("image/"));
        if (files.length) {
          e.preventDefault();
          this.upload("images", files);
        }
      });
      this.handleEvent("chat:sent", ({ agent }) => {
        delete drafts[agent];
        if (agent !== this.agent) return;
        this.el.value = "";
        this.grow();
        this.el.focus();
      });
    },
    updated() {
      // phx-update="ignore" keeps the text; data-agent still follows the conversation
      if (this.el.dataset.agent === this.agent) return;
      drafts[this.agent] = this.el.value;
      this.agent = this.el.dataset.agent;
      this.el.value = drafts[this.agent] || "";
      this.grow();
      if (!phone.matches) this.el.focus();
    },
    destroyed() {
      window.visualViewport?.removeEventListener("resize", this.fit);
      window.visualViewport?.removeEventListener("scroll", this.fit);
      phone.removeEventListener("change", this.fit);
      document.documentElement.style.removeProperty("--chat-top");
      document.documentElement.style.removeProperty("--chat-height");
    },
    grow() {
      this.el.style.height = "auto";
      this.el.style.height = Math.min(this.el.scrollHeight, 160) + "px";
      const cap = phone.matches ? this.el.clientHeight : 160;
      this.el.style.overflowY = this.el.scrollHeight > cap ? "auto" : "hidden";
    },
  };

  // Chat history: start at the bottom; follow new messages unless the
  // operator scrolled up to read; loading older ones keeps the view in place.
  Hooks.ChatScroll = {
    mounted() {
      this.stick = true;
      this.el.addEventListener("scroll", () => {
        this.stick = this.el.scrollHeight - this.el.scrollTop - this.el.clientHeight < 60;
      });
      this.el.addEventListener("click", (e) => {
        if (e.target.closest("#chat-older")) this.fromBottom = this.el.scrollHeight - this.el.scrollTop;
      });
      this.observer = new MutationObserver(() => this.settle());
      this.observer.observe(this.el, { childList: true, subtree: true });
      // Keep the latest reply above the keyboard unless reading older history.
      this.resize = new ResizeObserver(() => {
        if (phone.matches && this.stick) this.bottom();
      });
      this.resize.observe(this.el);
      this.bottom();
      // images load after the patch and push the content down
      this.el.addEventListener("load", () => this.stick && this.bottom(), true);
    },
    destroyed() {
      this.observer.disconnect();
      this.resize.disconnect();
    },
    settle() {
      if (this.fromBottom !== undefined) {
        this.el.scrollTop = this.el.scrollHeight - this.fromBottom;
        this.fromBottom = undefined;
      } else if (this.stick) {
        this.bottom();
      }
    },
    bottom() {
      this.el.scrollTop = this.el.scrollHeight;
    },
  };

  // Subscription keys stay with PushManager and the authenticated LiveView.
  // No permission prompt or new subscription until a user gesture.
  Hooks.Notifier = {
    mounted() {
      this.button = this.el.querySelector("button");
      this.status = this.el.querySelector("[role=status]");
      this.button.addEventListener("click", () => this.toggle());

      if ("serviceWorker" in navigator) {
        this.registration = navigator.serviceWorker.register("/sw.js")
          .then(() => navigator.serviceWorker.ready).catch(() => null);
        this.onMessage = (e) => {
          if (e.data?.type !== "open-chat") return;
          this.pushEvent("chat_open", { agent: e.data.agent }).catch(() => {
            location.assign("/?chat=" + encodeURIComponent(e.data.agent));
          });
        };
        navigator.serviceWorker.addEventListener("message", this.onMessage);
      }
      this.refresh();

      this.handleEvent("unread", ({ total }) => {
        if (!("setAppBadge" in navigator)) return;
        (total > 0 ? navigator.setAppBadge(total) : navigator.clearAppBadge()).catch(() => {});
      });

      this.handleEvent("chat:incoming", (m) => this.notify(m));

      // an open conversation only counts as read while the operator can see it
      const report = this.report = () => this.reportVisibility();
      document.addEventListener("visibilitychange", report);
      window.addEventListener("focus", report);
      window.addEventListener("blur", report);
      this.reportVisibility(true);
    },
    destroyed() {
      document.removeEventListener("visibilitychange", this.report);
      window.removeEventListener("focus", this.report);
      window.removeEventListener("blur", this.report);
      navigator.serviceWorker?.removeEventListener("message", this.onMessage);
    },
    // a rejoin starts the server side over (not visible): tell it again
    reconnected() {
      this.reportVisibility(true);
      this.refresh();
    },
    reportVisibility(force = false) {
      const visible = document.visibilityState === "visible" && document.hasFocus();
      if (force || visible !== this.visible) {
        this.visible = visible;
        this.pushEvent("visibility", { visible });
      }
    },
    show(active, message = "") {
      this.active = active;
      this.button.disabled = false;
      this.button.hidden = false;
      this.button.textContent = active ? "Disable notifications" : "Enable notifications";
      this.status.textContent = message;
    },
    async refresh() {
      this.button.hidden = true;
      this.status.textContent = "";
      if (!("Notification" in window)) {
        if (this.el.dataset.key) this.status.textContent = "On iPhone, open Aperture from the Home Screen for alerts.";
        return;
      }
      if (Notification.permission === "denied") {
        this.status.textContent = "Notifications blocked. Allow them in Settings, then reopen Aperture.";
        return;
      }
      if (!this.el.dataset.key) {
        this.active = false;
        this.button.textContent = "Enable notifications";
        this.button.hidden = Notification.permission !== "default";
        this.button.title = "Alerts only while the page is open";
        return;
      }
      this.manager = (await this.registration)?.pushManager;
      if (!this.manager) {
        this.status.textContent = "Push unavailable. On iPhone, install to Home Screen first.";
        return;
      }
      try {
        const sub = await this.manager.getSubscription();
        const reply = sub && await this.pushEvent("push_status", { endpoint: sub.endpoint });
        this.show(!!reply?.active);
      } catch {
        this.status.textContent = "Cannot check alerts. Reconnect to retry.";
      }
    },
    async toggle() {
      this.button.disabled = true;
      try {
        if (!this.active) {
          const allowed = await Notification.requestPermission();
          if (allowed !== "granted" || !this.el.dataset.key) return await this.refresh();
        }
        const old = await this.manager.getSubscription();
        if (this.active) {
          if (old) {
            const reply = await this.pushEvent("push_disable", { endpoint: old.endpoint });
            if (!reply.ok) throw new Error();
            this.active = false;
            await old.unsubscribe();
          }
          this.show(false);
        } else {
          if (old) await old.unsubscribe();
          const base64 = this.el.dataset.key.replace(/-/g, "+").replace(/_/g, "/");
          const sub = await this.manager.subscribe({
            userVisibleOnly: true,
            applicationServerKey: Uint8Array.from(atob(base64), c => c.charCodeAt(0)),
          });
          const reply = await this.pushEvent("push_enable", { subscription: sub.toJSON() });
          if (!reply.ok) {
            await sub.unsubscribe();
            throw new Error();
          }
          this.show(true);
        }
      } catch {
        this.show(this.active, "Could not change notifications. Check permission and connection, then retry.");
      } finally {
        this.button.disabled = false;
      }
    },
    async notify({ id, agent }) {
      if (this.el.dataset.key) return;
      if (!("Notification" in window) || Notification.permission !== "granted") return;
      if (document.visibilityState === "visible" && document.hasFocus()) return;
      const title = "Aperture", body = "New message";
      const opts = { body, tag: `msg-${id}`, data: { agent }, icon: "/icons/icon-192.png" };
      const reg = "serviceWorker" in navigator && (await navigator.serviceWorker.getRegistration());
      if (reg) return reg.showNotification(title, opts);
      const n = new Notification(title, opts);
      n.onclick = () => { window.focus(); this.pushEvent("chat_open", { agent }); n.close(); };
    },
  };

  const csrf = document.querySelector("meta[name='csrf-token']").getAttribute("content");
  const liveSocket = new LiveView.LiveSocket("/live", Phoenix.Socket, {
    // Rejoin using the visible conversation, not a stale notification URL.
    // The socket handshake has no view element; never pass a draft or submit.
    params: (view) => {
      const params = { _csrf_token: csrf };
      if (view && phone.matches) params.resume_chat = view.querySelector("#chat-input")?.dataset.agent || "";
      return params;
    },
    hooks: Hooks,
  });
  liveSocket.connect();
  window.liveSocket = liveSocket;
})();
