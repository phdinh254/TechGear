import { useCallback, useEffect, useRef, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { QRCodeCanvas } from 'qrcode.react';
import paymentApi, { docLink, luuLink } from '../api/paymentApi';
import { layThongBaoLoi } from '../api/axiosClient';
import ErrorMessage from '../components/ErrorMessage.jsx';
import Loading from '../components/Loading.jsx';
import Icon from '../components/ui/Icon.jsx';
import { useAuth } from '../context/AuthContext.jsx';
import { useToast } from '../context/ToastContext.jsx';
import { formatTien } from '../utils/format';
import { chonHanhDongKhiMo, dinhDangDongHo, giayConLai, tenNganHang } from '../utils/thanhToan.js';

const SAP_HET_GIAY = 300;
/** Chu kỳ hỏi backend xem PayOS đã nhận tiền chưa (backend hỏi lại PayOS, webhook cũng có thể ghi trước). */
const CHU_KY_KIEM_TRA_MS = 4000;

// Một lần mở trang chỉ một yêu cầu tạo/lấy link cho mỗi đơn (StrictMode chạy effect hai lần ở dev)
const dangLay = new Map();

async function layLink(maDonHang) {
  const daNho = docLink(maDonHang);
  const ketQua = daNho ? await paymentApi.ketQua(daNho.orderCode, maDonHang).catch(() => null) : null;
  const hanhDong = chonHanhDongKhiMo(daNho, ketQua);
  if (hanhDong === 'sang_ket_qua') return { sangKetQua: daNho.orderCode };
  if (hanhDong === 'dung_lai') return { link: daNho };
  const link = await paymentApi.taoLink(maDonHang);
  luuLink(maDonHang, link);
  return { link };
}

function layLinkMotLan(maDonHang) {
  if (!dangLay.has(maDonHang)) {
    dangLay.set(maDonHang, layLink(maDonHang).finally(() => dangLay.delete(maDonHang)));
  }
  return dangLay.get(maDonHang);
}

/** Một dòng thông tin chuyển khoản, có nút sao chép. */
function DongChuyenKhoan({ nhan, giaTri, hienThi, noiBat, saoChep }) {
  return (
    <div className={`pay-row${noiBat ? ' is-key' : ''}`}>
      <dt>{nhan}</dt>
      <dd>
        <span>{hienThi ?? giaTri}</span>
        {saoChep && giaTri && (
          <button type="button" className="pay-copy" onClick={() => saoChep(giaTri, nhan)} aria-label={`Sao chép ${nhan.toLowerCase()}`}>
            <Icon name="copy" size={15} /> Sao chép
          </button>
        )}
      </dd>
    </div>
  );
}

/** Trang thanh toán bằng mã VietQR: mã QR tự vẽ từ dữ liệu PayOS, thông tin chuyển khoản, đồng hồ, tự chuyển khi tiền về. */
export default function PaymentPage() {
  const { maDonHang = '' } = useParams();
  const navigate = useNavigate();
  const { nguoiDung } = useAuth();
  const toast = useToast();
  // dang_tai | san_sang | qua_han | loi
  const [trangThai, setTrangThai] = useState('dang_tai');
  const [link, setLink] = useState(null);
  const [loi, setLoi] = useState('');
  const [conLai, setConLai] = useState(null);
  const qrRef = useRef(null);

  const veKetQua = useCallback((orderCode) => {
    navigate(`/thanh-toan/ket-qua/${encodeURIComponent(maDonHang)}?orderCode=${orderCode}`, { replace: true });
  }, [maDonHang, navigate]);

  const tai = useCallback(async () => {
    setTrangThai('dang_tai');
    setLoi('');
    try {
      const kq = await layLinkMotLan(maDonHang);
      if (kq.sangKetQua) {
        veKetQua(kq.sangKetQua);
        return;
      }
      setLink(kq.link);
      const giay = giayConLai(kq.link.hetHan);
      setConLai(giay);
      setTrangThai(giay > 0 ? 'san_sang' : 'qua_han');
    } catch (error) {
      setLoi(layThongBaoLoi(error));
      setTrangThai('loi');
    }
  }, [maDonHang, veKetQua]);

  useEffect(() => { tai(); }, [tai]);

  // Đồng hồ đếm ngược tới hạn thanh toán
  useEffect(() => {
    if (!link || trangThai !== 'san_sang') return undefined;
    const dem = setInterval(() => {
      const giay = giayConLai(link.hetHan);
      setConLai(giay);
      if (giay === 0) setTrangThai('qua_han');
    }, 1000);
    return () => clearInterval(dem);
  }, [link, trangThai]);

  // Tự kiểm tra kết quả: tiền về (hoặc giao dịch bị hủy) thì sang trang kết quả. Giả lập ở dev thì không hỏi
  // (giả lập luôn báo đã trả) – dùng nút "Giả lập đã chuyển khoản".
  useEffect(() => {
    if (!link || trangThai !== 'san_sang' || link.giaLap) return undefined;
    let huy = false;
    const kiemTra = async () => {
      if (document.hidden) return;
      try {
        const kq = await paymentApi.ketQua(link.orderCode, maDonHang);
        if (!huy && kq?.hopLe && kq.trangThai !== 'cho_xu_ly') veKetQua(link.orderCode);
      } catch {
        // Mạng chập chờn: lần sau hỏi lại
      }
    };
    const t = setInterval(kiemTra, CHU_KY_KIEM_TRA_MS);
    return () => { huy = true; clearInterval(t); };
  }, [link, trangThai, maDonHang, veKetQua]);

  const saoChep = async (giaTri, nhan) => {
    try {
      await navigator.clipboard.writeText(String(giaTri));
      toast.hien(`Đã sao chép ${nhan.toLowerCase()}`);
    } catch {
      toast.hien('Trình duyệt không cho sao chép, vui lòng chép tay', { loai: 'error' });
    }
  };

  const taiQr = () => {
    const canvas = qrRef.current;
    if (!canvas) return;
    const a = document.createElement('a');
    a.href = canvas.toDataURL('image/png');
    a.download = `TechGear-${maDonHang}-QR.png`;
    a.click();
  };

  const xemDon = nguoiDung
    ? `/tai-khoan/don-hang/${encodeURIComponent(maDonHang)}`
    : `/tra-cuu-don-hang?ma=${encodeURIComponent(maDonHang)}`;
  const nutXemDon = (lop) => <Link className={lop} to={xemDon}>{nguoiDung ? 'Xem đơn hàng' : 'Tra cứu đơn hàng'}</Link>;

  if (trangThai === 'dang_tai') return <Loading noiDung="Đang tạo mã QR thanh toán..." />;

  if (trangThai === 'loi') {
    return (
      <div className="order-success payment-result is-failed">
        <span className="success-mark"><Icon name="close" size={36} strokeWidth={2.4} /></span>
        <h1>Chưa tạo được mã thanh toán</h1>
        <ErrorMessage>{loi}</ErrorMessage>
        <div className="success-actions">
          <button type="button" className="btn btn-primary btn-lg" onClick={tai}>Thử lại</button>
          {nutXemDon('btn btn-outline btn-lg')}
        </div>
      </div>
    );
  }

  const quaHan = trangThai === 'qua_han';
  const sapHet = !quaHan && conLai !== null && conLai <= SAP_HET_GIAY;
  const qr = link?.qr;
  const nganHang = qr ? tenNganHang(qr.maNganHang) : null;

  return (
    <div className="pay">
      <header className="pay-head">
        <ol className="pay-steps-bar" aria-label="Tiến trình đặt hàng">
          <li className="is-done"><Icon name="check" size={14} /> Đặt hàng</li>
          <li className="is-current">2 Thanh toán</li>
          <li>3 Hoàn tất</li>
        </ol>
        <h1>Thanh toán đơn hàng</h1>
        <p>Mã đơn <strong>{maDonHang}</strong> · Quét mã VietQR bằng ứng dụng ngân hàng để thanh toán</p>
      </header>

      {link?.giaLap && (
        <div className="pay-dev">
          <Icon name="bolt" size={18} />
          <span><strong>Chế độ giả lập (máy cá nhân).</strong> Mã QR và tài khoản bên dưới chỉ để xem giao diện, không chuyển khoản được.</span>
          <a className="btn btn-sm btn-outline" href={link.duongDan}>Giả lập đã chuyển khoản</a>
        </div>
      )}

      <div className="pay-layout">
        {/* ---------- Mã QR ---------- */}
        <section className={`pay-qr-card${quaHan ? ' is-expired' : ''}`} aria-label="Mã QR thanh toán">
          <div className="pay-qr-brand">
            <span className="pay-qr-logo">VietQR</span>
            <span className="pay-qr-napas">Napas 247 · PayOS</span>
          </div>

          <div className="pay-qr-frame">
            {qr ? (
              <QRCodeCanvas
                ref={qrRef}
                value={qr.maQr}
                size={512}
                level="M"
                marginSize={0}
                bgColor="#ffffff"
                fgColor="#010002"
                imageSettings={{ src: '/favicon.svg', height: 64, width: 64, excavate: true }}
                className="pay-qr-canvas"
                aria-label="Mã QR chuyển khoản"
                role="img"
              />
            ) : (
              <div className="pay-qr-missing">
                <Icon name="wallet" size={40} />
                <p>Không lấy được mã QR. Vui lòng mở trang PayOS để thanh toán.</p>
              </div>
            )}
            {quaHan && (
              <div className="pay-qr-overlay">
                <Icon name="close" size={32} />
                <strong>Mã QR đã hết hạn</strong>
              </div>
            )}
          </div>

          <div className="pay-qr-amount">
            <span>Số tiền</span>
            <strong>{formatTien(link.tongTien)}</strong>
          </div>

          {!quaHan && (
            <p className="pay-wait" aria-live="polite">
              <span className="pay-wait-dot" aria-hidden="true" />
              {link.giaLap ? 'Đang chờ thanh toán (giả lập)' : 'Đang chờ thanh toán – trang sẽ tự chuyển khi nhận được tiền'}
            </p>
          )}

          <div className="pay-qr-actions">
            {qr && !quaHan && (
              <button type="button" className="btn btn-outline" onClick={taiQr}><Icon name="download" size={16} /> Tải mã QR</button>
            )}
            {!quaHan && !link.giaLap && (
              <a className="btn btn-ghost" href={link.duongDan} target="_blank" rel="noopener noreferrer">Mở trang PayOS ↗</a>
            )}
          </div>
        </section>

        {/* ---------- Thông tin chuyển khoản ---------- */}
        <aside className="pay-side">
          <div className={`pay-timer${sapHet ? ' is-warning' : ''}${quaHan ? ' is-expired' : ''}`}>
            <Icon name="clock" size={20} />
            <span>{quaHan ? 'Đã hết hạn thanh toán' : 'Mã QR hết hạn sau'}</span>
            <strong>{dinhDangDongHo(conLai ?? 0)}</strong>
          </div>

          {quaHan ? (
            <div className="pay-expired-note">
              <p><strong>Đơn hàng đã quá hạn thanh toán.</strong></p>
              <p>Đơn PayOS chưa thanh toán sau 30 phút sẽ tự hủy. Nếu bạn đã chuyển khoản, cửa hàng sẽ liên hệ hoàn tiền.</p>
            </div>
          ) : qr && (
            <div className="pay-info">
              <h2>Hoặc chuyển khoản thủ công</h2>
              <dl>
                <DongChuyenKhoan nhan="Ngân hàng" giaTri={nganHang} />
                <DongChuyenKhoan nhan="Chủ tài khoản" giaTri={qr.tenTaiKhoan} />
                <DongChuyenKhoan nhan="Số tài khoản" giaTri={qr.soTaiKhoan} saoChep={saoChep} />
                <DongChuyenKhoan nhan="Số tiền" giaTri={link.tongTien} hienThi={formatTien(link.tongTien)} saoChep={saoChep} />
                <DongChuyenKhoan nhan="Nội dung" giaTri={qr.noiDung} noiBat saoChep={saoChep} />
              </dl>
              <p className="pay-warn"><Icon name="info" size={16} /> Nhập <strong>đúng số tiền và nội dung</strong> để đơn được xác nhận tự động.</p>
            </div>
          )}

          <ol className="pay-guide">
            <li><span>1</span><p>Mở ứng dụng ngân hàng hoặc ví hỗ trợ VietQR.</p></li>
            <li><span>2</span><p>Chọn <strong>Quét mã QR</strong> và quét mã bên trái (hoặc tải ảnh QR lên).</p></li>
            <li><span>3</span><p>Kiểm tra số tiền, nội dung đã điền sẵn rồi xác nhận chuyển.</p></li>
          </ol>

          {nutXemDon('btn btn-outline btn-block')}
          <p className="pay-trust"><Icon name="shield" size={16} /> Thanh toán qua PayOS – TechGear không lưu thông tin tài khoản của bạn.</p>
        </aside>
      </div>
    </div>
  );
}
