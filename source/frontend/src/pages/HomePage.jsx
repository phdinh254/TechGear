import { useEffect, useRef, useState } from 'react';
import { Link } from 'react-router-dom';
import catalogApi from '../api/catalogApi';
import storeApi from '../api/storeApi';
import { layThongBaoLoi } from '../api/axiosClient';
import ProductCarousel from '../components/ProductCarousel.jsx';
import ProductCard from '../components/ProductCard.jsx';
import ErrorMessage from '../components/ErrorMessage.jsx';
import Icon, { iconTheoSlug } from '../components/ui/Icon.jsx';
import Price, { phanTramGiam } from '../components/ui/Price.jsx';
import Stars from '../components/ui/Stars.jsx';
import ProductMedia from '../components/ui/ProductMedia.jsx';
import Reveal from '../components/ui/Reveal.jsx';
import { ProductCardSkeleton, SkeletonBlock } from '../components/ui/Skeleton.jsx';
import useCaiDat from '../hooks/useCaiDat.js';
import { useDanhMuc, useThuongHieu } from '../hooks/useCatalog.js';
import { duongDanAnh, formatTien } from '../utils/format';

const LINK_KHUYEN_MAI = '/san-pham?khuyenMai=true&sapXep=giam_gia';
const SO_SP_KHUYEN_MAI = 8;
const SO_SP_MOI_NHAT = 10;

const THOI_GIAN_TRUOT = 6000;
const GIAO_DIEN_SLIDE = ['slide-blue', 'slide-pink', 'slide-sky', 'slide-ink'];

/** Một banner phụ bên phải hero: một sản phẩm tiêu biểu cho nhóm (khuyến mãi / mới về). */
function HeroTile({ sp, nhan, tieuDe, to, kieu }) {
  return (
    <Link to={to} className={`hero-tile hero-tile-${kieu}`}>
      <div className="hero-tile-copy">
        <span className="hero-tile-label">{nhan}</span>
        <strong>{tieuDe}</strong>
        <span className="hero-tile-cta">Xem ngay <Icon name="arrowRight" size={14} /></span>
      </div>
      {sp && <span className="hero-tile-media"><ProductMedia src={sp.anhChinh} ten={sp.ten} size="md" loading="eager" /></span>}
    </Link>
  );
}

function Hero({ noiBat, khuyenMai, moiNhat, dangTai }) {
  const [chon, setChon] = useState(0);
  const [tamDung, setTamDung] = useState(false);
  const caiDat = useCaiDat();
  const nguongMienPhi = Number(caiDat.mien_phi_van_chuyen_tu);
  const slides = noiBat.slice(0, 4);
  const soSlide = slides.length;

  // Tự chuyển slide; dừng khi rê chuột / focus vào banner hoặc người dùng giảm chuyển động.
  useEffect(() => {
    if (soSlide < 2 || tamDung) return undefined;
    if (window.matchMedia?.('(prefers-reduced-motion: reduce)').matches) return undefined;
    const t = setInterval(() => setChon((c) => (c + 1) % soSlide), THOI_GIAN_TRUOT);
    return () => clearInterval(t);
  }, [soSlide, tamDung]);

  const di = (buoc) => setChon((c) => (c + buoc + soSlide) % soSlide);
  const kmDauTien = khuyenMai[0];
  const giamMax = kmDauTien ? phanTramGiam(kmDauTien.giaBan, kmDauTien.giaGoc) : 0;

  const uuDiem = [
    { icon: 'shield', tieuDe: 'Chính hãng 100%', moTa: 'Bảo hành rõ ràng' },
    { icon: 'truck', tieuDe: nguongMienPhi > 0 ? 'Miễn phí giao hàng' : 'Giao toàn quốc', moTa: nguongMienPhi > 0 ? `Đơn từ ${formatTien(nguongMienPhi)}` : 'Theo dõi đơn trực tuyến' },
    { icon: 'refresh', tieuDe: 'Đổi trả dễ dàng', moTa: 'Khi lỗi kỹ thuật, giao sai' },
    { icon: 'wallet', tieuDe: 'Thanh toán linh hoạt', moTa: 'COD hoặc PayOS' },
  ];

  return (
    <section className="hero" aria-labelledby="hero-title">
      <h1 id="hero-title" className="visually-hidden">TechGear – phụ kiện công nghệ chính hãng</h1>
      <div className="container hero-grid">
        <div
          className="hero-slider"
          role="region"
          aria-roledescription="carousel"
          aria-label="Sản phẩm nổi bật"
          onMouseEnter={() => setTamDung(true)}
          onMouseLeave={() => setTamDung(false)}
          onFocus={() => setTamDung(true)}
          onBlur={() => setTamDung(false)}
        >
          {dangTai ? (
            <SkeletonBlock height="100%" />
          ) : soSlide === 0 ? (
            <div className="hero-slide slide-blue is-active">
              <div className="hero-slide-copy">
                <span className="hero-slide-eyebrow">TechGear</span>
                <h2>Nâng cấp mọi kết nối của bạn.</h2>
                <Link to="/san-pham" className="btn btn-light btn-lg">Khám phá sản phẩm <Icon name="arrowRight" size={18} /></Link>
              </div>
            </div>
          ) : (
            <>
              {slides.map((sp, i) => {
                const giam = phanTramGiam(sp.giaBan, sp.giaGoc);
                const dangChon = i === chon;
                return (
                  <div
                    key={sp.id}
                    className={`hero-slide ${GIAO_DIEN_SLIDE[i % GIAO_DIEN_SLIDE.length]}${dangChon ? ' is-active' : ''}`}
                    role="group"
                    aria-roledescription="slide"
                    aria-label={`${i + 1} / ${soSlide}`}
                    aria-hidden={!dangChon}
                    inert={dangChon ? undefined : ''}
                  >
                    <div className="hero-slide-copy">
                      <span className="hero-slide-eyebrow">{sp.tenThuongHieu || 'Nổi bật'}{giam > 0 && <em>Giảm {giam}%</em>}</span>
                      <h2>{sp.ten}</h2>
                      <Price giaBan={sp.giaBan} giaGoc={sp.giaGoc} size="lg" />
                      <div className="hero-slide-actions">
                        <Link to={`/san-pham/${sp.slug}`} className="btn btn-light btn-lg">Mua ngay <Icon name="arrowRight" size={18} /></Link>
                        <Link to="/san-pham" className="hero-slide-link">Xem tất cả sản phẩm</Link>
                      </div>
                    </div>
                    <div className="hero-slide-media">
                      <span className="hero-slide-disc" aria-hidden="true" />
                      <ProductMedia src={sp.anhChinh} ten={sp.ten} size="xl" loading={i === 0 ? 'eager' : 'lazy'} />
                    </div>
                  </div>
                );
              })}
              {soSlide > 1 && (
                <>
                  <button type="button" className="hero-arrow hero-arrow-prev" onClick={() => di(-1)} aria-label="Slide trước">
                    <Icon name="arrowRight" size={20} className="rotate-180" />
                  </button>
                  <button type="button" className="hero-arrow hero-arrow-next" onClick={() => di(1)} aria-label="Slide tiếp">
                    <Icon name="arrowRight" size={20} />
                  </button>
                  <div className="hero-dots">
                    {slides.map((sp, i) => (
                      <button
                        type="button"
                        key={sp.id}
                        className={i === chon ? 'is-active' : undefined}
                        aria-label={`Xem slide ${i + 1}: ${sp.ten}`}
                        aria-current={i === chon || undefined}
                        onClick={() => setChon(i)}
                      />
                    ))}
                  </div>
                </>
              )}
            </>
          )}
        </div>

        <div className="hero-side">
          {dangTai ? (
            <>
              <div className="hero-tile skeleton" />
              <div className="hero-tile skeleton" />
            </>
          ) : (
            <>
              <HeroTile
                kieu="pink"
                sp={kmDauTien}
                nhan="Khuyến mãi"
                tieuDe={giamMax > 0 ? `Giảm đến ${giamMax}%` : 'Ưu đãi hôm nay'}
                to={LINK_KHUYEN_MAI}
              />
              <HeroTile kieu="blue" sp={moiNhat[0]} nhan="Hàng mới về" tieuDe="Sản phẩm mới nhất" to="/san-pham?sapXep=moi_nhat" />
            </>
          )}
        </div>

        <ul className="hero-perks">
          {uuDiem.map((ud) => (
            <li key={ud.icon}>
              <span className="hero-perk-icon"><Icon name={ud.icon} size={22} /></span>
              <span><strong>{ud.tieuDe}</strong><small>{ud.moTa}</small></span>
            </li>
          ))}
        </ul>
      </div>
    </section>
  );
}

/**
 * Logo thương hiệu; chưa có logo hoặc ảnh lỗi thì hiện tên bằng chữ.
 * Logo dạng biểu tượng (gần vuông, VD quả táo Apple) không có chữ nên hiện kèm tên cho dễ nhận ra.
 */
function BrandMark({ th }) {
  const [loi, setLoi] = useState(false);
  const [bieuTuong, setBieuTuong] = useState(false);
  const url = duongDanAnh(th.logo);
  if (!url || loi) return th.ten;
  return (
    <>
      <img
        className="brand-logo"
        src={url}
        alt={bieuTuong ? '' : th.ten}
        loading="lazy"
        decoding="async"
        onLoad={(e) => setBieuTuong(e.currentTarget.naturalWidth < e.currentTarget.naturalHeight * 2)}
        onError={() => setLoi(true)}
      />
      {bieuTuong && <span className="brand-logo-ten">{th.ten}</span>}
    </>
  );
}

function BrandStrip({ thuongHieu }) {
  if (thuongHieu.length === 0) return null;
  const nhom = (anHien) => (
    <div className="brand-group" aria-hidden={anHien || undefined}>
      {thuongHieu.map((th) => (
        anHien
          ? <span key={th.id} className="brand-name"><BrandMark th={th} /></span>
          : <Link key={th.id} to={`/san-pham?thuongHieu=${encodeURIComponent(th.slug)}`} className="brand-name" title={th.ten}><BrandMark th={th} /></Link>
      ))}
    </div>
  );
  return (
    <section className="brand-strip" aria-label="Thương hiệu">
      <div className="container brand-strip-inner">
        <div className="brand-marquee">
          <div className={`brand-track${thuongHieu.length > 2 ? ' is-moving' : ''}`}>
            {nhom(false)}
            {thuongHieu.length > 2 && nhom(true)}
          </div>
        </div>
      </div>
    </section>
  );
}

function SectionHead({ tieuDe, to, nhanLink = 'Xem tất cả', canGiua = false }) {
  return (
    <div className={`section-head${canGiua ? ' section-head-center' : ''}`}>
      <div>
        <h2>{tieuDe}</h2>
      </div>
      {to && <Link to={to} className="link-arrow">{nhanLink} <Icon name="arrowRight" size={16} /></Link>}
    </div>
  );
}

function CategoryBento({ danhMucs, dangTai }) {
  if (!dangTai && danhMucs.length === 0) return null;
  return (
    <Reveal as="section" className="section section-tight container" aria-label="Danh mục sản phẩm">
      <div className="bento">
        {dangTai
          ? Array.from({ length: 4 }, (_, i) => <div key={i} className="bento-tile skeleton" />)
          : danhMucs.map((dm, i) => (
            <Link
              key={dm.id}
              to={`/san-pham?danhMuc=${dm.slug}`}
              className={`bento-tile reveal-item${i === 0 ? ' bento-tile-feature' : ''}`}
              style={{ '--i': i }}
            >
              {dm.hinhAnh ? (
                <img className="bento-img" src={duongDanAnh(dm.hinhAnh)} alt="" loading="lazy" />
              ) : (
                <span className="bento-art" aria-hidden="true"><Icon name={iconTheoSlug(dm.slug)} size={i === 0 ? 180 : 112} strokeWidth={0.9} /></span>
              )}
              <div className="bento-body">
                <h3>{dm.ten}</h3>
                {dm.danhMucCons?.length > 0 && <p>{dm.danhMucCons.map((c) => c.ten).join(' · ')}</p>}
              </div>
              <span className="bento-arrow" aria-hidden="true"><Icon name="arrowRight" size={20} /></span>
            </Link>
          ))}
      </div>
    </Reveal>
  );
}

function PromoBanners({ banners }) {
  if (banners.length === 0) return null;
  return (
    <section className="section container">
      <div className="promo-banners">
        {banners.map((bn) => {
          const anh = <img src={duongDanAnh(bn.hinhAnh)} alt={bn.tieuDe || 'Khuyến mãi TechGear'} loading="lazy" />;
          if (!bn.lienKet) return <div key={bn.id} className="promo-banner">{anh}</div>;
          return /^https?:\/\//.test(bn.lienKet) ? (
            <a key={bn.id} className="promo-banner" href={bn.lienKet} target="_blank" rel="noopener noreferrer">{anh}</a>
          ) : (
            <Link key={bn.id} className="promo-banner" to={bn.lienKet}>{anh}</Link>
          );
        })}
      </div>
    </section>
  );
}

function BrandBanner() {
  return (
    <Reveal as="section" className="section container">
      <div className="statement">
        <div className="statement-copy">
          <h2>Ưu đãi có hạn<br />Giảm đến 70%!</h2>
          <p>
            Nhanh tay sở hữu các sản phẩm công nghệ với mức giá ưu đãi cực sốc. Chương trình chỉ áp dụng trong thời gian có hạn!
          </p>
          <Link to={LINK_KHUYEN_MAI} className="btn btn-light statement-btn">Mua sắm ngay <Icon name="arrowRight" size={18} /></Link>
        </div>
        <div className="statement-media" aria-hidden="true">
          <img src="/images/uu-dai-70.svg" alt="" loading="lazy" />
        </div>
      </div>
    </Reveal>
  );
}

const dinhDangNgay = new Intl.DateTimeFormat('vi-VN', { day: '2-digit', month: '2-digit', year: 'numeric' });

/** Chữ cái đầu của tên (tối đa 2) cho ảnh đại diện, VD "Trần Thị Bình" → "TB". */
function chuCaiDau(hoTen = '') {
  const tu = hoTen.trim().split(/\s+/).filter(Boolean);
  if (tu.length === 0) return '?';
  return (tu.length === 1 ? tu[0][0] : tu[0][0] + tu[tu.length - 1][0]).toUpperCase();
}

function CustomerReviews({ danhGias, dangTai }) {
  const trackRef = useRef(null);
  const [dau, setDau] = useState(true);
  const [cuoi, setCuoi] = useState(false);

  const capNhatNut = () => {
    const el = trackRef.current;
    if (!el) return;
    setDau(el.scrollLeft <= 4);
    setCuoi(el.scrollLeft + el.clientWidth >= el.scrollWidth - 4);
  };

  useEffect(() => {
    capNhatNut();
    window.addEventListener('resize', capNhatNut);
    return () => window.removeEventListener('resize', capNhatNut);
  }, [danhGias.length, dangTai]);

  const cuon = (huong) => {
    const el = trackRef.current;
    if (!el) return;
    const the = el.querySelector('.review-card');
    const buoc = the ? the.getBoundingClientRect().width + 20 : el.clientWidth * 0.8;
    el.scrollBy({ left: huong * buoc, behavior: 'smooth' });
  };

  if (!dangTai && danhGias.length === 0) return null;
  return (
    <Reveal as="section" className="section reviews" aria-labelledby="kh-title">
      <div className="container">
        <div className="reviews-head">
          <h2 id="kh-title">Trải nghiệm khách hàng thực tế</h2>
          <p>Đánh giá thật từ khách đã mua và nhận hàng tại TechGear.</p>
        </div>

        <div className="reviews-body">
          <div className="reviews-nav">
            <button type="button" onClick={() => cuon(-1)} disabled={dau} aria-label="Đánh giá trước">
              <Icon name="arrowRight" size={20} className="rotate-180" />
            </button>
            <button type="button" onClick={() => cuon(1)} disabled={cuoi} aria-label="Đánh giá tiếp">
              <Icon name="arrowRight" size={20} />
            </button>
          </div>

          <div className="reviews-track" ref={trackRef} onScroll={capNhatNut} tabIndex={0} aria-label="Danh sách đánh giá">
          {dangTai
            ? Array.from({ length: 4 }, (_, i) => <div key={i} className="review-card skeleton" />)
            : danhGias.map((dg) => (
              <figure key={dg.id} className="review-card">
                <span className="review-mark" aria-hidden="true">&ldquo;</span>
                <Stars diem={dg.soSao} size={16} />
                <blockquote className="review-quote">{dg.noiDung}</blockquote>
                <Link to={`/san-pham/${dg.slugSanPham}`} className="review-product">
                  <span className="review-product-media"><ProductMedia src={dg.anhSanPham} ten={dg.tenSanPham} size="sm" /></span>
                  <span className="review-product-name">{dg.tenSanPham}</span>
                  <Icon name="arrowRight" size={16} />
                </Link>
                <figcaption className="review-author">
                  <span className="review-avatar" aria-hidden="true">{chuCaiDau(dg.hoTen)}</span>
                  <span className="review-who">
                    <strong>{dg.hoTen}</strong>
                    <span className="review-verified"><Icon name="shield" size={13} /> Đã mua hàng{dg.ngayTao && <> · <time dateTime={dg.ngayTao}>{dinhDangNgay.format(new Date(dg.ngayTao))}</time></>}</span>
                  </span>
                </figcaption>
              </figure>
            ))}
          </div>
        </div>
      </div>
    </Reveal>
  );
}

export default function HomePage() {
  const [danhMucs, dangTaiDanhMuc] = useDanhMuc();
  const [thuongHieu] = useThuongHieu();
  const [noiBat, setNoiBat] = useState([]);
  const [moiNhat, setMoiNhat] = useState([]);
  const [khuyenMai, setKhuyenMai] = useState([]);
  const [danhGias, setDanhGias] = useState([]);
  const [banners, setBanners] = useState([]);
  const [dangTai, setDangTai] = useState(true);
  const [loi, setLoi] = useState('');

  useEffect(() => {
    Promise.allSettled([
      catalogApi.laySanPhamNoiBat(),
      catalogApi.timSanPham({ sapXep: 'moi_nhat', kichThuoc: 40 }),
      storeApi.layBanner(),
      catalogApi.laySanPhamKhuyenMai(SO_SP_KHUYEN_MAI),
      catalogApi.layDanhGiaNoiBat(6),
    ]).then(([nb, mn, bn, km, dg]) => {
      if (nb.status === 'fulfilled') setNoiBat(nb.value);
      else setLoi(layThongBaoLoi(nb.reason));
      // Mục "mới nhất" chỉ hiện hàng giá gốc: hàng đang giảm đã có ở mục khuyến mãi
      if (mn.status === 'fulfilled') setMoiNhat(mn.value.noiDung.filter((sp) => phanTramGiam(sp.giaBan, sp.giaGoc) === 0).slice(0, SO_SP_MOI_NHAT));
      if (bn.status === 'fulfilled') setBanners(bn.value);
      if (km.status === 'fulfilled') setKhuyenMai(km.value.noiDung);
      if (dg.status === 'fulfilled') setDanhGias(dg.value);
    }).finally(() => setDangTai(false));
  }, []);


  return (
    <div className="home">
      <Hero noiBat={noiBat} khuyenMai={khuyenMai} moiNhat={moiNhat} dangTai={dangTai} />
      <BrandStrip thuongHieu={thuongHieu} />

      {loi && <div className="container section-tight"><ErrorMessage>{loi}</ErrorMessage></div>}

      <CategoryBento danhMucs={danhMucs} dangTai={dangTaiDanhMuc} />

      {(dangTai || khuyenMai.length > 0) && (
        <Reveal as="section" className="section container" aria-labelledby="km-title">
          <SectionHead tieuDe={<span id="km-title">Sản phẩm khuyến mãi</span>} to={LINK_KHUYEN_MAI} />
          {/* Lưới cố định 2 hàng × 4 để thấy đủ 8 sản phẩm khuyến mãi, không cần cuộn */}
          <div className="product-grid home-promo-grid">
            {dangTai
              ? Array.from({ length: SO_SP_KHUYEN_MAI }, (_, i) => <ProductCardSkeleton key={i} />)
              : khuyenMai.map((sp, i) => (
                <div className="reveal-item" style={{ '--i': i }} key={sp.id}><ProductCard sanPham={sp} /></div>
              ))}
          </div>
        </Reveal>
      )}

      <PromoBanners banners={banners} />

      {(dangTai || moiNhat.length > 0) && (
        <Reveal as="section" className="section container" aria-labelledby="mn-title">
          <SectionHead tieuDe={<span id="mn-title">Sản phẩm mới nhất</span>} to="/san-pham?sapXep=moi_nhat" />
          <ProductCarousel sanPhams={moiNhat} dangTai={dangTai} badge="Mới" nhan="Sản phẩm mới nhất" dieuHuong="khong" />
        </Reveal>
      )}

      {(dangTai || noiBat.length > 0) && (
        <Reveal as="section" className="section container" aria-labelledby="nb-title">
          <SectionHead tieuDe={<span id="nb-title">Sản phẩm nổi bật</span>} to="/san-pham?sapXep=pho_bien" />
          <ProductCarousel sanPhams={noiBat} dangTai={dangTai} nhan="Sản phẩm nổi bật" dieuHuong="khong" />
        </Reveal>
      )}

      <BrandBanner />
      <CustomerReviews danhGias={danhGias} dangTai={dangTai} />
    </div>
  );
}
