/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,jsx}'],
  theme: {
    extend: {
      colors: {
        primary: {
          DEFAULT: '#3B6D11',
          medium: '#639922',
          light: '#97C459',
          surface: '#EAF3DE',
          dark: '#2C5F2D',
        },
        danger: '#E24B4A',
      },
      fontFamily: {
        sans: ['Inter', 'DM Sans', 'system-ui', 'sans-serif'],
      },
    },
  },
  plugins: [],
}
