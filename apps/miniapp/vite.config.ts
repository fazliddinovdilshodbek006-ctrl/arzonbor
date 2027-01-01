import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

// The design panel (src/components/DesignPanel.tsx) is built only into Vercel
// preview deployments (each PR's link) and the local dev server, never into
// the live app. If VERCEL_ENV were missing, the panel is simply left out.
export default defineConfig(({ mode }) => ({
  plugins: [react()],
  server: { port: 5173 },
  define: {
    __DESIGN_PANEL__: JSON.stringify(process.env.VERCEL_ENV === 'preview' || mode === 'development'),
  },
}));
