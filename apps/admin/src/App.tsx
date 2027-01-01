import { BrowserRouter, Navigate, Route, Routes } from 'react-router-dom';
import { AdminAuthProvider, useAdminAuth } from './state/AdminAuthContext.js';
import { useTableLabels } from './components/useTableLabels.js';
import { Sidebar } from './components/Sidebar.js';
import { Login } from './pages/Login.js';
import { Dashboard } from './pages/Dashboard.js';
import { Stores } from './pages/Stores.js';
import { Catalog } from './pages/Catalog.js';
import { PriceMatrix } from './pages/PriceMatrix.js';
import { NameReview } from './pages/NameReview.js';
import { Dictionary } from './pages/Dictionary.js';
import { Import } from './pages/Import.js';
import { Merges } from './pages/Merges.js';
import { Partners } from './pages/Partners.js';
import { Users } from './pages/Users.js';
import { PartnerPanel } from './partner/PartnerPanel.js';

function ProtectedLayout({ children }: { children: React.ReactNode }) {
  const { isAuthenticated } = useAdminAuth();
  useTableLabels();
  if (!isAuthenticated) return <Navigate to="/login" replace />;
  return (
    <div className="admin-shell">
      <Sidebar />
      {children}
    </div>
  );
}

function AppRoutes() {
  return (
    <Routes>
      <Route path="/login" element={<Login />} />
      <Route path="/hamkor" element={<PartnerPanel />} />
      <Route path="/" element={<ProtectedLayout><Dashboard /></ProtectedLayout>} />
      <Route path="/stores" element={<ProtectedLayout><Stores /></ProtectedLayout>} />
      <Route path="/catalog" element={<ProtectedLayout><Catalog /></ProtectedLayout>} />
      <Route path="/prices" element={<ProtectedLayout><PriceMatrix /></ProtectedLayout>} />
      <Route path="/names" element={<ProtectedLayout><NameReview /></ProtectedLayout>} />
      <Route path="/import" element={<ProtectedLayout><Import /></ProtectedLayout>} />
      <Route path="/merges" element={<ProtectedLayout><Merges /></ProtectedLayout>} />
      <Route path="/partners" element={<ProtectedLayout><Partners /></ProtectedLayout>} />
      <Route path="/users/*" element={<ProtectedLayout><Users /></ProtectedLayout>} />
      <Route path="/dictionary" element={<ProtectedLayout><Dictionary /></ProtectedLayout>} />
    </Routes>
  );
}

export function App() {
  return (
    <AdminAuthProvider>
      <BrowserRouter>
        <AppRoutes />
      </BrowserRouter>
    </AdminAuthProvider>
  );
}
