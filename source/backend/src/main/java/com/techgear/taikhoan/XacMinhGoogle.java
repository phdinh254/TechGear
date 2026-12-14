package com.techgear.taikhoan;

/** Xác minh ID token (credential) do nút "Đăng nhập bằng Google" (Google Identity Services) trả về. */
public interface XacMinhGoogle {

    String TOKEN_KHONG_HOP_LE = "Phiên đăng nhập Google không hợp lệ, vui lòng thử lại";

    /**
     * @return thông tin tài khoản Google trong token
     * @throws com.techgear.chung.loi.ApiException 401 khi token sai chữ ký, hết hạn, sai ứng dụng; 400 khi chưa cấu hình Client ID
     */
    ThongTinGoogle xacMinh(String credential);

    /** {@code hoTen} có thể null khi tài khoản Google không chia sẻ tên. */
    record ThongTinGoogle(String email, boolean daXacMinhEmail, String hoTen) {
    }
}
