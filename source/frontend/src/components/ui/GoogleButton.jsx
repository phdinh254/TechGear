import { useEffect, useRef, useState } from 'react';
import { useToast } from '../../context/ToastContext.jsx';

/** Client ID của OAuth client "Web application" trên Google Cloud Console (biến môi trường lúc build). */
const CLIENT_ID = import.meta.env.VITE_GOOGLE_CLIENT_ID;

let dangTaiThuVien = null;

/** Tải thư viện Google Identity Services một lần cho cả ứng dụng. */
function taiThuVienGoogle() {
  if (window.google?.accounts?.id) return Promise.resolve();
  if (!dangTaiThuVien) {
    dangTaiThuVien = new Promise((xong, loi) => {
      const script = document.createElement('script');
      script.src = 'https://accounts.google.com/gsi/client';
      script.async = true;
      script.onload = xong;
      script.onerror = () => {
        dangTaiThuVien = null;
        loi(new Error('Không tải được thư viện Google'));
      };
      document.head.appendChild(script);
    });
  }
  return dangTaiThuVien;
}

/** Logo "G" nhiều màu theo hướng dẫn thương hiệu của nút "Đăng nhập bằng Google". */
function GoogleLogo() {
  return (
    <svg width="18" height="18" viewBox="0 0 48 48" aria-hidden="true">
      <path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z" />
      <path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z" />
      <path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z" />
      <path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z" />
    </svg>
  );
}

/**
 * Nút "Tiếp tục với Google": dùng nút chính thức của Google Identity Services (bắt buộc để nhận ID token).
 * onCredential(credential) được gọi với ID token sau khi người dùng chọn tài khoản trong cửa sổ Google.
 * text: 'continue_with' | 'signin_with' | 'signup_with'.
 * Chưa cấu hình Client ID hoặc không tải được thư viện Google: hiện nút thay thế, bấm vào thì báo lý do.
 */
export default function GoogleButton({ onCredential, text = 'continue_with', disabled }) {
  const toast = useToast();
  const khung = useRef(null);
  const goiLai = useRef(onCredential);
  goiLai.current = onCredential;
  const [khongDung, setKhongDung] = useState(!CLIENT_ID);

  useEffect(() => {
    if (!CLIENT_ID) return undefined;
    let huy = false;
    taiThuVienGoogle()
      .then(() => {
        if (huy || !khung.current) return;
        window.google.accounts.id.initialize({
          client_id: CLIENT_ID,
          callback: (phanHoi) => goiLai.current?.(phanHoi.credential),
          ux_mode: 'popup',
        });
        khung.current.replaceChildren();
        window.google.accounts.id.renderButton(khung.current, {
          type: 'standard',
          theme: 'outline',
          size: 'large',
          shape: 'pill',
          text,
          locale: 'vi',
          logo_alignment: 'center',
          width: Math.min(400, Math.max(200, khung.current.offsetWidth || 400)),
        });
      })
      .catch(() => { if (!huy) setKhongDung(true); });
    return () => { huy = true; };
  }, [text]);

  if (khongDung) {
    const lyDo = CLIENT_ID ? 'Không tải được Google, vui lòng kiểm tra kết nối mạng' : 'Đăng nhập bằng Google chưa được cấu hình';
    return (
      <button type="button" className="btn btn-outline btn-lg btn-block btn-google" onClick={() => toast.hien(lyDo, { loai: 'info' })} disabled={disabled}>
        <GoogleLogo />
        Tiếp tục với Google
      </button>
    );
  }
  return <div ref={khung} className={`google-btn${disabled ? ' is-disabled' : ''}`} aria-busy={disabled || undefined} />;
}
