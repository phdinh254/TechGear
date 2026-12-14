# Giao diện tối tím – Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Đổi giao diện khách hàng sang phong cách tối tím/neon theo `docs/ytuong.png`, admin giữ sáng.

**Architecture:** Ghi đè token màu trong selector `.app` (file mới `styles/theme-dark.css`, import sau `tokens.css`), rồi sửa các chỗ màu ghi cứng trong từng file CSS khách hàng; làm lại markup Header (logo, nav) và Hero trang chủ.

**Tech Stack:** React 18 + Vite 5, CSS thuần (không có framework test frontend → kiểm tra bằng `npm run build` + xem trên trình duyệt).

**Spec:** `docs/superpowers/specs/2026-12-14-giao-dien-toi-tim-design.md`

## Global Constraints
- Không sửa `styles/admin.css`; `/admin` phải vẫn sáng.
- Tương phản chữ nội dung ≥ 4.5:1 trên nền tối.
- Khung ảnh sản phẩm giữ nền sáng; mã QR thanh toán trên nền trắng.
- Không thêm thư viện. Commit thẳng `main`, không thêm dòng Co-Authored-By.

## Review Focus
- Toast, modal, dropdown được render ngoài `.app` (portal) → không nhận token tối: kiểm tra từng cái.
- Trang đăng nhập/đăng ký (AuthLayout) có nằm trong `.app` không → phải tối.
- Ô `<select>`/`<option>` của AddressPicker: option nền trắng chữ trắng trên Windows → đặt `color-scheme: dark`.
- Skeleton loading màu sáng nhấp nháy trên nền tối.
- Mobile: menu trượt và thanh mua hàng cố định ở PDP.

---

### Task 1: Token tối + base
**Files:** Create `src/styles/theme-dark.css`; Modify `src/index.css`, `src/styles/base.css`
- [ ] Ghi đè token trong `.app` theo spec (bg #07061a, surface #100e26, surface-2 #17143a, ink #fff, text #d9d6ee, muted #9a96b8, blue-* thang tím 500 #7c3aed, `--grad`), `color-scheme: dark`, nền `.app`.
- [ ] base.css: nút chính dùng `--grad`, `.text-gradient` dùng `--grad`, form/inputs nền tối.
- [ ] `npm run build` thành công.

### Task 2: Header
**Files:** `src/components/Header.jsx`, `src/styles/header.css`
- [ ] Logo "Tech" trắng + "Gear" gradient; nav đang chọn: pill mờ + gạch chân gradient; header blur nền tối; ô tìm kiếm pill viền mờ; chấm giỏ hàng tím; announcement/mega/search panel tông tối.

### Task 3: Hero + dải cam kết
**Files:** `src/pages/HomePage.jsx`, `src/styles/home.css`
- [ ] Hero 2 cột: copy cố định (nhãn ⚡, tiêu đề TechGear, dòng phụ, 2 nút) + slider sản phẩm trên bệ phát sáng, vòng cung neon; bỏ `hero-side`; dải 4 cam kết kính mờ (Hàng chính hãng 100% · Giao hàng nhanh · Đổi trả dễ dàng · Hỗ trợ 24/7).
- [ ] Soát phần còn lại của home.css.

### Task 4: Soát các trang còn lại
**Files:** `styles/{product,catalog,pdp,checkout,payment,account,footer}.css`, các inline style trong JSX nếu có
- [ ] Thay màu trắng/đen ghi cứng bằng token; khung ảnh sản phẩm sáng; QR nền trắng.

### Task 5: Kiểm tra & commit
- [ ] `npm run build`; xem trang chủ, danh sách, chi tiết, giỏ, thanh toán, tài khoản, đăng nhập, /admin trên desktop + mobile.
- [ ] Rebuild container frontend; commit.
