import { useEffect, useId, useMemo, useRef, useState } from 'react';
import Icon from './Icon.jsx';

/*
 * Chọn Tỉnh / thành phố → Phường / xã theo đơn vị hành chính 2 cấp (từ 01/07/2025: 34 tỉnh/thành).
 * Danh mục nằm ở public/data/don-vi-hanh-chinh.json (nguồn: provinces.open-api.vn, API v2),
 * chỉ tải khi form địa chỉ được mở và dùng chung cho mọi form trong phiên.
 */
const TIEN_TO = /^(Tỉnh|Thành phố|Phường|Xã|Đặc khu)\s+/;
const soSanhTen = (a, b) => a.replace(TIEN_TO, '').localeCompare(b.replace(TIEN_TO, ''), 'vi');

let taiDanhMuc = null;
function layDanhMuc() {
  if (!taiDanhMuc) {
    taiDanhMuc = fetch('/data/don-vi-hanh-chinh.json')
      .then((r) => { if (!r.ok) throw new Error(`HTTP ${r.status}`); return r.json(); })
      // Xếp theo tên riêng, bỏ tiền tố: An Giang, Bắc Ninh, Cà Mau… thay vì dồn "Thành phố…" lên trước "Tỉnh…"
      .then((ds) => ds
        .map((t) => ({ ...t, phuongXa: t.phuongXa.slice().sort(soSanhTen) }))
        .sort((a, b) => soSanhTen(a.ten, b.ten)))
      .catch((e) => { taiDanhMuc = null; throw e; });
  }
  return taiDanhMuc;
}

/** Bỏ dấu, chữ thường, bỏ tiền tố "Tỉnh/Thành phố/Phường/Xã/Đặc khu" để tìm "ba dinh" ra "Phường Ba Đình". */
const chuanHoa = (s) => s.normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/đ/gi, 'd').toLowerCase();
const boTienTo = (s) => s.replace(/^(tinh|thanh pho|phuong|xa|dac khu)\s+/, '');

/** Ô chọn có tìm kiếm (combobox). value là tên đầy đủ; giá trị cũ không có trong danh sách vẫn được giữ và hiển thị. */
function Combobox({ nhan, value, options, onChange, placeholder, disabled, dangTai, autoComplete }) {
  const id = useId();
  const [mo, setMo] = useState(false);
  const [tuKhoa, setTuKhoa] = useState('');
  const [viTri, setViTri] = useState(0);
  const gocRef = useRef(null);
  const timRef = useRef(null);
  const dsRef = useRef(null);

  const loc = useMemo(() => {
    const k = boTienTo(chuanHoa(tuKhoa.trim()));
    if (!k) return options;
    return options.filter((o) => chuanHoa(o).includes(k));
  }, [options, tuKhoa]);

  useEffect(() => {
    if (!mo) return undefined;
    const dong = (e) => { if (!gocRef.current?.contains(e.target)) setMo(false); };
    document.addEventListener('pointerdown', dong);
    return () => document.removeEventListener('pointerdown', dong);
  }, [mo]);

  useEffect(() => {
    if (!mo) return;
    setTuKhoa('');
    const i = options.indexOf(value);
    setViTri(i >= 0 ? i : 0);
    requestAnimationFrame(() => {
      timRef.current?.focus();
      dsRef.current?.querySelector('[aria-selected="true"]')?.scrollIntoView({ block: 'center' });
    });
  }, [mo]); // eslint-disable-line react-hooks/exhaustive-deps

  useEffect(() => { setViTri(0); }, [tuKhoa]);

  useEffect(() => {
    dsRef.current?.children[viTri]?.scrollIntoView({ block: 'nearest' });
  }, [viTri]);

  const chon = (o) => {
    onChange(o);
    setMo(false);
    gocRef.current?.querySelector('.combo-trigger')?.focus();
  };

  const phim = (e) => {
    if (e.key === 'ArrowDown') { e.preventDefault(); setViTri((i) => Math.min(i + 1, loc.length - 1)); }
    else if (e.key === 'ArrowUp') { e.preventDefault(); setViTri((i) => Math.max(i - 1, 0)); }
    else if (e.key === 'Enter') { e.preventDefault(); if (loc[viTri]) chon(loc[viTri]); }
    else if (e.key === 'Escape') { e.preventDefault(); setMo(false); gocRef.current?.querySelector('.combo-trigger')?.focus(); }
    else if (e.key === 'Tab') setMo(false);
  };

  return (
    <div className="field combo" ref={gocRef}>
      <span id={`${id}-nhan`}>{nhan}</span>
      <div className="combo-box">
        {/* Ô ẩn để form tự kiểm tra "bắt buộc" và hiện thông báo ngay tại ô chọn */}
        <input className="combo-native" tabIndex={-1} aria-hidden="true" required value={value} onChange={() => {}} autoComplete={autoComplete} />
        <button
          type="button"
          className={`combo-trigger${value ? '' : ' is-empty'}`}
          aria-haspopup="listbox"
          aria-expanded={mo}
          aria-labelledby={`${id}-nhan ${id}-gt`}
          disabled={disabled}
          onClick={() => setMo((m) => !m)}
          onKeyDown={(e) => { if (e.key === 'ArrowDown' && !mo) { e.preventDefault(); setMo(true); } }}
        >
          <span id={`${id}-gt`}>{dangTai ? 'Đang tải danh sách…' : value || placeholder}</span>
          <Icon name="chevronDown" size={18} />
        </button>
        {mo && (
          <div className="combo-pop">
            <div className="combo-search">
              <Icon name="search" size={16} />
              <input
                ref={timRef}
                type="text"
                role="combobox"
                aria-expanded="true"
                aria-controls={`${id}-ds`}
                aria-activedescendant={loc[viTri] ? `${id}-o${viTri}` : undefined}
                aria-label={`Tìm ${nhan.toLowerCase()}`}
                placeholder="Gõ để tìm, không cần dấu"
                value={tuKhoa}
                onChange={(e) => setTuKhoa(e.target.value)}
                onKeyDown={phim}
              />
            </div>
            <ul className="combo-list" role="listbox" id={`${id}-ds`} ref={dsRef} aria-labelledby={`${id}-nhan`}>
              {loc.length === 0 ? (
                <li className="combo-empty">Không tìm thấy “{tuKhoa}”</li>
              ) : loc.map((o, i) => (
                <li
                  key={o}
                  id={`${id}-o${i}`}
                  role="option"
                  aria-selected={o === value}
                  className={i === viTri ? 'is-active' : undefined}
                  onPointerEnter={() => setViTri(i)}
                  onPointerDown={(e) => e.preventDefault()}
                  onClick={() => chon(o)}
                >
                  <span>{o}</span>
                  {o === value && <Icon name="check" size={16} />}
                </li>
              ))}
            </ul>
          </div>
        )}
      </div>
    </div>
  );
}

/**
 * Cặp ô Tỉnh / thành phố + Phường / xã. Đặt trực tiếp trong .form-grid (trả về 2 ô cạnh nhau).
 * onChange({ tinhThanh, phuongXa }) – đổi tỉnh sẽ xóa phường/xã đã chọn.
 */
export default function AddressPicker({ tinhThanh, phuongXa, onChange }) {
  const [danhMuc, setDanhMuc] = useState(null);
  const [loi, setLoi] = useState(false);

  useEffect(() => {
    let huy = false;
    layDanhMuc().then((ds) => { if (!huy) setDanhMuc(ds); }).catch(() => { if (!huy) setLoi(true); });
    return () => { huy = true; };
  }, []);

  const dsTinh = useMemo(() => {
    const ten = (danhMuc || []).map((t) => t.ten);
    // Địa chỉ cũ lưu theo tên cũ (VD "Hà Nội") vẫn hiện được, khách có thể chọn lại theo tên mới
    return tinhThanh && !ten.includes(tinhThanh) ? [tinhThanh, ...ten] : ten;
  }, [danhMuc, tinhThanh]);

  const dsPhuong = useMemo(() => {
    const ten = danhMuc?.find((t) => t.ten === tinhThanh)?.phuongXa || [];
    return phuongXa && !ten.includes(phuongXa) ? [phuongXa, ...ten] : ten;
  }, [danhMuc, tinhThanh, phuongXa]);

  // Không tải được danh mục: quay về ô nhập tay để vẫn đặt hàng được
  if (loi) {
    return (
      <>
        <label className="field">Tỉnh / thành phố<input required maxLength="100" autoComplete="address-level1" value={tinhThanh} onChange={(e) => onChange({ tinhThanh: e.target.value, phuongXa })} /></label>
        <label className="field">Phường / xã<input required maxLength="100" autoComplete="address-level2" value={phuongXa} onChange={(e) => onChange({ tinhThanh, phuongXa: e.target.value })} /></label>
      </>
    );
  }

  return (
    <>
      <Combobox
        nhan="Tỉnh / thành phố"
        value={tinhThanh}
        options={dsTinh}
        dangTai={!danhMuc}
        disabled={!danhMuc}
        placeholder="Chọn tỉnh / thành phố"
        autoComplete="address-level1"
        onChange={(t) => onChange({ tinhThanh: t, phuongXa: t === tinhThanh ? phuongXa : '' })}
      />
      <Combobox
        nhan="Phường / xã"
        value={phuongXa}
        options={dsPhuong}
        disabled={!danhMuc || !tinhThanh}
        placeholder={tinhThanh ? 'Chọn phường / xã' : 'Chọn tỉnh / thành phố trước'}
        autoComplete="address-level2"
        onChange={(p) => onChange({ tinhThanh, phuongXa: p })}
      />
    </>
  );
}
