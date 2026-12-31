import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';
import tailwindcss from '@tailwindcss/vite';

export default defineConfig(({ command, mode }) => {
  // Some host/container environments pre-set NODE_ENV=development globally.
  // Vite computes config.isProduction solely from process.env.NODE_ENV === 'production',
  // so without this guard `vite build` bundles React's dev runtime and jsxDEV paths.
  if (command === 'build' && mode === 'production' && process.env.NODE_ENV !== 'production') {
    process.env.NODE_ENV = 'production';
  }

  return {
    plugins: [react(), tailwindcss()],
    server: {
      host: '0.0.0.0',
      port: 3000,
      allowedHosts: true,
    },
    preview: {
      host: '0.0.0.0',
      port: 3000,
    },
  };
});
