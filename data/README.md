# Bộ sản phẩm mẫu bổ sung

24 sản phẩm chính hãng (9 Anker, 5 Soundcore, 10 Logitech) với ảnh thật nền trắng, tên đầy đủ, mô tả dài nhiều
mục (HTML), 6–10 dòng thông số kỹ thuật mỗi sản phẩm, biến thể, giá và tồn kho. Bổ sung vào dữ liệu đang có, không
xóa hay sửa sản phẩm cũ.

| Thành phần | Nội dung |
|---|---|
| `san-pham-mau.sql` | Danh mục mới **Sạc không dây**, thương hiệu **Soundcore**, sản phẩm, thông số, tùy chọn, biến thể, ảnh, tồn kho ban đầu |
| `anh-san-pham/` | 41 ảnh JPG 1200×1200, nền trắng, sản phẩm căn giữa; tên file `<slug>-<thứ tự>.jpg`, ảnh `-1` là ảnh chính |
| `anh-danh-muc/` | 4 ảnh ô danh mục ở trang chủ (sản phẩm thật ghép trên nền ngà); `san-pham-mau.sql` gán vào danh mục nếu danh mục còn ảnh mẫu cũ hoặc chưa có ảnh |
| `tao-anh-danh-muc.py` | Tạo lại ảnh danh mục từ `anh-san-pham/` (cần Python + Pillow): `python data/tao-anh-danh-muc.py data/anh-san-pham data/anh-danh-muc` |
| `nap-du-lieu.ps1` | Chép ảnh vào `source/backend/uploads/san-pham/` và `uploads/danh-muc/` rồi chạy file SQL |

## Cách nạp

Cần: CSDL đã có lược đồ (chạy backend ít nhất một lần), MySQL đang chạy.

```powershell
# Từ thư mục gốc dự án – mặc định nạp vào container techgear-mysql (docker compose up -d)
powershell -ExecutionPolicy Bypass -File data\nap-du-lieu.ps1

# MySQL cài trên máy
powershell -ExecutionPolicy Bypass -File data\nap-du-lieu.ps1 -MySql "C:\duong-dan\mysql.exe" -Port 3306 -User root -Password "" -Database techgear
```

Làm tay: chép `data/anh-san-pham/*.jpg` vào `source/backend/uploads/san-pham/`, rồi chạy
`docker exec -i techgear-mysql mysql --default-character-set=utf8mb4 -utechgear -ptechgear techgear < data/san-pham-mau.sql`.

- Chạy lại nhiều lần không sao: sản phẩm đã có slug thì bỏ qua (script in ra số sản phẩm mới nạp).
- Sau `docker compose down -v` cần nạp lại. Chạy cả hệ thống bằng Docker (`--profile app`): ảnh phải nằm trong
  volume `techgear-uploads` – chép bằng `docker cp data/anh-san-pham/. <container-backend>:/app/uploads/san-pham/`.
- Giá bán là giá tham khảo thị trường Việt Nam, đặt cho mục đích demo.

## Nguồn ảnh và thông số

Ảnh lấy từ trang sản phẩm chính hãng (ảnh studio của hãng), đã ghép nền trắng, cắt sát và xóa logo giải thưởng/chứng
nhận in đè. **Ảnh thuộc bản quyền của Anker Innovations và Logitech**, chỉ dùng minh họa trong đồ án học tập, không dùng
cho mục đích thương mại. Thông số tổng hợp từ cùng các trang này (trang Soundcore là bản tiếng Việt).

| Sản phẩm (slug) | Trang chính hãng |
|---|---|
| `cu-sac-anker-prime-100w-3-cong-gan` | https://www.anker.com/products/a2688-anker-prime-charger-100w-3-ports-gan |
| `cu-sac-anker-prime-160w-3-cong-man-hinh` | https://www.anker.com/products/a2687-anker-prime-charger-160w-3-ports-gan |
| `cu-sac-anker-nano-45w-man-hinh-gap-180` | https://www.anker.com/products/a121d-45w-usb-c-fast-charger-foldable-plug-compact |
| `de-sac-khong-day-anker-prime-3-in-1-maggo-aircool` | https://www.anker.com/products/a25x7-anker-prime-qi2-wireless-charging-station-25w-3-in-1-stand |
| `sac-du-phong-anker-maggo-10000mah-slim-qi2` | https://www.anker.com/products/a1664-maggo-10000mah-power-bank |
| `sac-du-phong-anker-nano-5000mah-maggo-slim` | https://www.anker.com/products/a1665-5k-ultra-slim-qi2-power-bank |
| `sac-du-phong-anker-prime-26250mah-300w` | https://www.anker.com/products/a110a-anker-prime-26k-300w-power-bank |
| `cap-usb-c-anker-prime-240w-ben-soi-tai-che` | https://www.anker.com/products/a88e2-anker-prime-usb-c-cable-3-ft-240w-upcycled-braided |
| `cap-usb-c-anker-nylon-100w-3m` | https://www.anker.com/products/a8758 |
| `tai-nghe-soundcore-liberty-4-nc` | https://www.soundcore.com/vn/products/liberty-4-nc-a3947z11 |
| `tai-nghe-chup-tai-soundcore-space-q45` | https://www.soundcore.com/vn/products/space-q45-a3040011 |
| `tai-nghe-soundcore-space-a40` | https://www.soundcore.com/vn/products/space-a40-a3936011 |
| `loa-bluetooth-soundcore-motion-300` | https://www.soundcore.com/vn/products/motion-300-speaker-a3135011 |
| `loa-bluetooth-soundcore-boom-2` | https://www.soundcore.com/vn/products/boom2-bluetooth-speaker-for-bass |
| `chuot-logitech-mx-anywhere-3s` | https://www.logitech.com/en-us/shop/p/mx-anywhere-3s.910-006925 |
| `chuot-gaming-logitech-g-pro-x-superlight-2` | https://www.logitech.com/en-us/shop/p/pro-x2-superlight-wireless-mouse.910-006636 |
| `chuot-cong-thai-hoc-logitech-lift-vertical` | https://www.logitech.com/en-us/shop/p/lift-vertical-ergonomic-mouse.910-006472 |
| `chuot-khong-day-logitech-signature-m650` | https://www.logitech.com/en-us/shop/p/m650-signature-wireless-mouse |
| `chuot-logitech-pebble-mouse-2-m350s` | https://www.logitech.com/en-us/shop/p/pebble-2-m350s-wireless-mouse.910-008038 |
| `chuot-gaming-logitech-g502-x-plus` | https://www.logitech.com/en-us/shop/p/g502-x-plus-wireless-lightforce.910-006160 |
| `ban-phim-khong-day-logitech-mx-keys-s` | https://www.logitech.com/en-us/shop/p/mx-keys-s.920-011406 |
| `ban-phim-co-khong-day-logitech-pop-keys` | https://www.logitech.com/en-us/shop/p/pop-keys-wireless-mechanical.920-010709 |
| `ban-phim-gaming-logitech-g515-lightspeed-tkl` | https://www.logitech.com/en-us/shop/p/g515-tkl-wireless-keyboard |
| `tai-nghe-logitech-zone-vibe-100` | https://www.logitech.com/en-us/shop/p/zone-vibe-100-wireless.981-001256 |

## Ảnh sản phẩm đã tách nền

88 ảnh sản phẩm đã được tách nền thành WebP trong suốt (`anh-tach-nen/`, tên `<slug>-<thứ tự>.webp`) bằng
`tach-nen-anh.py` (thư viện rembg, mô hình `isnet-general-use`; 4 ảnh khó làm lại bằng `u2net`). Hai ảnh tách không
đạt (`cu-sac-samsung-25w-1`, `sac-du-phong-xiaomi-20000-1`) giữ ảnh gốc. Ảnh Wikimedia dùng theo giấy phép ghi ở
`docs/nguon-anh-mau.md`.

Áp dụng cho một CSDL (sau khi đã có dữ liệu mẫu):

```powershell
Copy-Item data\anh-tach-nen\*.webp source\backend\uploads\san-pham\
Get-Content data\anh-tach-nen.sql -Encoding UTF8 | docker exec -i techgear-mysql mysql --default-character-set=utf8mb4 -utechgear -ptechgear techgear
```

Tách nền lại (chạy trong container Python, không cần cài Python): xem chú thích đầu file `tach-nen-anh.py`.
