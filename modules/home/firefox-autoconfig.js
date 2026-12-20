// Appended to mozilla.cfg by the nixpkgs Firefox wrapper (extraPrefsFiles);
// runs with chrome privileges at startup.

// Ctrl+/ runs Firefox's built-in "Search tabs" (Browser:SearchTabs, also
// Ctrl+Shift+A). Captured on the chrome window, so it wins over page shortcuts.
Services.obs.addObserver(function (win) {
  win.addEventListener(
    "keydown",
    function (event) {
      if (
        event.code === "Slash" &&
        event.ctrlKey &&
        !event.shiftKey &&
        !event.altKey &&
        !event.metaKey
      ) {
        event.preventDefault();
        event.stopPropagation();
        win.document.getElementById("Browser:SearchTabs").doCommand();
      }
    },
    true
  );
}, "browser-delayed-startup-finished");
