(function () {
  const root = document.documentElement;
  const toggles = document.querySelectorAll(".hextra-theme-toggle");

  function isDark() {
    return root.classList.contains("dark");
  }

  function applyTheme(dark) {
    const theme = dark ? "dark" : "light";
    setTheme(theme);
    toggles.forEach((button) => button.setAttribute("aria-pressed", String(dark)));

    try {
      localStorage.setItem("color-theme", theme);
    } catch {
      // The theme can still change when browser storage is blocked.
    }
  }

  applyTheme(isDark());
  toggles.forEach((button) => {
    button.addEventListener("click", () => applyTheme(!isDark()));
  });
})();
