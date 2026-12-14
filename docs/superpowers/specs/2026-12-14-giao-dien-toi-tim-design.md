# Giao diện tối tím (theo ảnh `docs/ytuong.png`)

## Mục đích
Đổi toàn bộ giao diện khách hàng của TechGear sang phong cách trong ảnh ý tưởng: nền tối tím than, nhấn gradient tím → xanh, hiệu ứng neon, khối kính mờ. Thay thế bảng màu trắng ngà/đen hiện tại.

## Phạm vi
- **Có:** mọi trang trong khung `.app` (Layout): trang chủ, danh sách, chi tiết sản phẩm, giỏ hàng, thanh toán, kết quả thanh toán, tài khoản, đơn hàng, yêu thích, tra cứu đơn, liên hệ, chính sách, 404, đăng nhập/đăng ký/quên mật khẩu; Header, mega menu, ô tìm kiếm, Footer, toast.
- **Không:** trang quản trị (`.admin-shell`) giữ nguyên giao diện sáng. Không thêm nút chuyển sáng/tối. Không thêm trang Blog (menu trong ảnh có Blog nhưng dự án chưa có trang này → bỏ mục đó). Không đổi API/backend.
- **Thất bại nếu:** chữ khó đọc (tương phản < 4.5:1 cho nội dung), trang quản trị bị tối theo, hoặc luồng mua hàng / thanh toán QR / chọn địa chỉ bị hỏng.

## Cách làm (đã chọn: cách 1)
| Cách | Đánh đổi |
|---|---|
| **1. Bộ màu tối gắn vào `.app` + soát từng file CSS** ✅ | Ít đụng React, admin không bị ảnh hưởng |
| 2. Chế độ sáng/tối có nút chuyển | Gấp đôi công soát lỗi, không được yêu cầu |
| 3. Viết lại CSS từ đầu | Rủi ro làm hỏng trang thanh toán/địa chỉ vừa làm |

## Thiết kế

### Bảng màu (ghi đè token trong `.app`, cùng tên biến)
- Nền: `--bg` #07061a (đen tím), `--surface` #100e26, `--surface-2` #17143a; viền `--line` rgba(255,255,255,.08), `--line-strong` rgba(255,255,255,.14).
- Chữ: `--ink` #ffffff, `--text` #d9d6ee, `--muted` #9a96b8, `--subtle` #6c6890.
- Chủ đạo `--blue-*` → thang tím: 500 #7c3aed, 600 #6d28d9, 400 #a78bfa, 100/50 tím trong suốt. Nhấn `--accent-*` → xanh cyan/xanh dương (#3b82f6 → #22d3ee).
- Gradient thương hiệu `--grad`: 100deg #a855f7 → #6366f1 → #3b82f6. Dùng cho nút chính, chữ nhấn (`.text-gradient`), gạch chân menu đang chọn, chấm số giỏ hàng.
- Trạng thái (sale/success/warning/danger) giữ sắc độ, nền đổi sang bản trong suốt hợp nền tối.
- `body` của trang khách: nền tối (đặt qua `.app` phủ toàn chiều cao); admin giữ nền sáng.

### Thành phần dùng chung
- **Nút chính:** nền gradient, chữ trắng, bo tròn, quầng sáng tím khi hover. **Nút phụ:** viền mờ trắng 15%, nền trong suốt.
- **Thẻ / khối:** nền `--surface` hơi trong suốt + viền mờ; khối nổi bật dùng kính mờ (backdrop-filter blur).
- **Khung ảnh sản phẩm:** *(quyết định của mình)* ảnh sản phẩm thật đều nền trắng, nên khung ảnh giữ nền sáng (trắng → tím rất nhạt), bo góc, nằm trong thẻ tối — tránh ô vuông trắng cụt.
- **Form:** ô nhập nền tối, viền mờ, focus viền tím + ring.
- Font giữ Be Vietnam Pro; tiêu đề hero dùng weight 800, in nghiêng như ảnh.

### Header (như ảnh)
Nền tối trong suốt + blur, đường kẻ mờ dưới. Logo chữ "Tech" trắng + "Gear" gradient. Menu giữa: Trang chủ · Sản phẩm ▾ (mega menu) · Danh mục ▾ · Khuyến mãi · Liên hệ; mục đang chọn có nền pill mờ + gạch chân gradient. Bên phải: ô tìm kiếm bo tròn viền mờ, icon tài khoản, giỏ hàng có chấm số tím. Thanh thông báo trên cùng giữ, đổi sang tông tối. Giữ nguyên hành vi hiện có (gợi ý tìm kiếm, menu mobile). *(Chi tiết "Sản phẩm" vs "Danh mục" để người làm khớp với mega menu hiện có.)*

### Hero trang chủ
- Trái: nhãn pill "⚡ Phụ kiện công nghệ cao cấp", tiêu đề lớn **Tech**_Gear_ (Gear gradient), dòng "Nâng tầm trải nghiệm công nghệ **của bạn**", mô tả ngắn, nút "Mua ngay" (gradient) + "Khám phá thêm" (nút tròn play viền mờ → `/san-pham`).
- Phải: slider sản phẩm nổi bật hiện có (dữ liệu API), mỗi slide là ảnh sản phẩm trên "bệ" elip phát sáng, phía sau là vòng cung neon tím (CSS). Kèm tên + giá nhỏ. Chấm điều hướng bên trái dưới, mũi tên tròn bên phải dưới như ảnh.
- Nền hero: gradient tím đậm + vài quầng sáng mờ (CSS, không dùng ảnh dựng).
- Bỏ 2 ô phụ (Khuyến mãi / Hàng mới) bên phải hero cũ *(quyết định của mình — ảnh không có; các mục này vẫn có section riêng bên dưới)*.
- Dải 4 cam kết: khung kính mờ ngang, 4 cột có vạch ngăn, icon viền gradient: Hàng chính hãng 100% · Giao hàng nhanh · Đổi trả dễ dàng · Hỗ trợ 24/7 (giữ nội dung động miễn phí giao hàng nếu có cấu hình).

### Các trang còn lại
Chủ yếu nhờ token. Soát ~114 chỗ ghi cứng màu trắng/rgba trong `styles/*.css` (trừ admin.css), sửa những chỗ làm nền trắng/chữ đen trên nền tối. Footer: nền tối hơn nền chính, viền trên mờ. Trang thanh toán QR: mã QR giữ trên nền trắng để quét được.

## Để lại cho người làm
Giá trị màu chính xác có thể tinh chỉnh khi xem thực tế, miễn đạt tương phản. Cách tổ chức CSS (thêm `theme-dark.css` hay sửa trực tiếp file) tùy, miễn admin.css không bị ảnh hưởng.

## Kiểm tra
`npm run build` thành công; mở từng trang trong phạm vi ở desktop và mobile (Chrome) để soát chữ chìm / khối trắng; trang `/admin` vẫn sáng; luồng thêm giỏ → thanh toán chạy được.

## Cập nhật 2026-12-14: chuyển sang nền sáng
Người dùng thích nền sáng hơn → giữ tông tím và bố cục mới, đổi nền sang trắng / xám tím rất nhạt (`--bg` #f8f7fc, `--surface` #fff, chữ `--ink` #15112e). Gradient tím → xanh giữ cho nút chính, logo, menu đang chọn. Thanh thông báo và footer dùng tím than. Hero: cảnh sản phẩm cắt từ `docs/ytuong.png` (`public/images/hero-san-khau.jpg`) đặt trong khung tối bo góc bên phải, thẻ sản phẩm nổi bật nổi ở góc dưới trái khung. File giao diện: `styles/theme-tim.css` (thay `theme-dark.css`).
