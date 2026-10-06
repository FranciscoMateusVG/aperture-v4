// Aperture launcher page: LiveView client. No build step: Phoenix and
// LiveView come as globals from /assets/vendor.
(() => {
  const Hooks = {};
  window.ApertureHooks = Hooks;

  const csrf = document.querySelector("meta[name='csrf-token']").getAttribute("content");
  const liveSocket = new LiveView.LiveSocket("/live", Phoenix.Socket, {
    params: { _csrf_token: csrf },
    hooks: Hooks,
  });
  liveSocket.connect();
  window.liveSocket = liveSocket;
})();
