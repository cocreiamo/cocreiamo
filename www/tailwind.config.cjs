/** cocreiamo.com — minimal presence page.
    Production palette (Poppins, near-black header, light footer). */
module.exports = {
    content: ["./src/**/*.{njk,md,html}"],
    theme: {
        extend: {
            colors: {
                ink: "#0f0f0f",
                muted: "#6b6b6b",
                accent: "#0040cc",
                paper: "#ffffff",
                rule: "#e2e2e2",
                header: "#0a0a0a",
                footer: "#f5f5f5",
            },
            fontFamily: {
                display: ["Poppins", "system-ui", "sans-serif"],
                sans: [
                    "system-ui",
                    "-apple-system",
                    "BlinkMacSystemFont",
                    '"Segoe UI"',
                    "Roboto",
                    "Helvetica",
                    "sans-serif",
                ],
            },
        },
    },
    plugins: [],
};
