/**
 * Biểu tượng chữ "T" của TechGear (khớp favicon.svg). Dùng chung cho header cửa hàng và trang quản trị.
 * Màu do CSS bên ngoài quyết định: nền ở .logo-mark, chữ T theo currentColor, chấm theo .logo-dot.
 */
export default function LogoMark() {
  return (
    <svg viewBox="0 0 32 32" aria-hidden="true">
      <path d="M8 9.5h16v3.4h-6.2V24h-3.6V12.9H8z" fill="currentColor" />
      <circle cx="24" cy="22" r="2.6" className="logo-dot" />
    </svg>
  );
}
