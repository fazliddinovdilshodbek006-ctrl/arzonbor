import React from 'react';
import ReactDOM from 'react-dom/client';
import { App } from './App.js';
import './fonts.css';
import './tokens.css';
import { applyDesignPrefs } from './designPrefs.js';

applyDesignPrefs();

ReactDOM.createRoot(document.getElementById('root')!).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>,
);
