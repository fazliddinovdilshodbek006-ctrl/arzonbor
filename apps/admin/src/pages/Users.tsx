import { NavLink, Route, Routes } from 'react-router-dom';
import { Overview } from './users/Overview.js';
import { UserList } from './users/UserList.js';
import { UserDetail } from './users/UserDetail.js';
import { Broadcast } from './users/Broadcast.js';
import { Inbox } from './users/Inbox.js';
import { Support } from './users/Support.js';

const TABS = [
  ['/users', 'Umumiy', true],
  ['/users/list', "Ro'yxat", false],
  ['/users/support', 'Yordam', false],
  ['/users/message', 'Xabar yuborish', false],
  ['/users/inbox', 'Botga yozganlar', false],
] as const;

/** Test week: who uses the app, from where, what they look for; messages from the bot. */
export function Users() {
  return (
    <div className="main-content">
      <h1 style={{ fontSize: 20, fontWeight: 900, margin: 0 }}>Foydalanuvchilar</h1>
      <div className="mon-tabs">
        {TABS.map(([to, label, end]) => (
          <NavLink key={to} to={to} end={end} className={({ isActive }) => `mon-tab${isActive ? ' on' : ''}`}>
            {label}
          </NavLink>
        ))}
      </div>
      <Routes>
        <Route index element={<Overview />} />
        <Route path="list" element={<UserList />} />
        <Route path="message" element={<Broadcast />} />
        <Route path="inbox" element={<Inbox />} />
        <Route path="support" element={<Support />} />
        <Route path="support/:telegramId" element={<Support />} />
        <Route path=":id" element={<UserDetail />} />
      </Routes>
    </div>
  );
}
