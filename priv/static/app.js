// Aperture launcher page: LiveView client. No build step: Phoenix and
// LiveView come as globals from /assets/vendor.
(() => {
  const Hooks = {};

  // Chat composer: Enter sends (Shift+Enter is a new line), pasted images go
  // to the upload (previewed before sending), the field clears once sent.
  Hooks.ChatInput = {
    mounted() {
      this.el.focus();
      this.el.addEventListener("keydown", (e) => {
        if (e.key === "Enter" && !e.shiftKey && !e.isComposing) {
          e.preventDefault();
          this.el.form.requestSubmit();
        }
      });
      this.el.addEventListener("input", () => this.grow());
      this.el.addEventListener("paste", (e) => {
        const files = [...(e.clipboardData?.files || [])].filter((f) => f.type.startsWith("image/"));
        if (files.length) {
          e.preventDefault();
          this.upload("images", files);
        }
      });
      this.handleEvent("chat:sent", () => {
        this.el.value = "";
        this.grow();
        this.el.focus();
      });
    },
    grow() {
      this.el.style.height = "auto";
      this.el.style.height = Math.min(this.el.scrollHeight, 160) + "px";
      this.el.style.overflowY = this.el.scrollHeight > 160 ? "auto" : "hidden";
    },
  };

  // Chat history: start at the bottom; follow new messages unless the
  // operator scrolled up to read.
  Hooks.ChatScroll = {
    mounted() {
      this.stick = true;
      this.el.addEventListener("scroll", () => {
        this.stick = this.el.scrollHeight - this.el.scrollTop - this.el.clientHeight < 60;
      });
      this.bottom();
      // images load after the patch and push the content down
      this.el.addEventListener("load", () => this.stick && this.bottom(), true);
    },
    updated() {
      if (this.stick) this.bottom();
    },
    bottom() {
      this.el.scrollTop = this.el.scrollHeight;
    },
  };

  const csrf = document.querySelector("meta[name='csrf-token']").getAttribute("content");
  const liveSocket = new LiveView.LiveSocket("/live", Phoenix.Socket, {
    params: { _csrf_token: csrf },
    hooks: Hooks,
  });
  liveSocket.connect();
  window.liveSocket = liveSocket;
})();
