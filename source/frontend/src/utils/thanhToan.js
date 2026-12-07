// Quy tắc thanh toán trực tuyến PayOS phía giao diện (backend vẫn kiểm lại khi tạo link)

/** Link thanh toán hết hạn sau từng này phút kể từ lúc đặt (khớp ThanhToanService.HAN_THANH_TOAN). */
export const HAN_THANH_TOAN_PHUT = 30;

/** Đơn PayOS chưa trả, còn chờ xác nhận và chưa quá hạn thì hiện nút "Thanh toán ngay". */
export function coTheThanhToanNgay(don, bayGio = Date.now()) {
  if (!don || don.phuongThucThanhToan !== 'payos') return false;
  if (don.trangThaiThanhToan !== 'chua_thanh_toan' || don.trangThai !== 'cho_xac_nhan') return false;
  return bayGio < Date.parse(don.ngayDat) + HAN_THANH_TOAN_PHUT * 60_000;
}

export function nhanPhuongThuc(phuongThuc) {
  return phuongThuc === 'payos' ? 'Thanh toán qua PayOS' : 'Thanh toán khi nhận hàng';
}

/**
 * Khung hiển thị của trang kết quả: thanh_cong | da_tra_don_huy (tiền về khi đơn đã hủy – chờ hoàn tiền)
 * | da_tra_lan_khac (giao dịch này hỏng nhưng đơn đã trả ở lần khác) | that_bai | cho_xu_ly | khong_hop_le.
 */
export function chonGiaoDienKetQua(kq) {
  if (!kq?.hopLe) return 'khong_hop_le';
  if (kq.trangThai === 'thanh_cong') return kq.trangThaiDon === 'da_huy' ? 'da_tra_don_huy' : 'thanh_cong';
  if (kq.trangThai === 'that_bai') return kq.trangThaiThanhToan === 'da_thanh_toan' ? 'da_tra_lan_khac' : 'that_bai';
  return 'cho_xu_ly';
}

// ---- Trang thanh toán (/thanh-toan/:maDonHang) ----

/** Số giây còn lại tới hạn thanh toán (làm tròn xuống, không âm). */
export function giayConLai(hetHanIso, bayGio = Date.now()) {
  return Math.max(0, Math.floor((Date.parse(hetHanIso) - bayGio) / 1000));
}

export function dinhDangDongHo(giay) {
  const hai = (n) => String(n).padStart(2, '0');
  return `${hai(Math.floor(giay / 60))}:${hai(giay % 60)}`;
}

/**
 * Mở trang thanh toán: link đã nhớ còn chờ → dùng lại (không tốn lượt thử, không sinh thêm QR); đã trả → sang trang
 * kết quả; chưa có / đã hủy / không hợp lệ → tạo link mới.
 */
export function chonHanhDongKhiMo(daNho, ketQua) {
  if (!daNho || !ketQua?.hopLe) return 'tao_moi';
  if (ketQua.trangThai === 'cho_xu_ly') return 'dung_lai';
  if (ketQua.trangThai === 'thanh_cong') return 'sang_ket_qua';
  return 'tao_moi';
}

// ---- Trang thanh toán bằng mã QR ----

/** Tên ngân hàng theo mã BIN Napas của tài khoản nhận (PayOS trả "bin"); không có trong danh sách thì hiện mã. */
const NGAN_HANG = {
  970422: 'MB Bank (Quân Đội)', 970436: 'Vietcombank', 970407: 'Techcombank', 970416: 'ACB', 970418: 'BIDV',
  970415: 'VietinBank', 970432: 'VPBank', 970423: 'TPBank', 970403: 'Sacombank', 970405: 'Agribank', 970448: 'OCB',
  970441: 'VIB', 970426: 'MSB', 970443: 'SHB', 970437: 'HDBank', 970454: 'Viet Capital Bank', 970429: 'SCB',
  970431: 'Eximbank', 970440: 'SeABank', 970449: 'LPBank', 970425: 'ABBANK', 970427: 'VietABank', 970428: 'Nam A Bank',
  970400: 'Saigonbank', 970452: 'KienlongBank', 970430: 'PG Bank', 970419: 'NCB', 970433: 'VietBank', 970438: 'BaoViet Bank',
  970409: 'BacABank', 970412: 'PVcomBank', 970414: 'MBV', 970439: 'Public Bank', 970457: 'Woori Bank', 970458: 'UOB',
  971005: 'ViettelMoney', 971011: 'VNPT Money', 963388: 'TIMO', 546034: 'CAKE by VPBank', 546035: 'Ubank by VPBank',
};

export function tenNganHang(bin) {
  if (!bin) return 'Ngân hàng nhận';
  return NGAN_HANG[Number(bin)] || `Mã ngân hàng ${bin}`;
}
