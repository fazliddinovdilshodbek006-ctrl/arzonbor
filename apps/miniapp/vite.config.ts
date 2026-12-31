import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

// The design panel (src/components/DesignPanel.tsx) is built only into Vercel
// preview deployments (each PR's link) and local dev, never into the live app.
const designPanel = process.env.VERCEL_ENV === 'preview' || process.env.VERCEL_ENV === undefined;

export default defineConfig({
  plugins: [react()],
  server: { port: 5173 },
  define: {
    __DESIGN_PANEL__: JSON.stringify(designPanel),
  },
});
