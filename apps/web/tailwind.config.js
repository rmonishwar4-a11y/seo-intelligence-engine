/** @type {import('tailwindcss').Config} */
module.exports = {
  darkMode: 'class',
  content: ['./apps/web/index.html', './apps/web/src/**/*.{ts,tsx}'],
  theme: {
    extend: {
      colors: {
        canvas: '#f7f8fa',
        ink: '#111827',
        brand: '#5b5cf0',
      },
      boxShadow: {
        surface: '0 1px 2px rgba(16,24,40,.03), 0 8px 24px rgba(16,24,40,.04)',
      },
    },
  },
  plugins: [],
};
