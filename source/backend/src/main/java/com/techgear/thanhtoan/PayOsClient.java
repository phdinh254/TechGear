package com.techgear.thanhtoan;

/** Lời gọi API PayOS (https://payos.vn/docs/api/); tách interface để giả lập ở dev và thay bằng bản giả khi kiểm thử. */
public interface PayOsClient {

    /** Dữ liệu tạo link; {@code expiredAt} là Unix giây. */
    record YeuCauLink(long orderCode, long amount, String description, String returnUrl, String cancelUrl, long expiredAt) {
    }

    /**
     * Link vừa tạo. {@code qrCode} là chuỗi VietQR (EMVCo) để tự vẽ mã QR; {@code bin} là mã ngân hàng (Napas) của tài khoản
     * nhận; {@code description} là nội dung chuyển khoản PayOS dùng để đối soát. Các trường QR có thể null.
     */
    record LinkThanhToan(String checkoutUrl, String paymentLinkId, String qrCode, String bin, String accountNumber,
                         String accountName, String description) {
        LinkThanhToan(String checkoutUrl, String paymentLinkId) {
            this(checkoutUrl, paymentLinkId, null, null, null, null, null);
        }
    }

    /** {@code status}: PENDING | PROCESSING | PAID | CANCELLED | EXPIRED. */
    record ThongTinLink(long orderCode, long amount, long amountPaid, String status) {
    }

    LinkThanhToan taoLink(YeuCauLink yc);

    ThongTinLink layThongTin(long orderCode);
}
