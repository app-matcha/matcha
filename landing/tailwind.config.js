module.exports = {
  content: [
    "./src/**/*.{html,js,ts,jsx,tsx}",
    "app/**/*.{ts,tsx}",
    "components/**/*.{ts,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        // Matcha brand palette (from design.md)
        matcha: {
          orange: "#FF6B35",
          "orange-dark": "#e85f2d",
          mint: "#2EC4B6",
          yellow: "#FFD166",
          "yellow-dark": "#e0a72e",
          ink: "#1A1A1A",
        },
        // Clean, simple color names
        "black": "var(--color-black)",
        "boulder": "var(--color-boulder)",
        "dusty-gray": "var(--color-dusty-gray)",
        "gallery": "var(--color-gallery)",
        "silver-chalice": "var(--color-silver-chalice)",
        "white": "var(--color-white)",
        "wild-sand": "var(--color-wild-sand)",
        border: "hsl(var(--border))",
        input: "hsl(var(--input))",
        ring: "hsl(var(--ring))",
        background: "hsl(var(--background))",
        foreground: "hsl(var(--foreground))",
        primary: {
          DEFAULT: "hsl(var(--primary))",
          foreground: "hsl(var(--primary-foreground))",
        },
        secondary: {
          DEFAULT: "hsl(var(--secondary))",
          foreground: "hsl(var(--secondary-foreground))",
        },
        destructive: {
          DEFAULT: "hsl(var(--destructive))",
          foreground: "hsl(var(--destructive-foreground))",
        },
        muted: {
          DEFAULT: "hsl(var(--muted))",
          foreground: "hsl(var(--muted-foreground))",
        },
        accent: {
          DEFAULT: "hsl(var(--accent))",
          foreground: "hsl(var(--accent-foreground))",
        },
        popover: {
          DEFAULT: "hsl(var(--popover))",
          foreground: "hsl(var(--popover-foreground))",
        },
        card: {
          DEFAULT: "hsl(var(--card))",
          foreground: "hsl(var(--card-foreground))",
        },
      },
      fontFamily: {
        // Matcha brand fonts (from design.md)
        poppins: ["Poppins", "sans-serif"],
        baloo: ['"Baloo 2"', "cursive"],
        // Clean, simple font names
        "inter": ["Inter", "sans-serif"],
        "inter-medium": ["Inter", "sans-serif"],
        "inter-semibold": ["Inter", "sans-serif"],
        "inter-bold": ["Inter", "sans-serif"],
        "button": ["Inter", "sans-serif"],
        "heading-1": ["Inter", "sans-serif"],
        "heading-2": ["Inter", "sans-serif"],
        "heading-3": ["Inter", "sans-serif"],
        "input": ["Inter", "sans-serif"],
        sans: [
          "Inter",
          "ui-sans-serif",
          "system-ui",
          "sans-serif",
          '"Apple Color Emoji"',
          '"Segoe UI Emoji"',
          '"Segoe UI Symbol"',
          '"Noto Color Emoji"',
        ],
      },
      borderRadius: {
        lg: "var(--radius)",
        md: "calc(var(--radius) - 2px)",
        sm: "calc(var(--radius) - 4px)",
      },
      keyframes: {
        "accordion-down": {
          from: { height: "0" },
          to: { height: "var(--radix-accordion-content-height)" },
        },
        "accordion-up": {
          from: { height: "var(--radix-accordion-content-height)" },
          to: { height: "0" },
        },
        bob: {
          "0%, 100%": { transform: "translateY(0) rotate(var(--r, 0deg))" },
          "50%": { transform: "translateY(-10px) rotate(var(--r, 0deg))" },
        },
        "pop-in": {
          from: { transform: "scale(.6)", opacity: "0" },
          to: { transform: "scale(1)", opacity: "1" },
        },
        rise: {
          from: { transform: "translateY(24px)", opacity: "0" },
          to: { transform: "translateY(0)", opacity: "1" },
        },
      },
      animation: {
        "accordion-down": "accordion-down 0.2s ease-out",
        "accordion-up": "accordion-up 0.2s ease-out",
        bob: "bob 3.5s ease-in-out infinite",
        "pop-in": "pop-in .4s cubic-bezier(.2,.8,.3,1.2) both",
        rise: "rise .7s cubic-bezier(0.22,1,0.36,1) both",
      },
    },
    container: { center: true, padding: "2rem", screens: { "2xl": "1400px" } },
  },
  plugins: [],
  darkMode: ["class"],
};
