// Tailwind CLI runs its own PostCSS pipeline (with bundled autoprefixer) when
// invoked via `npx tailwindcss`, so this file is only consulted if you ever
// switch to running PostCSS directly. Kept here so the toolchain is explicit.
module.exports = {
  plugins: {
    tailwindcss: {},
    autoprefixer: {}
  }
};
