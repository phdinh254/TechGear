import { useEffect, useMemo, useRef, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import catalogApi from '../api/catalogApi';
import { layThongBaoLoi } from '../api/axiosClient';
import { useAuth } from '../context/AuthContext.jsx';
import { useCart } from '../context/CartContext.jsx';
import { useToast } from '../context/ToastContext.jsx';
import { useWishlist } from '../context/WishlistContext.jsx';
import ErrorMessage from '../components/ErrorMessage.jsx';
import Pagination from '../components/Pagination.jsx';
import ProductCarousel from '../components/ProductCarousel.jsx';
import Breadcrumb from '../components/ui/Breadcrumb.jsx';
import EmptyState from '../components/ui/EmptyState.jsx';
import Icon, { iconTheoSlug } from '../components/ui/Icon.jsx';
import Price, { phanTramGiam } from '../components/ui/Price.jsx';
import ProductMedia from '../components/ui/ProductMedia.jsx';
import QuantityStepper from '../components/ui/QuantityStepper.jsx';
import { SkeletonBlock } from '../components/ui/Skeleton.jsx';
import Stars from '../components/ui/Stars.jsx';
import useCaiDat from '../hooks/useCaiDat.js';
import { taoDongGio } from '../utils/cart';
import { formatTien } from '../utils/format';
import { lamSachHtml } from '../utils/sanitize';

const dinhDangNgay = new Intl.DateTimeFormat('vi-VN', { day: '2-digit', month: '2-digit', year: 'numeric' });
/** Số thông số hiện ngay trong khung mua hàng; đầy đủ ở mục "Thông số kỹ thuật". */
const SO_THONG_SO_NOI_BAT = 4;

/** So sánh 2 mảng id không phân biệt thứ tự. */
const cungGiaTri = (a, b) => {
  if (a.length !== b.length) return false;
  const x = [...a].sort((m, n) => m - n);
  const y = [...b].sort((m, n) => m - n);
  return x.every((v, i) => v === y[i]);
};

/** Chữ cái đầu của tên (tối đa 2) cho ảnh đại diện, VD "Trần Thị Bình" → "TB". */
function chuCaiDau(hoTen = '') {
  const tu = hoTen.trim().split(/\s+/).filter(Boolean);
  if (tu.length === 0) return '?';
  return (tu.length === 1 ? tu[0][0] : tu[0][0] + tu[tu.length - 1][0]).toUpperCase();
}

function DetailSkeleton() {
  return (
    <div className="pdp-top" aria-hidden="true">
      <div className="pdp-stage skeleton" />
      <div className="pdp-info">
        <SkeletonBlock height={14} width="25%" />
        <SkeletonBlock height={40} width="85%" className="mt-3" />
        <SkeletonBlock height={96} className="mt-6" />
        <SkeletonBlock height={90} className="mt-6" />
        <SkeletonBlock height={54} className="mt-6" />
      </div>
    </div>
  );
}

function Reviews({ slug, tongQuan }) {
  const [danhGia, setDanhGia] = useState(null);
  const [trang, setTrang] = useState(0);
  const [dangTai, setDangTai] = useState(true);
  const [loi, setLoi] = useState('');

  useEffect(() => { setTrang(0); }, [slug]);

  useEffect(() => {
    const controller = new AbortController();
    setDangTai(true);
    setLoi('');
    catalogApi.layDanhGiaSanPham(slug, trang, { signal: controller.signal })
      .then(setDanhGia)
      .catch((e) => { if (e.code !== 'ERR_CANCELED') setLoi(layThongBaoLoi(e)); })
      .finally(() => { if (!controller.signal.aborted) setDangTai(false); });
    return () => controller.abort();
  }, [slug, trang]);

  if (loi) return <ErrorMessage>{loi}</ErrorMessage>;
  if (!danhGia && dangTai) return <SkeletonBlock height={160} />;
  if (!danhGia || danhGia.tongSoPhanTu === 0) {
    return (
      <EmptyState compact icon="star" tieuDe="Chưa có đánh giá" moTa="Khách đã mua và nhận hàng có thể đánh giá sản phẩm trong mục Đơn hàng của tôi." />
    );
  }

  const diem = Number(tongQuan?.diemTrungBinh || 0);
  return (
    <div className="pdp-reviews-layout">
      <div className="pdp-review-score">
        <strong>{diem.toFixed(1)}<small>/5</small></strong>
        <Stars diem={diem} size={20} />
        <span>{danhGia.tongSoPhanTu} đánh giá đã được duyệt</span>
        <p>Chỉ khách đã mua và nhận hàng mới có thể đánh giá, trong mục <Link to="/tai-khoan/don-hang">Đơn hàng của tôi</Link>.</p>
      </div>
      <div className="pdp-review-col">
        <div className={`pdp-review-list${dangTai ? ' is-loading' : ''}`}>
          {danhGia.noiDung.map((dg) => (
            <article className="pdp-review" key={dg.id}>
              <header>
                <span className="pdp-review-avatar" aria-hidden="true">{chuCaiDau(dg.hoTen)}</span>
                <div>
                  <strong>{dg.hoTen}</strong>
                  <span className="pdp-review-verified"><Icon name="shield" size={13} /> Đã mua hàng</span>
                </div>
                {dg.ngayTao && <time dateTime={dg.ngayTao}>{dinhDangNgay.format(new Date(dg.ngayTao))}</time>}
              </header>
              <Stars diem={dg.soSao} size={15} />
              {dg.noiDung && <p>{dg.noiDung}</p>}
            </article>
          ))}
        </div>
        <Pagination trang={danhGia.trang} tongSoTrang={danhGia.tongSoTrang} onChange={setTrang} />
      </div>
    </div>
  );
}

export default function ProductDetailPage() {
  const { slug } = useParams();
  const navigate = useNavigate();
  const { themVaoGio } = useCart();
  const { nguoiDung } = useAuth();
  const { laYeuThich, doiYeuThich } = useWishlist();
  const toast = useToast();
  const caiDat = useCaiDat();
  const [sp, setSp] = useState(null);
  const [loi, setLoi] = useState('');
  const [chon, setChon] = useState({});
  const [soLuong, setSoLuong] = useState(1);
  const [anhDangXem, setAnhDangXem] = useState(0);
  const [dangThem, setDangThem] = useState(false);
  const [tongQuan, setTongQuan] = useState(null);
  const [lienQuan, setLienQuan] = useState([]);
  const [dangTaiLienQuan, setDangTaiLienQuan] = useState(true);
  const [mucDangXem, setMucDangXem] = useState('mo-ta');

  useEffect(() => {
    const controller = new AbortController();
    setSp(null);
    setLoi('');
    setTongQuan(null);
    setSoLuong(1);
    catalogApi.layChiTietSanPham(slug, { signal: controller.signal })
      .then((data) => {
        setSp(data);
        setTongQuan({ diemTrungBinh: data.diemTrungBinh ?? 0, tongDanhGia: data.soDanhGia ?? 0 });
        // Chọn sẵn biến thể đầu tiên còn hàng
        const macDinh = data.bienThes.find((b) => b.soLuongTon > 0) || data.bienThes[0];
        const chonBanDau = {};
        if (macDinh) {
          data.tuyChons.forEach((tc) => {
            const gt = tc.giaTris.find((g) => macDinh.giaTriIds.includes(g.id));
            if (gt) chonBanDau[tc.id] = gt.id;
          });
        }
        setChon(chonBanDau);
        const viTriAnhChinh = data.hinhAnhs.findIndex((anh) => anh.laAnhChinh);
        setAnhDangXem(viTriAnhChinh >= 0 ? viTriAnhChinh : 0);
      })
      .catch((e) => { if (e.code !== 'ERR_CANCELED') setLoi(layThongBaoLoi(e)); });
    return () => controller.abort();
  }, [slug]);

  useEffect(() => {
    if (!sp) return undefined;
    const controller = new AbortController();
    setDangTaiLienQuan(true);
    catalogApi.timSanPham({ danhMuc: sp.danhMuc.slug, kichThuoc: 9 }, { signal: controller.signal })
      .then((kq) => setLienQuan(kq.noiDung.filter((item) => item.id !== sp.id).slice(0, 8)))
      .catch(() => {})
      .finally(() => { if (!controller.signal.aborted) setDangTaiLienQuan(false); });
    return () => controller.abort();
  }, [sp]);

  // Đánh dấu mục đang xem trên thanh mục (Mô tả / Thông số / Đánh giá)
  useEffect(() => {
    if (!sp || !('IntersectionObserver' in window)) return undefined;
    const cacMuc = ['mo-ta', 'thong-so', 'danh-gia'].map((id) => document.getElementById(id)).filter(Boolean);
    const obs = new IntersectionObserver((entries) => {
      const thay = entries.filter((e) => e.isIntersecting).sort((a, b) => a.boundingClientRect.top - b.boundingClientRect.top);
      if (thay[0]) setMucDangXem(thay[0].target.id);
    }, { rootMargin: '-140px 0px -55% 0px' });
    cacMuc.forEach((el) => obs.observe(el));
    return () => obs.disconnect();
  }, [sp]);

  const bienThe = useMemo(() => {
    if (!sp) return null;
    if (sp.tuyChons.length === 0) return sp.bienThes[0] || null;
    const daChon = Object.values(chon);
    if (daChon.length !== sp.tuyChons.length) return null;
    return sp.bienThes.find((b) => cungGiaTri(b.giaTriIds, daChon)) || null;
  }, [sp, chon]);

  const moTaAnToan = useMemo(() => lamSachHtml(sp?.moTa), [sp?.moTa]);

  if (loi) {
    return (
      <EmptyState icon="search" tieuDe="Không tìm thấy sản phẩm" moTa={loi}>
        <Link to="/san-pham" className="btn btn-primary">Xem sản phẩm khác</Link>
      </EmptyState>
    );
  }
  if (!sp) return <><Breadcrumb items={[{ nhan: 'Sản phẩm', to: '/san-pham' }, { nhan: '…' }]} /><DetailSkeleton /></>;

  const giaBan = bienThe ? bienThe.giaBan : sp.giaBan;
  const giaGoc = bienThe ? bienThe.giaGoc : sp.giaGoc;
  const giam = phanTramGiam(giaBan, giaGoc);
  const conHang = Boolean(bienThe && bienThe.soLuongTon > 0);
  const sapHet = conHang && bienThe.soLuongTon <= 5;
  const soAnh = sp.hinhAnhs.length;
  const anh = sp.hinhAnhs[anhDangXem];
  const icon = iconTheoSlug(sp.danhMuc.slug);
  const thich = laYeuThich(sp.id);
  const nguongMienPhi = Number(caiDat.mien_phi_van_chuyen_tu);
  const duMienPhi = nguongMienPhi > 0 && Number(giaBan) >= nguongMienPhi;
  const thongSoNoiBat = sp.thongSos.slice(0, SO_THONG_SO_NOI_BAT);
  const coThongSo = sp.thongSos.length > 0;

  /** Thêm vào giỏ; muaNgay = true thì chuyển thẳng tới bước đặt hàng. */
  const them = async (muaNgay = false) => {
    if (!bienThe || !conHang) return;
    setDangThem(true);
    try {
      await themVaoGio(taoDongGio(sp, bienThe, chon), soLuong);
      if (muaNgay) navigate('/dat-hang');
      else toast.hien(`Đã thêm ${soLuong} sản phẩm vào giỏ`, { hanhDong: { nhan: 'Xem giỏ', to: '/gio-hang' } });
    } catch (error) {
      toast.hien(layThongBaoLoi(error), { loai: 'error' });
    } finally {
      setDangThem(false);
    }
  };

  const bamYeuThich = async () => {
    if (!nguoiDung) {
      navigate('/dang-nhap', { state: { tu: `/san-pham/${sp.slug}` } });
      return;
    }
    try {
      const moi = await doiYeuThich(sp.id);
      toast.hien(moi ? 'Đã lưu vào danh sách yêu thích' : 'Đã bỏ khỏi yêu thích');
    } catch (error) {
      toast.hien(error.message, { loai: 'error' });
    }
  };

  const denMuc = (id) => (e) => {
    e.preventDefault();
    document.getElementById(id)?.scrollIntoView({ behavior: 'smooth', block: 'start' });
    setMucDangXem(id);
  };
  const doiAnh = (buoc) => setAnhDangXem((i) => (i + buoc + soAnh) % soAnh);

  const breadcrumb = [{ nhan: 'Sản phẩm', to: '/san-pham' }, { nhan: sp.danhMuc.ten, to: `/san-pham?danhMuc=${sp.danhMuc.slug}` }, { nhan: sp.ten }];
  const cacMuc = [
    moTaAnToan && { id: 'mo-ta', nhan: 'Mô tả' },
    coThongSo && { id: 'thong-so', nhan: 'Thông số kỹ thuật' },
    { id: 'danh-gia', nhan: 'Đánh giá', dem: tongQuan?.tongDanhGia },
  ].filter(Boolean);

  return (
    <div className="pdp">
      <Breadcrumb items={breadcrumb} />

      <div className="pdp-top">
        {/* ---------- Ảnh ---------- */}
        <div className={`pdp-gallery${soAnh > 1 ? ' has-thumbs' : ''}`}>
          {soAnh > 1 && (
            <div className="pdp-thumbs" role="tablist" aria-label="Ảnh sản phẩm">
              {sp.hinhAnhs.map((ha, i) => (
                <button
                  type="button"
                  role="tab"
                  key={ha.id}
                  className={i === anhDangXem ? 'is-active' : undefined}
                  onClick={() => setAnhDangXem(i)}
                  aria-label={`Xem ảnh ${i + 1}`}
                  aria-selected={i === anhDangXem}
                >
                  <ProductMedia src={ha.duongDan} alt="" ten={sp.ten} icon={icon} size="sm" />
                </button>
              ))}
            </div>
          )}
          <div className="pdp-stage">
            <div className="pdp-stage-badges">
              {giam > 0 && <span className="badge badge-sale">-{giam}%</span>}
              {sp.baoHanhThang > 0 && <span className="pdp-chip"><Icon name="shield" size={13} /> BH {sp.baoHanhThang} tháng</span>}
            </div>
            <div className="pdp-stage-img" key={anh?.id ?? 'none'}>
              <ProductMedia src={anh?.duongDan} alt={anh?.moTa || sp.ten} ten={sp.ten} icon={icon} loading="eager" />
            </div>
            {soAnh > 1 && (
              <>
                <button type="button" className="pdp-stage-arrow is-prev" onClick={() => doiAnh(-1)} aria-label="Ảnh trước">
                  <Icon name="chevronLeft" size={20} />
                </button>
                <button type="button" className="pdp-stage-arrow is-next" onClick={() => doiAnh(1)} aria-label="Ảnh tiếp">
                  <Icon name="chevronRight" size={20} />
                </button>
                <span className="pdp-stage-count" aria-hidden="true">{anhDangXem + 1} / {soAnh}</span>
              </>
            )}
          </div>
        </div>

        {/* ---------- Thông tin & mua hàng ---------- */}
        <div className="pdp-info">
          <div className="pdp-meta">
            {sp.thuongHieu && <Link to={`/san-pham?thuongHieu=${sp.thuongHieu.slug}`} className="pdp-brand">{sp.thuongHieu.ten}</Link>}
            {bienThe && <span className="pdp-sku">SKU: {bienThe.sku}</span>}
          </div>
          <h1>{sp.ten}</h1>

          <div className="pdp-rating">
            {tongQuan?.tongDanhGia > 0 ? (
              <a href="#danh-gia" onClick={denMuc('danh-gia')}>
                <Stars diem={tongQuan.diemTrungBinh} size={15} />
                <strong>{Number(tongQuan.diemTrungBinh).toFixed(1)}</strong>
                <span>{tongQuan.tongDanhGia} đánh giá</span>
              </a>
            ) : (
              <span className="muted">Chưa có đánh giá</span>
            )}
            <span className={`pdp-stock ${!bienThe ? 'is-none' : conHang ? (sapHet ? 'is-low' : 'is-in') : 'is-out'}`}>
              <span className="pdp-stock-dot" />
              {!bienThe ? 'Phiên bản này hiện không có' : !conHang ? 'Tạm hết hàng' : sapHet ? `Chỉ còn ${bienThe.soLuongTon} sản phẩm` : 'Còn hàng'}
            </span>
          </div>

          <div className="pdp-price">
            <Price giaBan={giaBan} giaGoc={giaGoc} size="xl" />
            <div className="pdp-price-notes">
              {giam > 0 && <span className="pdp-save">Tiết kiệm {formatTien(Number(giaGoc) - Number(giaBan))}</span>}
              {duMienPhi && <span className="pdp-freeship"><Icon name="truck" size={14} /> Miễn phí giao hàng</span>}
            </div>
          </div>

          {sp.moTaNgan && <p className="pdp-short">{sp.moTaNgan}</p>}

          {thongSoNoiBat.length > 0 && (
            <div className="pdp-highlights">
              <dl>
                {thongSoNoiBat.map((ts) => (
                  <div key={ts.ten}><dt>{ts.ten}</dt><dd>{ts.giaTri}</dd></div>
                ))}
              </dl>
              {sp.thongSos.length > SO_THONG_SO_NOI_BAT && (
                <a href="#thong-so" onClick={denMuc('thong-so')} className="pdp-link">
                  Xem đủ {sp.thongSos.length} thông số <Icon name="arrowRight" size={14} />
                </a>
              )}
            </div>
          )}

          {sp.tuyChons.map((tc) => {
            const daChon = tc.giaTris.find((g) => g.id === chon[tc.id]);
            return (
              <div key={tc.id} className="pdp-option">
                <p className="pdp-option-label">{tc.ten}{daChon && <span>: {daChon.giaTri}</span>}</p>
                <div className="pdp-option-values">
                  {tc.giaTris.map((gt) => (
                    <button
                      type="button"
                      key={gt.id}
                      className={`option${chon[tc.id] === gt.id ? ' is-active' : ''}`}
                      aria-pressed={chon[tc.id] === gt.id}
                      onClick={() => { setChon({ ...chon, [tc.id]: gt.id }); setSoLuong(1); }}
                    >
                      {gt.maMau && <span className="swatch" style={{ background: gt.maMau }} />}
                      {gt.giaTri}
                    </button>
                  ))}
                </div>
              </div>
            );
          })}

          <div className="pdp-buy">
            <div className="pdp-buy-row">
              <QuantityStepper value={soLuong} max={bienThe?.soLuongTon || 1} onChange={setSoLuong} disabled={!conHang} />
              <button type="button" className="btn btn-outline btn-lg pdp-add" disabled={!conHang || dangThem} onClick={() => them(false)}>
                {dangThem ? <span className="spinner" /> : <Icon name="bag" size={18} />} Thêm vào giỏ
              </button>
              <button type="button" className={`icon-btn pdp-like${thich ? ' is-active' : ''}`} onClick={bamYeuThich} aria-pressed={thich} aria-label={thich ? 'Bỏ yêu thích' : 'Thêm vào yêu thích'}>
                <Icon name="heart" size={22} />
              </button>
            </div>
            <button type="button" className="btn btn-primary btn-lg btn-block pdp-buy-now" disabled={!conHang || dangThem} onClick={() => them(true)}>
              <span>Mua ngay</span>
              <small>Giao tận nơi, thanh toán khi nhận hàng</small>
            </button>
          </div>

          <ul className="pdp-perks">
            <li><Icon name="shield" size={20} /><span><strong>{sp.baoHanhThang > 0 ? `Bảo hành ${sp.baoHanhThang} tháng` : 'Không bảo hành'}</strong>{sp.baoHanhThang > 0 ? 'Chính hãng' : 'Hàng tiêu hao'}</span></li>
            <li><Icon name="truck" size={20} /><span><strong>Giao toàn quốc</strong>{nguongMienPhi > 0 ? `Free từ ${formatTien(nguongMienPhi)}` : 'Theo dõi đơn online'}</span></li>
            <li><Icon name="refresh" size={20} /><span><strong>Đổi trả</strong>Khi lỗi, giao sai</span></li>
            <li><Icon name="wallet" size={20} /><span><strong>COD / PayOS</strong>Kiểm tra rồi trả tiền</span></li>
          </ul>
        </div>
      </div>

      {/* ---------- Thanh mục dính (chỉ dính trong phạm vi mô tả, thông số, đánh giá) ---------- */}
      <div className="pdp-content">
      <nav className="pdp-tabs" aria-label="Nội dung sản phẩm">
        {cacMuc.map((m) => (
          <a key={m.id} href={`#${m.id}`} onClick={denMuc(m.id)} className={mucDangXem === m.id ? 'is-active' : undefined} aria-current={mucDangXem === m.id || undefined}>
            {m.nhan}{m.dem > 0 && <span>{m.dem}</span>}
          </a>
        ))}
      </nav>

      {(moTaAnToan || coThongSo) && (
        <div className={`pdp-body${moTaAnToan && coThongSo ? ' has-both' : ''}`}>
          {moTaAnToan && (
            <section id="mo-ta" className="pdp-section" aria-labelledby="mo-ta-title">
              <h2 id="mo-ta-title">Mô tả sản phẩm</h2>
              <div className="prose" dangerouslySetInnerHTML={{ __html: moTaAnToan }} />
            </section>
          )}
          {coThongSo && (
            <section id="thong-so" className="pdp-section pdp-specs" aria-labelledby="thong-so-title">
              <h2 id="thong-so-title">Thông số kỹ thuật</h2>
              <dl>
                {sp.thongSos.map((ts) => (
                  <div key={ts.ten}><dt>{ts.ten}</dt><dd>{ts.giaTri}</dd></div>
                ))}
              </dl>
            </section>
          )}
        </div>
      )}

      <section id="danh-gia" className="pdp-section pdp-reviews" aria-labelledby="danh-gia-title">
        <h2 id="danh-gia-title">
          Đánh giá từ khách hàng
          {tongQuan?.tongDanhGia > 0 && <span className="pdp-count">{tongQuan.tongDanhGia}</span>}
        </h2>
        <Reviews slug={slug} tongQuan={tongQuan} />
      </section>
      </div>

      {(dangTaiLienQuan || lienQuan.length > 0) && (
        <section className="section">
          <div className="section-head">
            <h2>Sản phẩm tương tự</h2>
            <Link to={`/san-pham?danhMuc=${sp.danhMuc.slug}`} className="link-arrow">Xem thêm <Icon name="arrowRight" size={16} /></Link>
          </div>
          <ProductCarousel sanPhams={lienQuan} dangTai={dangTaiLienQuan} nhan="Sản phẩm tương tự" dieuHuong="khong" />
        </section>
      )}

      <div className="buy-bar" aria-hidden="true">
        <div>
          <span className="buy-bar-name">{sp.ten}</span>
          <Price giaBan={giaBan} giaGoc={giaGoc} />
        </div>
        <button type="button" className="btn btn-primary" tabIndex={-1} disabled={!conHang || dangThem} onClick={() => them(false)}>
          <Icon name="bag" size={18} /> Thêm vào giỏ
        </button>
      </div>
    </div>
  );
}
