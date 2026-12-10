(() => {
    const key = "wxn.theme";
    const root = document.documentElement;

    function applyTheme(theme) {
        root.dataset.theme = theme;
        document.querySelector('meta[name="theme-color"]').content = theme === "dark" ? "#07111e" : "#f2f6fd";
        const button = document.querySelector(".theme-toggle");
        if (button) {
            const label = theme === "dark" ? "Ativar tema claro" : "Ativar tema escuro";
            button.setAttribute("aria-label", label);
            button.title = label;
        }
    }

    const savedTheme = localStorage.getItem(key);
    applyTheme(savedTheme === "light" ? "light" : "dark");

    document.addEventListener("DOMContentLoaded", () => {
        const button = document.querySelector(".theme-toggle");
        applyTheme(root.dataset.theme);
        button.addEventListener("click", () => {
            const theme = root.dataset.theme === "dark" ? "light" : "dark";
            localStorage.setItem(key, theme);
            applyTheme(theme);
        });
    });
})();
