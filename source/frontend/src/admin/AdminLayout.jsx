import { useEffect, useState } from 'react';
import { Link, NavLink, Outlet, useLocation, useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext.jsx';
import Icon from '../components/ui/Icon.jsx';
import LogoMark from '../components/ui/LogoMark.jsx';
import '../styles/admin.css';

const NHOM_MENU = [
  { tieuDe: null, muc: [
    { to: '/admin/tong-quan', nhan: 'Tổng quan', icon: 'dashboard' },
    { to: '/admin/don-hang', nhan: 'Đơn hàng', icon: 'receipt' },
  ] },
  { tieuDe: 'Sản phẩm', muc: [
    { to: '/admin/san-pham', nhan: 'Sản phẩm', icon: 'package' },
    { to: '/admin/danh-muc', nhan: 'Danh mục', icon: 'folder' },
    { to: '/admin/thuong-hieu', nhan: 'Thương hiệu', icon: 'tag' },
    { to: '/admin/ton-kho', nhan: 'Tồn kho', icon: 'layers' },
  ] },
  { tieuDe: 'Bán hàng', muc: [
    { to: '/admin/ma-giam-gia', nhan: 'Mã giảm giá', icon: 'ticket' },
    { to: '/admin/banner', nhan: 'Banner', icon: 'image' },
    { to: '/admin/danh-gia', nhan: 'Đánh giá', icon: 'chat' },
  ] },
  { tieuDe: 'Hệ thống', muc: [
    { to: '/admin/nguoi-dung', nhan: 'Người dùng', icon: 'users' },
    { to: '/admin/cai-dat', nhan: 'Cấu hình', icon: 'settings' },
  ] },
];

const TAT_CA_MUC = NHOM_MENU.flatMap((n) => n.muc.map((m) => ({ ...m, nhom: n.tieuDe })));

function chuCaiDau(ten = '') {
  const tu = ten.trim().split(/\s+/).filter(Boolean);
  if (!tu.length) return 'A';
  return (tu.length > 1 ? tu[0][0] + tu[tu.length - 1][0] : tu[0][0]).toUpperCase();
}

export default function AdminLayout() {
  const { nguoiDung, dangXuat } = useAuth();
  const navigate = useNavigate();
  const { pathname } = useLocation();
  const [mo, setMo] = useState(false);

  useEffect(() => { setMo(false); }, [pathname]);

  const thoat = () => {
    dangXuat();
    navigate('/');
  };

  const mucHienTai = TAT_CA_MUC.find((m) => pathname.startsWith(m.to));
  const tenHienThi = nguoiDung?.hoTen || nguoiDung?.email || 'Quản trị viên';

  return (
    <div className="admin-shell">
      <header className="admin-topbar">
        <button type="button" className="icon-btn" aria-label="Mở menu" aria-expanded={mo} onClick={() => setMo(true)}>
          <Icon name="menu" size={22} />
        </button>
        <Link to="/admin/tong-quan" className="admin-brand">
          <span className="logo-mark admin-logo-mark"><LogoMark /></span>
          <strong className="logo-text">Tech<span>Gear</span></strong>
          <span className="admin-brand-tag">Admin</span>
        </Link>
      </header>
      <div className={`admin-backdrop${mo ? ' is-open' : ''}`} onClick={() => setMo(false)} aria-hidden="true" />
      <aside className={`admin-sidebar${mo ? ' is-open' : ''}`} aria-label="Menu quản trị">
        <div className="admin-sidebar-head">
          <Link to="/admin/tong-quan" className="admin-brand">
            <span className="logo-mark admin-logo-mark"><LogoMark /></span>
            <span className="admin-brand-text">
              <strong className="logo-text">Tech<span>Gear</span></strong>
              <small>Trang quản trị</small>
            </span>
          </Link>
          <button type="button" className="icon-btn admin-sidebar-close" aria-label="Đóng menu" onClick={() => setMo(false)}>
            <Icon name="close" size={20} />
          </button>
        </div>
        <nav className="admin-nav">
          {NHOM_MENU.map((nhom) => (
            <div key={nhom.tieuDe || 'chinh'} className="admin-nav-group">
              {nhom.tieuDe && <p className="admin-nav-label">{nhom.tieuDe}</p>}
              {nhom.muc.map((m) => (
                <NavLink key={m.to} to={m.to}>
                  <Icon name={m.icon} size={19} />
                  <span>{m.nhan}</span>
                </NavLink>
              ))}
            </div>
          ))}
        </nav>
        <div className="admin-sidebar-foot">
          <Link to="/" className="admin-foot-link"><Icon name="store" size={18} /> Về cửa hàng</Link>
          <div className="admin-user-card">
            <span className="admin-avatar" aria-hidden="true">{chuCaiDau(nguoiDung?.hoTen || nguoiDung?.email)}</span>
            <span className="admin-user-info">
              <strong className="admin-user">{tenHienThi}</strong>
              <small>Quản trị viên</small>
            </span>
            <button type="button" className="icon-btn admin-logout" aria-label="Đăng xuất" title="Đăng xuất" onClick={thoat}>
              <Icon name="logout" size={18} />
            </button>
          </div>
        </div>
      </aside>
      <div className="admin-body">
        <header className="admin-header">
          <nav className="admin-breadcrumb" aria-label="Vị trí">
            <Icon name="dashboard" size={16} />
            <span>Quản trị</span>
            {mucHienTai?.nhom && mucHienTai.nhom !== mucHienTai.nhan && <><Icon name="chevronRight" size={14} /><span>{mucHienTai.nhom}</span></>}
            {mucHienTai && <><Icon name="chevronRight" size={14} /><strong>{mucHienTai.nhan}</strong></>}
          </nav>
          <div className="admin-header-actions">
            <a href="/" target="_blank" rel="noreferrer" className="btn btn-outline btn-sm">
              <Icon name="externalLink" size={16} /> Xem cửa hàng
            </a>
            <span className="admin-header-user">
              <span className="admin-avatar admin-avatar--sm" aria-hidden="true">{chuCaiDau(nguoiDung?.hoTen || nguoiDung?.email)}</span>
              <span>{tenHienThi}</span>
            </span>
          </div>
        </header>
        <main className="admin-main">
          <Outlet />
        </main>
      </div>
    </div>
  );
}
