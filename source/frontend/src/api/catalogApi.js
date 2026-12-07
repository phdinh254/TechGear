import axiosClient from './axiosClient';

const catalogApi = {
  layDanhMuc: () => axiosClient.get('/danh-muc'),
  layThuongHieu: () => axiosClient.get('/thuong-hieu'),
  timSanPham: (thamSo, config = {}) => axiosClient.get('/san-pham', { ...config, params: thamSo }),
  laySanPhamNoiBat: () => axiosClient.get('/san-pham/noi-bat'),
  /** Sản phẩm đang giảm giá, phần trăm giảm cao nhất trước. */
  laySanPhamKhuyenMai: (kichThuoc = 10) =>
    axiosClient.get('/san-pham', { params: { khuyenMai: true, sapXep: 'giam_gia', kichThuoc } }),
  /** Đánh giá đã duyệt từ 4 sao, có nội dung, mới nhất trước – cho trang chủ. */
  layDanhGiaNoiBat: (kichThuoc = 6) => axiosClient.get('/danh-gia/noi-bat', { params: { kichThuoc } }),
  layChiTietSanPham: (slug, config = {}) => axiosClient.get(`/san-pham/${slug}`, config),
  layDanhGiaSanPham: (slug, trang = 0, config = {}) =>
    axiosClient.get(`/san-pham/${slug}/danh-gia`, {
      ...config,
      params: { trang, kichThuoc: 5 },
    }),
};

export default catalogApi;
