-- =====================================================================================================
-- TechGear – Bộ sản phẩm mẫu bổ sung: 24 sản phẩm chính hãng (Anker, Soundcore, Logitech), ảnh nền trắng.
-- Cách nạp: xem data/README.md. Ảnh nằm ở data/anh-san-pham/, phải chép vào source/backend/uploads/san-pham/.
-- Chạy lại nhiều lần được: sản phẩm nào đã có slug (chưa xóa mềm) thì bỏ qua, không tạo trùng.
-- Yêu cầu: CSDL đã có lược đồ Flyway V1–V8 (chạy backend ít nhất một lần) – MySQL 8.4.
-- =====================================================================================================
SET NAMES utf8mb4;
START TRANSACTION;

-- Danh mục và thương hiệu mới (chỉ thêm khi chưa có)
INSERT INTO danh_muc (danh_muc_cha_id, ten, slug, mo_ta, thu_tu)
SELECT cha.id, 'Sạc không dây', 'sac-khong-day', 'Đế sạc, giá đỡ sạc không dây Qi2 / MagSafe cho điện thoại, tai nghe, đồng hồ.', 4
FROM danh_muc cha
WHERE cha.slug = 'sac-cap' AND cha.deleted_at IS NULL
  AND NOT EXISTS (SELECT 1 FROM danh_muc d WHERE d.slug = 'sac-khong-day' AND d.deleted_at IS NULL);

INSERT INTO thuong_hieu (ten, slug, mo_ta)
SELECT 'Soundcore', 'soundcore', 'Thương hiệu âm thanh của Anker: tai nghe chống ồn, loa Bluetooth di động.'
WHERE NOT EXISTS (SELECT 1 FROM thuong_hieu t WHERE t.slug = 'soundcore' AND t.deleted_at IS NULL);

-- ---------------------------------------------------------------------------------------------------
-- Sản phẩm
-- ---------------------------------------------------------------------------------------------------
DROP TEMPORARY TABLE IF EXISTS tmp_sp, tmp_ts, tmp_tc, tmp_bt, tmp_anh, sp_moi;
CREATE TEMPORARY TABLE tmp_sp (
    slug       VARCHAR(255) PRIMARY KEY,
    dm         VARCHAR(120),
    th         VARCHAR(120),
    ten        VARCHAR(255),
    mo_ta_ngan VARCHAR(500),
    mo_ta      TEXT,
    bh         INT,
    noi_bat    BOOLEAN,
    luot_xem   INT
) DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

INSERT INTO tmp_sp VALUES
-- ===== ANKER – CỦ SẠC =====
('cu-sac-anker-prime-100w-3-cong-gan', 'cu-sac', 'anker',
 'Củ sạc nhanh Anker Prime 100W GaN 3 cổng (2 USB-C + 1 USB-A) – A2688',
 'Củ sạc GaN 100W nhỏ gọn chỉ 170 g, 2 cổng USB-C và 1 cổng USB-A, sạc cùng lúc laptop, máy tính bảng và điện thoại; mỗi cổng USB-C cho tối đa 100W, bảo vệ nhiệt ActiveShield 2.0.',
 '<p><strong>Anker Prime Charger 100W (A2688)</strong> là củ sạc 3 cổng dùng công nghệ bán dẫn GaN (Gallium Nitride), gom việc của nhiều cục sạc rời vào một thiết bị chỉ nặng khoảng 170 g. Một mình nó đủ sạc nhanh MacBook Air/Pro 14 inch, laptop Windows USB-C, iPad và điện thoại cùng lúc – rất hợp để mang đi làm, đi học hoặc công tác.</p>
<h3>Công suất 100W, chia thông minh cho 3 thiết bị</h3>
<ul>
<li><strong>USB-C1 / USB-C2:</strong> mỗi cổng tối đa 100W (20V⎓5A), đủ sạc đầy tốc độ cho laptop hỗ trợ USB Power Delivery.</li>
<li><strong>USB-A:</strong> tối đa 22,5W cho điện thoại, tai nghe, đồng hồ hoặc phụ kiện đời cũ.</li>
<li>Dùng 1 hoặc 2 cổng: tổng 100W; dùng cả 3 cổng: tổng 89W – củ sạc tự phân bổ công suất theo nhu cầu từng thiết bị.</li>
</ul>
<h3>Nhỏ gọn nhờ GaN</h3>
<p>Kích thước chỉ 43,5 × 29 × 67,8 mm, nhỏ hơn đáng kể so với sạc laptop truyền thống cùng công suất. Chân cắm phù hợp ổ điện dân dụng, điện áp vào 100–240V nên dùng được ở nhiều quốc gia khi đi du lịch.</p>
<h3>An toàn với ActiveShield 2.0</h3>
<p>Hệ thống ActiveShield 2.0 liên tục theo dõi nhiệt độ (Anker công bố khoảng 3 triệu lần mỗi ngày) và điều chỉnh công suất để bảo vệ củ sạc lẫn thiết bị đang sạc, hạn chế nóng máy khi sạc lâu.</p>
<h3>Trong hộp</h3>
<ul><li>1 củ sạc Anker Prime 100W</li><li>Sách hướng dẫn, thẻ bảo hành</li></ul>
<p><em>Lưu ý: không kèm cáp. Để đạt 100W cho laptop, dùng cáp USB-C to USB-C hỗ trợ 100W (5A) trở lên.</em></p>',
 18, TRUE, 420),

('cu-sac-anker-prime-160w-3-cong-man-hinh', 'cu-sac', 'anker',
 'Củ sạc Anker Prime 160W GaN 3 cổng USB-C có màn hình thông minh, điều khiển qua app – A2687',
 'Củ sạc 3 cổng USB-C tổng 160W, một cổng lên đến 140W cho MacBook Pro 16 inch; màn hình màu hiển thị công suất từng cổng theo thời gian thực, điều khiển qua ứng dụng Anker bằng Bluetooth.',
 '<p><strong>Anker Prime Charger 160W (A2687)</strong> là củ sạc cao cấp dành cho người dùng nhiều thiết bị mạnh: laptop hiệu năng cao, máy tính bảng và điện thoại flagship. Ba cổng USB-C cùng màn hình màu giúp bạn biết chính xác từng thiết bị đang nhận bao nhiêu watt.</p>
<h3>Công suất lớn trong thân máy nhỏ</h3>
<ul>
<li><strong>Tổng công suất 160W</strong> khi dùng 2 hoặc 3 cổng.</li>
<li><strong>Một cổng tối đa 140W</strong> – sạc nhanh MacBook Pro 16 inch và các laptop USB-C PD 3.1.</li>
<li>Công nghệ GaNPrime 2.0 và PowerIQ 5.0 tự phân bổ công suất tối ưu khi cắm thêm hoặc rút bớt thiết bị.</li>
</ul>
<h3>Màn hình thông minh và ứng dụng Anker</h3>
<p>Màn hình màu trên thân sạc hiển thị công suất từng cổng, nhiệt độ và chế độ sạc. Kết nối Bluetooth với ứng dụng Anker để đặt ưu tiên cổng, bật chế độ sạc dịu nhẹ ban đêm hoặc theo dõi lịch sử sạc. Cảm biến AnkerSense tự tắt màn hình khi không cần thiết.</p>
<h3>An toàn ActiveShield 4.0</h3>
<p>Giám sát nhiệt độ liên tục, tự giảm công suất khi cần để bảo vệ pin thiết bị và kéo dài tuổi thọ củ sạc.</p>
<h3>Thông tin khác</h3>
<ul><li>Kích thước: 65 × 52 × 35 mm, nặng khoảng 220 g.</li><li>Điện áp vào 100–240V, chân cắm gập gọn.</li></ul>
<p><em>Không kèm cáp; dùng cáp USB-C 240W để đạt 140W ở một cổng.</em></p>',
 18, FALSE, 260),

('cu-sac-anker-nano-45w-man-hinh-gap-180', 'cu-sac', 'anker',
 'Củ sạc nhanh Anker Nano 45W USB-C có màn hình, thân xoay gập 180° – A121D',
 'Củ sạc 1 cổng USB-C 45W chỉ 75 g, màn hình hiển thị công suất, thân xoay 180° cắm gọn sát tường; sạc siêu nhanh Samsung Galaxy (PPS 45W), iPhone, iPad và laptop nhỏ.',
 '<p><strong>Anker Nano Charger 45W (A121D)</strong> là củ sạc 1 cổng USB-C nhỏ như hộp diêm nhưng đủ mạnh để sạc siêu nhanh điện thoại flagship và cả laptop mỏng nhẹ. Thiết kế thân xoay gập 180° giúp củ sạc nằm ép sát tường hoặc ổ cắm kéo dài, không chiếm chỗ ổ bên cạnh.</p>
<h3>Sạc nhanh đa chuẩn</h3>
<ul>
<li>Công suất tối đa <strong>45W</strong>; các mức 5V⎓3A, 9V⎓3A, 15V⎓3A, 20V⎓2,25A.</li>
<li>Sạc nhanh iPhone (từ 20W trở lên), iPad Pro/Air, Samsung Galaxy hỗ trợ Super Fast Charging 2.0, MacBook Air ở tốc độ tiêu chuẩn.</li>
</ul>
<h3>Màn hình thông minh</h3>
<p>Màn hình nhỏ trên mặt sạc hiển thị công suất đang cấp và biểu tượng trạng thái, giúp bạn biết thiết bị có đang sạc nhanh hay không. Chế độ TÜV Care Mode giảm công suất khi pin gần đầy để bảo vệ tuổi thọ pin.</p>
<h3>Nhỏ, nhẹ, an toàn</h3>
<ul>
<li>Kích thước 34 × 35,5 × 40 mm, nặng khoảng 75 g.</li>
<li>ActiveShield 5.0 theo dõi nhiệt độ liên tục, tránh quá nhiệt.</li>
<li>Điện áp vào 100–240V, dùng được khi đi nước ngoài.</li>
</ul>
<p><em>Không kèm cáp sạc.</em></p>',
 18, FALSE, 180),

-- ===== ANKER – SẠC KHÔNG DÂY =====
('de-sac-khong-day-anker-prime-3-in-1-maggo-aircool', 'sac-khong-day', 'anker',
 'Đế sạc không dây Anker Prime 3 trong 1 MagGo Qi2.2 25W có quạt tản nhiệt AirCool – A25X7',
 'Đế sạc 3 trong 1 cho iPhone (25W Qi2.2), Apple Watch (sạc nhanh) và AirPods; làm mát chủ động TEC AirCool giữ máy mát khi sạc, kèm củ sạc 65W; giá đỡ nghiêng 80° tiện xem màn hình.',
 '<p><strong>Anker Prime Wireless Charging Station 3-in-1 (A25X7)</strong> gom việc sạc điện thoại, đồng hồ và tai nghe vào một trạm sạc gọn gàng trên bàn làm việc hoặc tủ đầu giường. Điểm khác biệt lớn nhất là hệ thống làm mát chủ động AirCool giúp sạc nhanh không dây ổn định mà không làm nóng máy.</p>
<h3>Sạc nhanh không dây Qi2.2 25W</h3>
<ul>
<li><strong>Điện thoại:</strong> tối đa 25W với thiết bị Qi2.2 (iPhone 16 trở lên); 15W với iPhone 15 và đời trước.</li>
<li><strong>Apple Watch:</strong> 5W, hỗ trợ sạc nhanh.</li>
<li><strong>Tai nghe (AirPods, earbuds sạc không dây):</strong> 5W.</li>
<li>Tổng công suất tối đa 35W.</li>
</ul>
<h3>Làm mát chủ động TEC AirCool</h3>
<p>Module làm mát nhiệt điện (TEC) kết hợp quạt nhỏ hút nhiệt khỏi mặt lưng điện thoại, giữ tốc độ sạc cao lâu hơn và bảo vệ pin khỏi nhiệt độ cao – điều mà đế sạc không dây thông thường khó làm được.</p>
<h3>Tiện dụng mỗi ngày</h3>
<ul>
<li>Giá đỡ nam châm nghiêng 80°, dùng điện thoại ở chế độ StandBy để xem giờ, thông báo, gọi video khi đang sạc.</li>
<li>Kết nối NFC với ứng dụng Anker để xem trạng thái sạc.</li>
<li>An toàn ActiveShield 5.0.</li>
<li>Kích thước 169 × 125 × 138 mm, nặng khoảng 620 g, đế chắc chắn không trượt.</li>
</ul>
<h3>Trong hộp</h3>
<ul><li>Đế sạc 3 trong 1</li><li>Củ sạc USB-C 65W</li><li>Cáp USB-C to USB-C</li></ul>',
 18, FALSE, 150),

-- ===== ANKER – SẠC DỰ PHÒNG =====
('sac-du-phong-anker-maggo-10000mah-slim-qi2', 'sac-du-phong', 'anker',
 'Sạc dự phòng không dây Anker MagGo 10.000mAh Slim Qi2 15W hít nam châm cho iPhone – A1664',
 'Pin sạc dự phòng 10.000mAh mỏng 14,7 mm, hít nam châm vào mặt lưng iPhone, sạc không dây chuẩn Qi2 15W; cổng USB-C sạc nhanh có dây, có thể vừa sạc pin vừa sạc điện thoại.',
 '<p><strong>Anker MagGo Power Bank 10K Slim (A1664)</strong> là viên pin hít nam châm dành cho iPhone 12 trở lên và các điện thoại hỗ trợ Qi2/MagSafe. Chỉ cần áp vào mặt lưng là sạc, không cần mang theo dây – vẫn cầm máy chơi game, chụp ảnh, gọi điện bình thường.</p>
<h3>Sạc không dây chuẩn Qi2 15W</h3>
<p>Đạt chứng nhận Qi2, cho tốc độ sạc không dây 15W với iPhone – nhanh gấp đôi các pin MagSafe 7,5W đời cũ. Lực hít nam châm mạnh, căn đúng cuộn sạc nên ít hao năng lượng và ít nóng máy hơn.</p>
<h3>Dung lượng 10.000mAh, mỏng chỉ 14,7 mm</h3>
<ul>
<li>Đủ sạc thêm khoảng 1,5–2 lần cho một chiếc iPhone đời mới.</li>
<li>Kích thước 104 × 70,6 × 14,7 mm, nặng khoảng 216 g – bỏ túi quần, túi áo khoác dễ dàng.</li>
</ul>
<h3>Cổng USB-C hai chiều</h3>
<ul>
<li>Sạc có dây cho điện thoại, tai nghe, đồng hồ với công suất lên đến 30W.</li>
<li>Nạp lại pin qua USB-C tối đa 30W (5V⎓3A / 9V⎓3A / 15V⎓2A).</li>
<li>Hỗ trợ sạc xuyên: cắm pin vào ổ điện, pin vừa nạp vừa sạc điện thoại.</li>
</ul>
<h3>An toàn</h3>
<p>Hệ thống ActiveShield giám sát nhiệt độ liên tục; đèn LED báo dung lượng còn lại.</p>
<p><em>Trong hộp: pin sạc dự phòng, cáp USB-C to USB-C, hướng dẫn sử dụng.</em></p>',
 18, TRUE, 380),

('sac-du-phong-anker-nano-5000mah-maggo-slim', 'sac-du-phong', 'anker',
 'Sạc dự phòng siêu mỏng Anker Nano 5.000mAh MagGo Qi2 15W dày 8,6 mm – A1665',
 'Viên pin hít nam châm siêu mỏng 8,6 mm, chỉ 122 g, sạc không dây Qi2 15W cho iPhone; cổng USB-C hai chiều 20W; nhỏ gọn như một chiếc thẻ ví dày, gắn lên lưng máy gần như không cảm thấy.',
 '<p><strong>Anker Nano Power Bank 5K MagGo Slim (A1665)</strong> dành cho người cần thêm chút pin cuối ngày mà không muốn mang khối pin to nặng. Với độ dày chỉ <strong>8,6 mm</strong> và trọng lượng khoảng <strong>122 g</strong>, viên pin gắn lên lưng iPhone gần như hòa làm một với máy.</p>
<h3>Sạc không dây Qi2 15W</h3>
<p>Chuẩn Qi2 cho tốc độ 15W với iPhone hỗ trợ, nam châm căn chỉnh chính xác cuộn sạc. Hỗ trợ các mức 5W / 7,5W / 15W tùy thiết bị.</p>
<h3>Dung lượng 5.000mAh</h3>
<ul>
<li>Bổ sung khoảng 50–70% pin cho iPhone đời mới – đủ cho buổi tối đi chơi, chuyến bay ngắn.</li>
<li>Kích thước 102 × 70,6 × 8,6 mm.</li>
</ul>
<h3>Cổng USB-C hai chiều 20W</h3>
<p>Nạp lại pin nhanh qua USB-C (5V⎓3A / 9V⎓2,22A) hoặc dùng cổng này để sạc có dây cho tai nghe, đồng hồ thông minh.</p>
<h3>Nhiều màu sắc</h3>
<p>Có các màu Đen, Trắng Aurora, Xanh Teal Oasis, Nâu cát, Xanh Glacier, Cam (tùy lô hàng).</p>
<p><em>Trong hộp: pin sạc dự phòng, cáp USB-C, hướng dẫn sử dụng.</em></p>',
 18, FALSE, 210),

('sac-du-phong-anker-prime-26250mah-300w', 'sac-du-phong', 'anker',
 'Sạc dự phòng Anker Prime 26.250mAh 300W 3 cổng có màn hình, sạc 2 laptop cùng lúc – A110A',
 'Pin dự phòng dung lượng 26.250mAh (99,75 Wh, mang lên máy bay được), tổng công suất 300W, mỗi cổng USB-C tối đa 140W; nạp lại siêu nhanh 250W khi dùng 2 cổng; màn hình thông minh và điều khiển qua app.',
 '<p><strong>Anker Prime Power Bank 26K 300W (A110A)</strong> là "trạm năng lượng bỏ balo" dành cho dân văn phòng di động, nhiếp ảnh gia, game thủ dùng laptop. Công suất tổng 300W đủ sạc hai laptop mạnh cùng lúc mà vẫn còn dư cho điện thoại.</p>
<h3>300W cho mọi thiết bị</h3>
<ul>
<li><strong>2 cổng USB-C:</strong> mỗi cổng tối đa 140W (USB PD 3.1, 5–28V⎓5A) – sạc nhanh MacBook Pro 16 inch.</li>
<li><strong>1 cổng USB-A:</strong> tối đa 22,5W.</li>
<li>Tổng công suất đầu ra tối đa 300W.</li>
</ul>
<h3>Nạp lại cực nhanh</h3>
<p>Mỗi cổng USB-C nhận tối đa 140W; khi nạp đồng thời bằng 2 cổng, tốc độ nạp lại lên đến 250W – từ cạn đến đầy chỉ trong khoảng thời gian một bữa trưa. Có thể mua kèm đế sạc để đặt lên là nạp.</p>
<h3>Mang lên máy bay</h3>
<p>Dung lượng 26.250mAh tương đương <strong>99,75 Wh</strong>, dưới ngưỡng 100 Wh mà hầu hết hãng hàng không cho phép mang theo hành lý xách tay.</p>
<h3>Màn hình và ứng dụng</h3>
<p>Màn hình màu hiển thị dung lượng còn lại, công suất vào/ra từng cổng và thời gian sạc ước tính. Ứng dụng Anker cho phép xem chi tiết và tùy chỉnh chế độ sạc.</p>
<h3>Thông số khác</h3>
<ul><li>Kích thước 159,9 × 38 × 62,7 mm, nặng khoảng 600 g.</li><li>Bảo vệ ActiveShield 4.0.</li></ul>',
 18, FALSE, 240),

-- ===== ANKER – CÁP =====
('cap-usb-c-anker-prime-240w-ben-soi-tai-che', 'cap-sac', 'anker',
 'Cáp sạc Anker Prime USB-C to USB-C 240W bện sợi tái chế, bền 300.000 lần gập – A88E2',
 'Cáp USB-C hai đầu hỗ trợ sạc tới 240W (USB PD 3.1) cho laptop gaming, MacBook Pro, máy tính bảng; vỏ bện từ sợi tái chế 100%, chịu 300.000+ lần gập; đạt chứng nhận USB-IF.',
 '<p><strong>Anker Prime USB-C to USB-C Cable 240W (A88E2)</strong> là sợi cáp "dùng một lần cho mọi thiết bị": từ điện thoại, tai nghe đến laptop gaming công suất lớn, chỉ cần một cáp duy nhất.</p>
<h3>Sạc tới 240W</h3>
<p>Hỗ trợ chuẩn USB Power Delivery 3.1 EPR với công suất tối đa <strong>240W</strong> (48V⎓5A), thừa sức cho MacBook Pro 16 inch (140W) và các laptop gaming sạc qua USB-C. Đạt chứng nhận <strong>USB-IF</strong>, đảm bảo tương thích và an toàn.</p>
<h3>Bền bỉ vượt trội</h3>
<ul>
<li>Vỏ bện từ <strong>100% sợi tái chế</strong>, mềm, không rối, chống mài mòn.</li>
<li>Thử nghiệm chịu hơn <strong>300.000 lần gập</strong>.</li>
<li>Hoạt động trong dải nhiệt từ -40°C đến 80°C.</li>
</ul>
<h3>Truyền dữ liệu</h3>
<p>Tốc độ USB 2.0 (480 Mbps) – đủ đồng bộ ảnh, tài liệu. Cáp không hỗ trợ xuất hình ảnh.</p>
<h3>Phiên bản</h3>
<p>Có 2 chiều dài: 0,9 m (3 ft) gọn cho balo và 1,8 m (6 ft) thoải mái khi ổ cắm ở xa.</p>',
 18, FALSE, 170),

('cap-usb-c-anker-nylon-100w-3m', 'cap-sac', 'anker',
 'Cáp sạc nhanh Anker USB-C to USB-C 100W dài 3 m bọc dù nylon, chip E-Marker – A8758',
 'Cáp USB-C dài 3 m, sạc nhanh 100W có chip E-Marker ở hai đầu, vỏ bọc nylon bện chịu 12.000 lần gập; lý tưởng khi ổ điện ở xa giường, sofa hoặc bàn làm việc.',
 '<p><strong>Anker New Nylon USB-C to USB-C 100W 3 m (A8758)</strong> giải quyết vấn đề quen thuộc: ổ điện quá xa nơi bạn ngồi. Chiều dài 3 m cho phép vừa sạc vừa dùng điện thoại, máy tính bảng thoải mái trên giường hay sofa.</p>
<h3>Sạc nhanh 100W</h3>
<ul>
<li>Hỗ trợ USB Power Delivery tối đa <strong>100W</strong> (20V⎓5A).</li>
<li>Chip <strong>E-Marker</strong> ở mỗi đầu giúp nhận diện cáp và cấp dòng 5A an toàn cho laptop.</li>
<li>Tương thích MacBook, iPad, iPhone 15 trở lên, Samsung Galaxy, Nintendo Switch, laptop USB-C.</li>
</ul>
<h3>Bền chắc</h3>
<ul>
<li>Vỏ bọc dù nylon bện dày, chống xoắn rối và mài mòn.</li>
<li>Thử nghiệm chịu 12.000 lần gập.</li>
<li>Nặng khoảng 104 g.</li>
</ul>
<h3>Lưu ý</h3>
<p>Truyền dữ liệu chuẩn USB 2.0 (480 Mbps), không hỗ trợ xuất hình ảnh ra màn hình.</p>',
 18, FALSE, 95),

-- ===== SOUNDCORE – TAI NGHE =====
('tai-nghe-soundcore-liberty-4-nc', 'tai-nghe', 'soundcore',
 'Tai nghe không dây chống ồn Soundcore Liberty 4 NC – ANC 2.0 thích ứng 98,5%, LDAC Hi-Res, pin 50 giờ',
 'Tai nghe true wireless chống ồn chủ động thích ứng ANC 2.0 giảm tới 98,5% tiếng ồn, driver 11 mm, hỗ trợ LDAC Hi-Res Wireless, 6 micro đàm thoại, Bluetooth 5.3 đa điểm, chống nước IPX4, tổng pin 50 giờ.',
 '<p><strong>Soundcore Liberty 4 NC (A3947)</strong> mang khả năng chống ồn ngang tầm tai nghe cao cấp đến mức giá dễ tiếp cận. Phù hợp cho người đi xe buýt, tàu điện, làm việc ở quán cà phê hay văn phòng mở.</p>
<h3>Chống ồn thích ứng ANC 2.0</h3>
<p>Hệ thống micro liên tục đo tiếng ồn môi trường và hình dạng ống tai của bạn, tự điều chỉnh mức chống ồn theo thời gian thực – giảm tới <strong>98,5%</strong> tiếng ồn. Chế độ xuyên âm (Transparency) giúp nghe rõ thông báo, tiếng người nói khi cần.</p>
<h3>Âm thanh Hi-Res</h3>
<ul>
<li>Driver lớn <strong>11 mm</strong> cho âm trầm sâu, giọng hát rõ.</li>
<li>Hỗ trợ codec <strong>LDAC</strong>, đạt chứng nhận <strong>Hi-Res Audio Wireless</strong> khi dùng với điện thoại Android hỗ trợ.</li>
<li><strong>HearID 2.0</strong> kiểm tra thính lực và tạo EQ cá nhân hóa trong ứng dụng Soundcore.</li>
</ul>
<h3>Pin bền cả tuần</h3>
<p>Mỗi lần sạc nghe đến <strong>10 giờ</strong>, tổng cộng <strong>50 giờ</strong> với hộp sạc (khi tắt chống ồn). Sạc nhanh qua USB-C.</p>
<h3>Đàm thoại và kết nối</h3>
<ul>
<li>6 micro kết hợp thuật toán AI lọc gió và tạp âm, giọng nói rõ ràng khi gọi.</li>
<li>Bluetooth 5.3, kết nối đa điểm 2 thiết bị cùng lúc (điện thoại + laptop), Google Fast Pair.</li>
<li>Chống nước IPX4 – yên tâm khi tập thể dục, đi mưa nhẹ.</li>
</ul>',
 18, TRUE, 470),

('tai-nghe-chup-tai-soundcore-space-q45', 'tai-nghe', 'soundcore',
 'Tai nghe chụp tai chống ồn Soundcore Space Q45 – ANC thích ứng 98%, LDAC Hi-Res, pin 65 giờ',
 'Tai nghe over-ear chống ồn thích ứng 3 cấp giảm tới 98% tiếng ồn, 5 mức xuyên âm, hỗ trợ LDAC Hi-Res, pin đến 50 giờ khi bật ANC và 65 giờ khi tắt, Bluetooth 5.3 kết nối đồng thời 2 thiết bị.',
 '<p><strong>Soundcore Space Q45 (A3040)</strong> là tai nghe chụp tai dành cho người cần sự yên tĩnh tuyệt đối: chuyến bay dài, giờ học tập trung hay làm việc tại không gian ồn ào.</p>
<h3>Chống ồn thích ứng hàng đầu phân khúc</h3>
<ul>
<li>Chống ồn chủ động thích ứng giảm tới <strong>98%</strong> tiếng ồn, tự điều chỉnh theo môi trường (3 cấp độ).</li>
<li><strong>5 mức xuyên âm</strong> để nghe tiếng xung quanh khi cần mà không phải tháo tai nghe.</li>
</ul>
<h3>Âm thanh chi tiết</h3>
<p>Màng loa hai lớp cho dải trầm chắc, dải cao trong trẻo. Hỗ trợ codec <strong>LDAC</strong>, đạt chứng nhận Hi-Res Audio và Hi-Res Audio Wireless. Ứng dụng Soundcore cho phép chỉnh EQ theo sở thích.</p>
<h3>Thời lượng pin khủng</h3>
<p>Nghe đến <strong>50 giờ</strong> khi bật chống ồn và <strong>65 giờ</strong> khi tắt – dùng cả tuần mới phải sạc. Sạc nhanh qua USB-C.</p>
<h3>Thoải mái đeo lâu</h3>
<ul>
<li>Đệm tai mềm ôm trọn tai, băng đầu nhẹ, phân bổ lực đều.</li>
<li>Kích thước khoảng 161 × 190 × 88 mm, gập gọn cất vào túi đựng.</li>
<li>Bluetooth 5.3, kết nối đa điểm 2 thiết bị cùng lúc.</li>
<li>Đạt chứng nhận bền vững TCO Certified.</li>
</ul>',
 18, FALSE, 300),

('tai-nghe-soundcore-space-a40', 'tai-nghe', 'soundcore',
 'Tai nghe không dây chống ồn Soundcore Space A40 – ANC thích ứng 98%, LDAC, sạc không dây, pin 50 giờ',
 'Tai nghe true wireless nhỏ gọn, chống ồn thích ứng giảm tới 98% tiếng ồn, hỗ trợ LDAC Hi-Res, tổng pin 50 giờ, hộp sạc hỗ trợ sạc không dây, Bluetooth 5.2 kết nối đa điểm.',
 '<p><strong>Soundcore Space A40 (A3936)</strong> gói gọn khả năng chống ồn mạnh mẽ trong thiết kế earbud nhỏ, nhẹ, đeo vừa tai cả người có ống tai nhỏ.</p>
<h3>Chống ồn thích ứng 98%</h3>
<p>Công nghệ chống ồn thích ứng tự đo mức ồn xung quanh và điều chỉnh liên tục, giảm tới <strong>98%</strong> tiếng ồn – từ tiếng động cơ máy bay đến tiếng trò chuyện trong văn phòng. Chế độ xuyên âm giúp nghe môi trường khi băng qua đường.</p>
<h3>Âm thanh Hi-Res</h3>
<p>Hỗ trợ codec <strong>LDAC</strong> và chứng nhận Hi-Res Audio Wireless, truyền lượng dữ liệu gấp khoảng 3 lần SBC cho chi tiết âm thanh rõ hơn. Tùy chỉnh EQ và HearID trong ứng dụng Soundcore.</p>
<h3>Pin dài, sạc linh hoạt</h3>
<ul>
<li>Tổng thời gian nghe đến <strong>50 giờ</strong> cùng hộp sạc (khoảng 10 giờ mỗi lần sạc tai nghe khi tắt ANC).</li>
<li>Sạc nhanh qua USB-C hoặc đặt lên đế <strong>sạc không dây</strong> Qi.</li>
</ul>
<h3>Thoải mái và tiện dụng</h3>
<ul>
<li>Kèm 4 cỡ nút tai để vừa khít, tăng hiệu quả chống ồn.</li>
<li>Bluetooth 5.2, kết nối đa điểm 2 thiết bị.</li>
<li>Màu sắc: Đen, Trắng, Xanh navy.</li>
</ul>',
 18, FALSE, 260),

-- ===== SOUNDCORE – LOA =====
('loa-bluetooth-soundcore-motion-300', 'loa', 'soundcore',
 'Loa Bluetooth di động Soundcore Motion 300 30W stereo – LDAC Hi-Res, SmartTune, chống nước IPX7',
 'Loa di động stereo 30W đạt giải Red Dot 2024, hỗ trợ LDAC Hi-Res Wireless, SmartTune tự cân chỉnh âm theo tư thế đặt loa, BassUp tăng trầm, chống nước IPX7, pin 13 giờ, ghép đôi 2 loa thành stereo.',
 '<p><strong>Soundcore Motion 300 (A3135)</strong> là chiếc loa nhỏ gọn hiếm hoi trong tầm giá hỗ trợ âm thanh Hi-Res không dây, phù hợp nghe nhạc trong phòng, đi picnic hay mang theo khi du lịch. Thiết kế đạt giải <strong>Red Dot Design Award 2024</strong>.</p>
<h3>Âm thanh stereo 30W chuẩn Hi-Res</h3>
<ul>
<li>Công suất <strong>30W stereo</strong> với driver toàn dải và tweeter riêng, tách kênh trái/phải rõ ràng.</li>
<li>Hỗ trợ codec <strong>LDAC</strong>, đạt chứng nhận Hi-Res Audio Wireless.</li>
<li><strong>BassUp</strong> tăng cường âm trầm theo thời gian thực mà không méo tiếng.</li>
</ul>
<h3>SmartTune thông minh</h3>
<p>Loa tự nhận biết đang được đặt đứng, nằm hay treo bằng dây đeo và tự cân chỉnh EQ phù hợp, giúp âm thanh luôn cân bằng. Tùy chỉnh EQ chi tiết trong ứng dụng Soundcore.</p>
<h3>Bền bỉ ngoài trời</h3>
<ul>
<li>Chống nước <strong>IPX7</strong> – yên tâm bên hồ bơi, bãi biển.</li>
<li>Vỏ silicone mềm, lưới kim loại 3D chống va đập, dây đeo tháo rời.</li>
<li>Pin đến <strong>13 giờ</strong> liên tục.</li>
</ul>
<h3>Mở rộng âm thanh</h3>
<p>Ghép đôi 2 loa Motion 300 để tạo hệ thống stereo thực thụ (TWS).</p>',
 18, FALSE, 220),

('loa-bluetooth-soundcore-boom-2', 'loa', 'soundcore',
 'Loa Bluetooth Soundcore Boom 2 80W BassUp 2.0 – chống nước IPX7, nổi trên nước, đèn RGB, PartyCast 2.0',
 'Loa dã ngoại công suất tối đa 80W với BassUp 2.0, hệ thống 2.1 kênh (woofer 50W + 2 tweeter 15W), chống nước IPX7 và nổi trên mặt nước, đèn LED RGB theo nhạc, kết nối PartyCast 2.0 hơn 100 loa, kiêm sạc dự phòng.',
 '<p><strong>Soundcore Boom 2</strong> là chiếc loa dành cho những buổi tiệc ngoài trời, cắm trại, đi biển: âm trầm mạnh mẽ, chịu nước, có đèn và đủ pin cho cả ngày vui.</p>
<h3>Âm thanh 80W, trầm uy lực</h3>
<ul>
<li>Hệ thống <strong>2.1 kênh</strong>: woofer 50W cùng 2 tweeter 15W.</li>
<li>Bật <strong>BassUp 2.0</strong> để đẩy công suất lên tối đa <strong>80W</strong>, tiếng bass sâu và chắc kể cả ở không gian mở.</li>
<li>Tùy chỉnh EQ trong ứng dụng Soundcore.</li>
</ul>
<h3>Không ngại nước</h3>
<p>Chuẩn chống nước <strong>IPX7</strong> và thiết kế <strong>nổi được trên mặt nước</strong> – lỡ rơi xuống hồ bơi vẫn vớt lên nghe tiếp.</p>
<h3>Đèn LED và tiệc tùng</h3>
<ul>
<li>Đèn LED RGB nhấp nháy theo nhịp nhạc, nhiều hiệu ứng tùy chỉnh.</li>
<li><strong>PartyCast 2.0</strong> kết nối hơn 100 loa tương thích để phủ âm thanh toàn bữa tiệc.</li>
</ul>
<h3>Pin lâu, kiêm sạc dự phòng</h3>
<p>Thời lượng phát nhạc lên đến 24 giờ (âm lượng vừa, tắt đèn). Cổng USB cho phép dùng loa sạc ngược cho điện thoại khi cần. Quai xách chắc chắn, lưới kim loại 3D bảo vệ loa.</p>',
 18, TRUE, 350),

-- ===== LOGITECH – CHUỘT =====
('chuot-logitech-mx-anywhere-3s', 'chuot', 'logitech',
 'Chuột không dây Logitech MX Anywhere 3S – cảm biến 8K DPI dùng được trên kính, click yên tĩnh, kết nối 3 thiết bị',
 'Chuột di động nhỏ gọn cao cấp: cảm biến 8.000 DPI rê được cả trên mặt kính, cuộn MagSpeed siêu nhanh 1.000 dòng/giây, click yên tĩnh, Bluetooth 3 thiết bị, sạc USB-C dùng 70 ngày, sạc 1 phút dùng 3 giờ.',
 '<p><strong>Logitech MX Anywhere 3S</strong> là phiên bản chuột di động của dòng MX cao cấp, đủ nhỏ để bỏ túi laptop nhưng vẫn có đầy đủ tính năng của chuột văn phòng hàng đầu.</p>
<h3>Rê chuột trên mọi bề mặt</h3>
<p>Cảm biến quang học <strong>8.000 DPI</strong> hoạt động trên hầu hết bề mặt – kể cả <strong>mặt kính</strong>, bàn đá bóng hay đùi khi ngồi sofa. DPI cao giúp di chuyển nhanh trên màn hình độ phân giải cao, 4K hoặc nhiều màn hình.</p>
<h3>Cuộn MagSpeed</h3>
<p>Con lăn điện từ MagSpeed chuyển giữa chế độ cuộn từng nấc chính xác và chế độ cuộn siêu tốc tới <strong>1.000 dòng mỗi giây</strong> – lướt qua bảng tính hàng nghìn dòng hay tài liệu dài chỉ trong tích tắc.</p>
<h3>Click yên tĩnh</h3>
<p>Nút bấm Quiet Click giảm đáng kể tiếng ồn nhưng vẫn giữ cảm giác bấm rõ ràng – lý tưởng ở thư viện, văn phòng mở.</p>
<h3>Đa thiết bị, đa hệ điều hành</h3>
<ul>
<li>Kết nối Bluetooth, ghép đôi và chuyển nhanh giữa <strong>3 thiết bị</strong> bằng nút Easy-Switch.</li>
<li>Tương thích đầu thu Logi Bolt (bán riêng).</li>
<li>Hỗ trợ Windows, macOS, ChromeOS, Linux, iPadOS. Tùy chỉnh nút qua Logi Options+.</li>
</ul>
<h3>Pin sạc USB-C</h3>
<p>Sạc đầy dùng đến <strong>70 ngày</strong>; sạc nhanh 1 phút đủ dùng 3 giờ. Vỏ chuột sử dụng nhựa tái chế.</p>',
 24, FALSE, 290),

('chuot-gaming-logitech-g-pro-x-superlight-2', 'chuot', 'logitech',
 'Chuột gaming không dây Logitech G PRO X SUPERLIGHT 2 – siêu nhẹ 60 g, HERO 2 44K DPI, LIGHTSPEED 8 kHz',
 'Chuột esports siêu nhẹ chỉ 60 g, cảm biến HERO 2 lên đến 44.000 DPI, kết nối LIGHTSPEED tần số phản hồi tới 8 kHz, switch quang-cơ LIGHTFORCE bền 70 triệu lần nhấn, feet PTFE nguyên chất, pin 95 giờ.',
 '<p><strong>Logitech G PRO X SUPERLIGHT 2</strong> được phát triển cùng các tuyển thủ esports chuyên nghiệp, là lựa chọn hàng đầu cho game FPS như Valorant, CS2, Apex Legends.</p>
<h3>Siêu nhẹ 60 g</h3>
<p>Trọng lượng chỉ khoảng <strong>60 g</strong> nhưng vẫn cứng cáp, không đục lỗ. Chuột nhẹ giúp vẩy tâm nhanh, ít mỏi tay trong những trận đấu dài.</p>
<h3>Cảm biến HERO 2</h3>
<ul>
<li>Độ phân giải lên đến <strong>44.000 DPI</strong>, tốc độ theo dõi trên <strong>888 IPS</strong>.</li>
<li>Hiệu chỉnh cảm biến theo từng trục trong phần mềm G HUB.</li>
</ul>
<h3>LIGHTSPEED 8 kHz</h3>
<p>Kết nối không dây LIGHTSPEED cho độ trễ thấp ngang chuột có dây, hỗ trợ tần số phản hồi (polling rate) tới <strong>8.000 Hz</strong> – con trỏ mượt mà trên màn hình tần số quét cao.</p>
<h3>Switch LIGHTFORCE</h3>
<p>Switch lai quang học – cơ học kết hợp tốc độ của quang học và cảm giác bấm giòn của cơ học, độ bền <strong>70 triệu lần nhấn</strong>.</p>
<h3>Hoàn thiện cho thi đấu</h3>
<ul>
<li>Feet PTFE nguyên chất không phụ gia, lướt êm trên mọi loại bàn di.</li>
<li>Pin đến 95 giờ chơi liên tục, sạc qua USB-C.</li>
<li>5 nút lập trình được.</li>
</ul>',
 24, TRUE, 520),

('chuot-cong-thai-hoc-logitech-lift-vertical', 'chuot', 'logitech',
 'Chuột công thái học dạng đứng Logitech Lift Vertical – góc nghiêng 57°, click yên tĩnh, Bluetooth và Logi Bolt',
 'Chuột đứng công thái học góc 57° giữ cổ tay ở tư thế bắt tay tự nhiên, giảm mỏi khi làm việc lâu; dành cho bàn tay nhỏ đến vừa; click và con lăn yên tĩnh; kết nối Bluetooth hoặc Logi Bolt, 3 thiết bị; pin AA dùng đến 24 tháng.',
 '<p><strong>Logitech Lift Vertical Ergonomic Mouse</strong> được thiết kế cho người ngồi máy tính nhiều giờ mỗi ngày và bắt đầu cảm thấy mỏi, đau cổ tay hoặc cẳng tay khi dùng chuột thông thường.</p>
<h3>Góc nghiêng 57° khoa học</h3>
<p>Thân chuột đứng nghiêng <strong>57°</strong> giúp bàn tay ở tư thế "bắt tay" tự nhiên, giảm xoắn cẳng tay và áp lực lên cổ tay. Thiết kế được kiểm chứng bởi phòng thí nghiệm công thái học của Logitech.</p>
<h3>Vừa vặn bàn tay nhỏ và vừa</h3>
<ul>
<li>Kích thước tối ưu cho bàn tay nhỏ đến trung bình (có phiên bản Lift Left cho người thuận tay trái).</li>
<li>Đệm cao su mềm và chỗ tựa ngón cái thoải mái.</li>
</ul>
<h3>Yên tĩnh và chính xác</h3>
<p>Nút bấm và con lăn SmartWheel yên tĩnh, cuộn chính xác từng dòng hoặc tự chuyển sang cuộn nhanh khi vuốt mạnh. 4 nút tùy chỉnh qua Logi Options+.</p>
<h3>Kết nối linh hoạt</h3>
<ul>
<li>Bluetooth Low Energy hoặc đầu thu <strong>Logi Bolt</strong> bảo mật (kèm theo).</li>
<li>Easy-Switch chuyển nhanh giữa 3 thiết bị.</li>
<li>Hỗ trợ Windows, macOS, iPadOS, ChromeOS, Linux.</li>
</ul>
<h3>Pin lâu</h3>
<p>Dùng 1 pin AA, thời lượng lên đến 24 tháng. Nặng khoảng 125 g (gồm pin). Vỏ dùng nhựa tái chế.</p>',
 24, FALSE, 230),

('chuot-khong-day-logitech-signature-m650', 'chuot', 'logitech',
 'Chuột không dây Logitech Signature M650 – click yên tĩnh, cuộn SmartWheel, Bluetooth và Logi Bolt, pin 24 tháng',
 'Chuột văn phòng êm ái với click giảm 90% tiếng ồn, con lăn SmartWheel cuộn chính xác hoặc siêu nhanh, kết nối Bluetooth hoặc Logi Bolt, có 2 cỡ M cho tay vừa và L cho tay lớn, pin AA dùng đến 24 tháng.',
 '<p><strong>Logitech Signature M650</strong> là mẫu chuột không dây "quốc dân" cho văn phòng và học tập: êm, thoải mái, kết nối dễ, pin dùng gần như quên luôn chuyện thay.</p>
<h3>Click yên tĩnh SilentTouch</h3>
<p>Giảm khoảng <strong>90%</strong> tiếng click so với chuột thông thường mà vẫn giữ cảm giác bấm rõ ràng – không làm phiền người ngồi cạnh trong thư viện, văn phòng hay khi làm việc đêm.</p>
<h3>Con lăn SmartWheel</h3>
<p>Cuộn từng nấc chính xác khi đọc tài liệu, và tự chuyển sang cuộn tự do siêu nhanh chỉ với một cú vuốt mạnh khi cần lướt trang web dài.</p>
<h3>Hai kích cỡ</h3>
<ul>
<li><strong>M650 (cỡ M):</strong> cho bàn tay nhỏ đến vừa, nặng khoảng 101 g.</li>
<li><strong>M650 L (cỡ L):</strong> cho bàn tay lớn, đệm cao su bên hông ôm tay hơn.</li>
</ul>
<h3>Kết nối và tương thích</h3>
<ul>
<li>Bluetooth Low Energy hoặc đầu thu USB <strong>Logi Bolt</strong> bảo mật, phạm vi tới 10 m.</li>
<li>Tương thích Windows, macOS, Linux, ChromeOS, iPadOS, Android.</li>
<li>Hai nút bên hông tùy chỉnh qua Logi Options+.</li>
</ul>
<h3>Pin 24 tháng</h3>
<p>Dùng 1 pin AA, thời lượng lên đến 24 tháng. Vỏ sử dụng nhựa tái chế.</p>',
 24, FALSE, 310),

('chuot-logitech-pebble-mouse-2-m350s', 'chuot', 'logitech',
 'Chuột Bluetooth mỏng nhẹ Logitech Pebble Mouse 2 M350s – click yên tĩnh, kết nối 3 thiết bị, pin 24 tháng',
 'Chuột Bluetooth dáng viên sỏi mỏng nhẹ, bỏ túi dễ dàng; click giảm 90% tiếng ồn; Easy-Switch 3 thiết bị; nút giữa tùy chỉnh; pin AAA dùng đến 24 tháng; trên 50% nhựa tái chế; có phiên bản giới hạn Study Buddy.',
 '<p><strong>Logitech Pebble Mouse 2 M350s</strong> lấy cảm hứng từ viên sỏi: phẳng, tròn, nhẹ – dễ dàng bỏ vào túi laptop, hộp bút hay túi áo khoác.</p>
<h3>Mỏng nhẹ, thời trang</h3>
<ul>
<li>Thiết kế tối giản, thân mỏng, nặng chỉ khoảng 76 g (gồm pin).</li>
<li>Dùng thoải mái cho cả tay trái và tay phải.</li>
<li>Có màu Trắng Tonal White và phiên bản giới hạn <strong>Study Buddy</strong> họa tiết vui nhộn.</li>
</ul>
<h3>Yên tĩnh tuyệt đối</h3>
<p>Công nghệ Silent Touch giảm khoảng <strong>90%</strong> tiếng click – thoải mái dùng ở thư viện, lớp học hay quán cà phê.</p>
<h3>Một chuột, ba thiết bị</h3>
<p>Kết nối <strong>Bluetooth</strong>, ghép đôi tối đa 3 thiết bị và chuyển đổi bằng một nút Easy-Switch. Tương thích Windows, macOS, iPadOS, ChromeOS, Android. Nút giữa có thể tùy chỉnh chức năng qua ứng dụng Logi Options+.</p>
<h3>Pin dùng lâu, thân thiện môi trường</h3>
<ul>
<li>Dùng 1 pin AAA, thời lượng lên đến 24 tháng.</li>
<li>Vỏ chứa trên <strong>50% nhựa tái chế</strong>.</li>
</ul>',
 24, FALSE, 260),

('chuot-gaming-logitech-g502-x-plus', 'chuot', 'logitech',
 'Chuột gaming không dây Logitech G502 X PLUS – LIGHTFORCE, LIGHTSPEED, LED RGB LIGHTSYNC, 13 nút lập trình',
 'Phiên bản không dây cao cấp nhất của dòng G502 huyền thoại: cảm biến HERO 25K, switch quang-cơ LIGHTFORCE, kết nối LIGHTSPEED, dải 8 LED RGB LIGHTSYNC, 13 nút điều khiển lập trình được, con lăn cuộn nhanh.',
 '<p><strong>Logitech G502 X PLUS</strong> kế thừa thiết kế G502 – một trong những mẫu chuột gaming bán chạy nhất mọi thời đại – và nâng cấp toàn diện với kết nối không dây, switch mới và đèn RGB.</p>
<h3>Cảm biến HERO 25K</h3>
<p>Cảm biến HERO độ chính xác dưới micromet, độ phân giải lên đến 25.600 DPI, không làm mượt hay tăng tốc nhân tạo – từng chuyển động tay được tái hiện chính xác.</p>
<h3>Switch LIGHTFORCE</h3>
<p>Switch lai quang học – cơ học cho tốc độ phản hồi cực nhanh và cảm giác bấm giòn, rõ ràng ở hai nút chính.</p>
<h3>LIGHTSPEED không dây</h3>
<p>Kết nối không dây chuẩn thi đấu LIGHTSPEED với độ trễ thấp, ổn định. Pin lên đến khoảng 130 giờ khi tắt đèn, sạc qua USB-C hoặc đế sạc không dây POWERPLAY (bán riêng).</p>
<h3>13 nút điều khiển</h3>
<ul>
<li>13 nút lập trình được qua G HUB, gán macro, phím tắt cho từng game.</li>
<li>Nút DPI-Shift (sniper) có thể tháo đổi vị trí.</li>
<li>Con lăn kim loại chuyển đổi cuộn từng nấc / cuộn tự do, nghiêng trái phải.</li>
</ul>
<h3>LED RGB LIGHTSYNC</h3>
<p>Dải 8 LED RGB tùy chỉnh và đồng bộ hiệu ứng với bàn phím, tai nghe Logitech G khác. Trọng lượng khoảng 106 g, khung xương nhẹ hơn G502 đời cũ.</p>',
 24, FALSE, 340),

-- ===== LOGITECH – BÀN PHÍM =====
('ban-phim-khong-day-logitech-mx-keys-s', 'ban-phim', 'logitech',
 'Bàn phím không dây Logitech MX Keys S – phím lõm cầu, đèn nền thông minh, Smart Actions, kết nối 3 thiết bị',
 'Bàn phím văn phòng cao cấp full-size: phím lõm hình cầu gõ êm chính xác, đèn nền tự bật khi tay đến gần, Smart Actions tự động hóa thao tác lặp lại, chuyển 3 thiết bị, sạc USB-C, dùng đến 10 ngày khi bật đèn hoặc 5 tháng khi tắt.',
 '<p><strong>Logitech MX Keys S</strong> là bàn phím dành cho người viết, lập trình viên, nhân viên văn phòng – những ai gõ phím nhiều giờ mỗi ngày và cần sự thoải mái, chính xác.</p>
<h3>Gõ phím êm và chính xác</h3>
<p>Mặt phím <strong>lõm hình cầu</strong> ôm theo đầu ngón tay, giúp gõ nhanh, ít gõ nhầm. Hành trình phím ngắn, phản hồi rõ ràng, tiếng gõ nhỏ. Thiết kế thấp (low-profile) giảm mỏi cổ tay.</p>
<h3>Đèn nền thông minh</h3>
<p>Cảm biến tiệm cận tự bật đèn khi tay bạn đến gần bàn phím, cảm biến ánh sáng tự điều chỉnh độ sáng theo môi trường. Tùy chỉnh độ sáng và thời gian tắt trong Logi Options+.</p>
<h3>Smart Actions</h3>
<p>Tạo chuỗi thao tác tự động chỉ bằng một phím: mở bộ ứng dụng làm việc, bật chế độ không làm phiền, tắt micro khi họp... Hàng phím chức năng có thể lập trình lại.</p>
<h3>Đa thiết bị</h3>
<ul>
<li>Chuyển đổi giữa <strong>3 thiết bị</strong> bằng phím Easy-Switch.</li>
<li>Kết nối Bluetooth Low Energy hoặc đầu thu Logi Bolt.</li>
<li>Tương thích Windows, macOS, ChromeOS, Linux, iPadOS – bố cục phím hỗ trợ cả Windows và Mac.</li>
</ul>
<h3>Pin sạc USB-C</h3>
<p>Dùng đến 10 ngày khi bật đèn nền, đến 5 tháng khi tắt đèn. Khung kim loại chắc chắn, vỏ dùng nhựa tái chế.</p>',
 24, TRUE, 410),

('ban-phim-co-khong-day-logitech-pop-keys', 'ban-phim', 'logitech',
 'Bàn phím cơ không dây Logitech POP Keys – phím tròn kiểu máy đánh chữ, phím emoji, màu Heartbreaker',
 'Bàn phím cơ không dây phong cách retro với keycap tròn kiểu máy đánh chữ, switch cơ học bền 50 triệu lần nhấn, phím emoji tùy chỉnh, kết nối 3 thiết bị qua Bluetooth hoặc Logi Bolt, pin AAA dùng đến 3 năm.',
 '<p><strong>Logitech POP Keys</strong> dành cho những ai muốn góc làm việc thật cá tính: màu sắc nổi bật, phím tròn retro và cảm giác gõ cơ học "lách cách" vui tai.</p>
<h3>Thiết kế máy đánh chữ</h3>
<ul>
<li>Keycap tròn kiểu máy đánh chữ cổ điển, phối màu <strong>Heartbreaker</strong> hồng đỏ trẻ trung.</li>
<li>Khung nhỏ gọn, tiết kiệm diện tích bàn.</li>
</ul>
<h3>Cảm giác gõ cơ học</h3>
<p>Switch cơ học có khấc (tactile) cho phản hồi rõ ràng từng lần nhấn, độ bền <strong>50 triệu lần nhấn</strong> mỗi phím.</p>
<h3>Phím emoji và phím tắt</h3>
<p>Hàng phím emoji riêng giúp chèn biểu tượng cảm xúc tức thì khi nhắn tin, có thể đổi sang emoji yêu thích hoặc gán chức năng khác qua Logi Options+. 12 phím tắt FN cho thao tác nhanh (tắt tiếng, chụp màn hình...).</p>
<h3>Kết nối đa thiết bị</h3>
<ul>
<li>Kết nối Bluetooth hoặc đầu thu Logi Bolt.</li>
<li>Chuyển nhanh giữa 3 thiết bị: máy tính, máy tính bảng, điện thoại.</li>
<li>Tương thích Windows, macOS, iPadOS, iOS, ChromeOS, Android.</li>
</ul>
<h3>Pin đến 3 năm</h3>
<p>Dùng 2 pin AAA, thời lượng lên đến 3 năm. Vỏ dùng nhựa tái chế.</p>',
 24, FALSE, 280),

('ban-phim-gaming-logitech-g515-lightspeed-tkl', 'ban-phim', 'logitech',
 'Bàn phím cơ gaming Logitech G515 LIGHTSPEED TKL siêu mỏng – switch GL, keycap PBT, 3 chế độ kết nối, RGB',
 'Bàn phím cơ gaming TKL không phím số, cao chỉ 22 mm; switch cơ low-profile GL điểm nhận 1,3 mm (Tactile hoặc Linear); keycap PBT double-shot; kết nối LIGHTSPEED, Bluetooth hoặc có dây; LED RGB LIGHTSYNC từng phím.',
 '<p><strong>Logitech G515 LIGHTSPEED TKL</strong> kết hợp tốc độ của bàn phím cơ gaming với thiết kế siêu mỏng thanh lịch, phù hợp cả chơi game lẫn làm việc.</p>
<h3>Siêu mỏng 22 mm</h3>
<p>Chiều cao chỉ <strong>22 mm</strong>, bố cục tenkeyless (TKL) bỏ cụm phím số, chừa nhiều chỗ để vẩy chuột và giữ cổ tay ở tư thế thoải mái.</p>
<h3>Switch GL low-profile</h3>
<ul>
<li>Điểm nhận phím <strong>1,3 mm</strong> – phản hồi cực nhanh.</li>
<li>Hai lựa chọn: <strong>Tactile</strong> (có khấc, rõ cảm giác) hoặc <strong>Linear</strong> (trơn mượt, êm).</li>
<li>Cấu trúc tiêu âm giảm tiếng vang, tiếng gõ đầm và gọn.</li>
</ul>
<h3>Keycap PBT double-shot</h3>
<p>Keycap nhựa PBT đúc hai lớp, ký tự không mờ theo thời gian, bề mặt nhám chống bóng dầu.</p>
<h3>3 chế độ kết nối</h3>
<ul>
<li><strong>LIGHTSPEED</strong> 2.4 GHz độ trễ thấp cho chơi game; dùng chung một đầu thu với chuột Logitech G tương thích.</li>
<li><strong>Bluetooth</strong> cho làm việc, máy tính bảng.</li>
<li><strong>Có dây USB-C</strong>.</li>
</ul>
<h3>LED RGB LIGHTSYNC</h3>
<p>Đèn RGB từng phím tùy chỉnh qua G HUB, gán đến 15 chức năng mỗi phím. Pin dùng đến khoảng 36 giờ khi bật đèn.</p>',
 24, FALSE, 300),

-- ===== LOGITECH – TAI NGHE =====
('tai-nghe-logitech-zone-vibe-100', 'tai-nghe', 'logitech',
 'Tai nghe chụp tai không dây Logitech Zone Vibe 100 – micro gập tắt tiếng, Bluetooth đa điểm, pin 20 giờ',
 'Tai nghe chụp tai siêu nhẹ cho làm việc và giải trí: driver 40 mm, micro cần gập để tắt tiếng, Bluetooth đa điểm kết nối máy tính và điện thoại cùng lúc, nghe nhạc 20 giờ, đàm thoại 18 giờ, sạc 5 phút dùng 1 giờ.',
 '<p><strong>Logitech Zone Vibe 100</strong> là tai nghe "hai trong một": đủ chuyên nghiệp cho các cuộc họp trực tuyến, đủ hay để nghe nhạc cả ngày. Nhẹ, êm, thiết kế vải dệt hiện đại.</p>
<h3>Thoải mái suốt ngày dài</h3>
<ul>
<li>Trọng lượng nhẹ (khoảng 185 g), đệm tai mút hoạt tính bọc vải dệt thoáng khí.</li>
<li>Băng đầu bọc vải mềm, điều chỉnh độ dài dễ dàng.</li>
</ul>
<h3>Âm thanh và micro</h3>
<ul>
<li>Driver <strong>40 mm</strong> cho âm thanh cân bằng, rõ ràng khi nghe nhạc, xem phim.</li>
<li>Micro cần có thể <strong>gập lên để tắt tiếng</strong> – thao tác tự nhiên, biết ngay mình có đang tắt micro hay không.</li>
<li>Nút điều khiển ở cả hai bên tai: âm lượng, phát/dừng, nhận cuộc gọi.</li>
</ul>
<h3>Kết nối đa điểm</h3>
<p>Bluetooth đa điểm kết nối đồng thời máy tính và điện thoại – đang nghe nhạc trên laptop vẫn nhận được cuộc gọi điện thoại. Tương thích các nền tảng họp trực tuyến phổ biến như Google Meet, Zoom, Microsoft Teams.</p>
<h3>Pin dùng cả tuần làm việc</h3>
<ul>
<li>Nghe nhạc đến <strong>20 giờ</strong>, đàm thoại đến <strong>18 giờ</strong>.</li>
<li>Sạc nhanh 5 phút dùng được 1 giờ, sạc qua USB-C.</li>
</ul>
<p>Vỏ chứa khoảng 25% nhựa tái chế sau tiêu dùng (không tính phụ kiện và bao bì).</p>',
 24, FALSE, 190);

-- Thông số kỹ thuật (sp, tên, giá trị, thứ tự)
CREATE TEMPORARY TABLE tmp_ts (sp VARCHAR(255), ten VARCHAR(100), gia_tri VARCHAR(255), thu_tu INT)
    DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
INSERT INTO tmp_ts VALUES
('cu-sac-anker-prime-100w-3-cong-gan', 'Mã sản phẩm', 'A2688', 1),
('cu-sac-anker-prime-100w-3-cong-gan', 'Tổng công suất', '100W (3 cổng cùng lúc: 89W)', 2),
('cu-sac-anker-prime-100w-3-cong-gan', 'Cổng sạc', '2 x USB-C, 1 x USB-A', 3),
('cu-sac-anker-prime-100w-3-cong-gan', 'USB-C1 / USB-C2', 'Tối đa 100W (20V⎓5A)', 4),
('cu-sac-anker-prime-100w-3-cong-gan', 'USB-A', 'Tối đa 22,5W', 5),
('cu-sac-anker-prime-100w-3-cong-gan', 'Đầu vào', '100–240V~ 2,1A 50/60Hz', 6),
('cu-sac-anker-prime-100w-3-cong-gan', 'Công nghệ', 'GaN, ActiveShield 2.0', 7),
('cu-sac-anker-prime-100w-3-cong-gan', 'Kích thước', '43,5 x 29 x 67,8 mm', 8),
('cu-sac-anker-prime-100w-3-cong-gan', 'Trọng lượng', '170 g', 9),

('cu-sac-anker-prime-160w-3-cong-man-hinh', 'Mã sản phẩm', 'A2687', 1),
('cu-sac-anker-prime-160w-3-cong-man-hinh', 'Tổng công suất', '160W', 2),
('cu-sac-anker-prime-160w-3-cong-man-hinh', 'Cổng sạc', '3 x USB-C', 3),
('cu-sac-anker-prime-160w-3-cong-man-hinh', 'Công suất 1 cổng', 'Tối đa 140W', 4),
('cu-sac-anker-prime-160w-3-cong-man-hinh', 'Màn hình', 'Màn hình màu hiển thị công suất từng cổng', 5),
('cu-sac-anker-prime-160w-3-cong-man-hinh', 'Kết nối', 'Bluetooth – ứng dụng Anker', 6),
('cu-sac-anker-prime-160w-3-cong-man-hinh', 'Công nghệ', 'GaNPrime 2.0, PowerIQ 5.0, ActiveShield 4.0', 7),
('cu-sac-anker-prime-160w-3-cong-man-hinh', 'Đầu vào', '100–240V~ 2,0A', 8),
('cu-sac-anker-prime-160w-3-cong-man-hinh', 'Kích thước', '65 x 52 x 35 mm', 9),
('cu-sac-anker-prime-160w-3-cong-man-hinh', 'Trọng lượng', '220 g', 10),

('cu-sac-anker-nano-45w-man-hinh-gap-180', 'Mã sản phẩm', 'A121D', 1),
('cu-sac-anker-nano-45w-man-hinh-gap-180', 'Công suất', '45W', 2),
('cu-sac-anker-nano-45w-man-hinh-gap-180', 'Cổng sạc', '1 x USB-C', 3),
('cu-sac-anker-nano-45w-man-hinh-gap-180', 'Đầu ra', '5V⎓3A / 9V⎓3A / 15V⎓3A / 20V⎓2,25A', 4),
('cu-sac-anker-nano-45w-man-hinh-gap-180', 'Thiết kế', 'Thân xoay gập 180°, màn hình thông minh', 5),
('cu-sac-anker-nano-45w-man-hinh-gap-180', 'An toàn', 'ActiveShield 5.0, TÜV Care Mode', 6),
('cu-sac-anker-nano-45w-man-hinh-gap-180', 'Đầu vào', '100–240V~ 1,5A', 7),
('cu-sac-anker-nano-45w-man-hinh-gap-180', 'Kích thước', '34 x 35,5 x 40 mm', 8),
('cu-sac-anker-nano-45w-man-hinh-gap-180', 'Trọng lượng', '75 g', 9),

('de-sac-khong-day-anker-prime-3-in-1-maggo-aircool', 'Mã sản phẩm', 'A25X7', 1),
('de-sac-khong-day-anker-prime-3-in-1-maggo-aircool', 'Chuẩn sạc', 'Qi2.2 (MagGo)', 2),
('de-sac-khong-day-anker-prime-3-in-1-maggo-aircool', 'Điện thoại', 'Tối đa 25W (iPhone 15 trở về trước: 15W)', 3),
('de-sac-khong-day-anker-prime-3-in-1-maggo-aircool', 'Apple Watch', '5W, hỗ trợ sạc nhanh', 4),
('de-sac-khong-day-anker-prime-3-in-1-maggo-aircool', 'Tai nghe', '5W', 5),
('de-sac-khong-day-anker-prime-3-in-1-maggo-aircool', 'Tổng công suất', '35W', 6),
('de-sac-khong-day-anker-prime-3-in-1-maggo-aircool', 'Làm mát', 'TEC AirCool (quạt + tấm làm mát nhiệt điện)', 7),
('de-sac-khong-day-anker-prime-3-in-1-maggo-aircool', 'Phụ kiện kèm', 'Củ sạc 65W, cáp USB-C', 8),
('de-sac-khong-day-anker-prime-3-in-1-maggo-aircool', 'Kích thước', '169 x 125 x 138 mm', 9),
('de-sac-khong-day-anker-prime-3-in-1-maggo-aircool', 'Trọng lượng', '620 g', 10),

('sac-du-phong-anker-maggo-10000mah-slim-qi2', 'Mã sản phẩm', 'A1664', 1),
('sac-du-phong-anker-maggo-10000mah-slim-qi2', 'Dung lượng', '10.000 mAh', 2),
('sac-du-phong-anker-maggo-10000mah-slim-qi2', 'Sạc không dây', 'Qi2 15W (5W / 7,5W / 15W)', 3),
('sac-du-phong-anker-maggo-10000mah-slim-qi2', 'Cổng USB-C', 'Vào/ra, tối đa 30W', 4),
('sac-du-phong-anker-maggo-10000mah-slim-qi2', 'Đầu vào', '5V⎓3A / 9V⎓3A / 15V⎓2A', 5),
('sac-du-phong-anker-maggo-10000mah-slim-qi2', 'Độ dày', '14,7 mm', 6),
('sac-du-phong-anker-maggo-10000mah-slim-qi2', 'Kích thước', '104 x 70,6 x 14,7 mm', 7),
('sac-du-phong-anker-maggo-10000mah-slim-qi2', 'Trọng lượng', '216 g', 8),
('sac-du-phong-anker-maggo-10000mah-slim-qi2', 'Tương thích', 'iPhone 12 trở lên, thiết bị Qi2/MagSafe', 9),

('sac-du-phong-anker-nano-5000mah-maggo-slim', 'Mã sản phẩm', 'A1665', 1),
('sac-du-phong-anker-nano-5000mah-maggo-slim', 'Dung lượng', '5.000 mAh', 2),
('sac-du-phong-anker-nano-5000mah-maggo-slim', 'Sạc không dây', 'Qi2 15W', 3),
('sac-du-phong-anker-nano-5000mah-maggo-slim', 'Cổng USB-C', 'Vào/ra 20W (5V⎓3A / 9V⎓2,22A)', 4),
('sac-du-phong-anker-nano-5000mah-maggo-slim', 'Độ dày', '8,6 mm', 5),
('sac-du-phong-anker-nano-5000mah-maggo-slim', 'Kích thước', '102 x 70,6 x 8,6 mm', 6),
('sac-du-phong-anker-nano-5000mah-maggo-slim', 'Trọng lượng', '122 g', 7),

('sac-du-phong-anker-prime-26250mah-300w', 'Mã sản phẩm', 'A110A', 1),
('sac-du-phong-anker-prime-26250mah-300w', 'Dung lượng', '26.250 mAh (99,75 Wh)', 2),
('sac-du-phong-anker-prime-26250mah-300w', 'Tổng công suất ra', '300W', 3),
('sac-du-phong-anker-prime-26250mah-300w', 'Cổng sạc', '2 x USB-C, 1 x USB-A', 4),
('sac-du-phong-anker-prime-26250mah-300w', 'USB-C', 'Mỗi cổng tối đa 140W', 5),
('sac-du-phong-anker-prime-26250mah-300w', 'USB-A', 'Tối đa 22,5W', 6),
('sac-du-phong-anker-prime-26250mah-300w', 'Nạp lại', 'Tối đa 250W khi dùng 2 cổng USB-C', 7),
('sac-du-phong-anker-prime-26250mah-300w', 'Màn hình', 'Màn hình màu, ứng dụng Anker', 8),
('sac-du-phong-anker-prime-26250mah-300w', 'Kích thước', '159,9 x 38 x 62,7 mm', 9),
('sac-du-phong-anker-prime-26250mah-300w', 'Trọng lượng', '600 g', 10),

('cap-usb-c-anker-prime-240w-ben-soi-tai-che', 'Mã sản phẩm', 'A88E2', 1),
('cap-usb-c-anker-prime-240w-ben-soi-tai-che', 'Đầu nối', 'USB-C to USB-C', 2),
('cap-usb-c-anker-prime-240w-ben-soi-tai-che', 'Công suất', 'Tối đa 240W (USB PD 3.1)', 3),
('cap-usb-c-anker-prime-240w-ben-soi-tai-che', 'Truyền dữ liệu', 'USB 2.0 – 480 Mbps', 4),
('cap-usb-c-anker-prime-240w-ben-soi-tai-che', 'Chất liệu', 'Bện sợi tái chế 100%', 5),
('cap-usb-c-anker-prime-240w-ben-soi-tai-che', 'Độ bền', '300.000+ lần gập', 6),
('cap-usb-c-anker-prime-240w-ben-soi-tai-che', 'Chứng nhận', 'USB-IF', 7),

('cap-usb-c-anker-nylon-100w-3m', 'Mã sản phẩm', 'A8758', 1),
('cap-usb-c-anker-nylon-100w-3m', 'Đầu nối', 'USB-C to USB-C', 2),
('cap-usb-c-anker-nylon-100w-3m', 'Chiều dài', '3 m', 3),
('cap-usb-c-anker-nylon-100w-3m', 'Công suất', 'Tối đa 100W (20V⎓5A)', 4),
('cap-usb-c-anker-nylon-100w-3m', 'Chip', 'E-Marker ở hai đầu', 5),
('cap-usb-c-anker-nylon-100w-3m', 'Truyền dữ liệu', 'USB 2.0 – 480 Mbps', 6),
('cap-usb-c-anker-nylon-100w-3m', 'Độ bền', '12.000 lần gập', 7),
('cap-usb-c-anker-nylon-100w-3m', 'Trọng lượng', '104 g', 8),

('tai-nghe-soundcore-liberty-4-nc', 'Mã sản phẩm', 'A3947', 1),
('tai-nghe-soundcore-liberty-4-nc', 'Kiểu tai nghe', 'True wireless nhét tai', 2),
('tai-nghe-soundcore-liberty-4-nc', 'Driver', '11 mm', 3),
('tai-nghe-soundcore-liberty-4-nc', 'Chống ồn', 'ANC 2.0 thích ứng, tới 98,5%', 4),
('tai-nghe-soundcore-liberty-4-nc', 'Codec', 'LDAC, AAC, SBC – Hi-Res Wireless', 5),
('tai-nghe-soundcore-liberty-4-nc', 'Thời lượng pin', '10 giờ (50 giờ kèm hộp sạc)', 6),
('tai-nghe-soundcore-liberty-4-nc', 'Bluetooth', '5.3, đa điểm, Google Fast Pair', 7),
('tai-nghe-soundcore-liberty-4-nc', 'Micro', '6 micro, lọc ồn AI', 8),
('tai-nghe-soundcore-liberty-4-nc', 'Chống nước', 'IPX4', 9),

('tai-nghe-chup-tai-soundcore-space-q45', 'Mã sản phẩm', 'A3040', 1),
('tai-nghe-chup-tai-soundcore-space-q45', 'Kiểu tai nghe', 'Chụp tai (over-ear)', 2),
('tai-nghe-chup-tai-soundcore-space-q45', 'Chống ồn', 'ANC thích ứng 3 cấp, tới 98%', 3),
('tai-nghe-chup-tai-soundcore-space-q45', 'Xuyên âm', '5 mức', 4),
('tai-nghe-chup-tai-soundcore-space-q45', 'Codec', 'LDAC – Hi-Res Audio', 5),
('tai-nghe-chup-tai-soundcore-space-q45', 'Thời lượng pin', '50 giờ (bật ANC), 65 giờ (tắt ANC)', 6),
('tai-nghe-chup-tai-soundcore-space-q45', 'Bluetooth', '5.3, đa điểm 2 thiết bị', 7),
('tai-nghe-chup-tai-soundcore-space-q45', 'Kích thước', '161 x 190 x 88 mm', 8),

('tai-nghe-soundcore-space-a40', 'Mã sản phẩm', 'A3936', 1),
('tai-nghe-soundcore-space-a40', 'Kiểu tai nghe', 'True wireless nhét tai', 2),
('tai-nghe-soundcore-space-a40', 'Chống ồn', 'ANC thích ứng, tới 98%', 3),
('tai-nghe-soundcore-space-a40', 'Codec', 'LDAC – Hi-Res Wireless', 4),
('tai-nghe-soundcore-space-a40', 'Thời lượng pin', '10 giờ (50 giờ kèm hộp sạc)', 5),
('tai-nghe-soundcore-space-a40', 'Sạc', 'USB-C, sạc không dây Qi', 6),
('tai-nghe-soundcore-space-a40', 'Bluetooth', '5.2, đa điểm', 7),

('loa-bluetooth-soundcore-motion-300', 'Mã sản phẩm', 'A3135', 1),
('loa-bluetooth-soundcore-motion-300', 'Công suất', '30W stereo', 2),
('loa-bluetooth-soundcore-motion-300', 'Codec', 'LDAC – Hi-Res Wireless', 3),
('loa-bluetooth-soundcore-motion-300', 'Tính năng', 'SmartTune, BassUp, EQ tùy chỉnh', 4),
('loa-bluetooth-soundcore-motion-300', 'Thời lượng pin', '13 giờ', 5),
('loa-bluetooth-soundcore-motion-300', 'Chống nước', 'IPX7', 6),
('loa-bluetooth-soundcore-motion-300', 'Ghép loa', 'TWS stereo 2 loa', 7),
('loa-bluetooth-soundcore-motion-300', 'Giải thưởng', 'Red Dot Design Award 2024', 8),

('loa-bluetooth-soundcore-boom-2', 'Công suất', '80W (BassUp 2.0)', 1),
('loa-bluetooth-soundcore-boom-2', 'Hệ thống loa', '2.1: woofer 50W + 2 tweeter 15W', 2),
('loa-bluetooth-soundcore-boom-2', 'Chống nước', 'IPX7, nổi trên mặt nước', 3),
('loa-bluetooth-soundcore-boom-2', 'Đèn', 'LED RGB theo nhạc', 4),
('loa-bluetooth-soundcore-boom-2', 'Ghép loa', 'PartyCast 2.0 – hơn 100 loa', 5),
('loa-bluetooth-soundcore-boom-2', 'Thời lượng pin', 'Đến 24 giờ', 6),
('loa-bluetooth-soundcore-boom-2', 'Tiện ích', 'Sạc ngược cho điện thoại', 7),

('chuot-logitech-mx-anywhere-3s', 'Mã sản phẩm', '910-006925', 1),
('chuot-logitech-mx-anywhere-3s', 'Cảm biến', 'Darkfield 8.000 DPI, dùng được trên kính', 2),
('chuot-logitech-mx-anywhere-3s', 'Con lăn', 'MagSpeed, tới 1.000 dòng/giây', 3),
('chuot-logitech-mx-anywhere-3s', 'Kết nối', 'Bluetooth; tương thích Logi Bolt', 4),
('chuot-logitech-mx-anywhere-3s', 'Số thiết bị', '3 (Easy-Switch)', 5),
('chuot-logitech-mx-anywhere-3s', 'Pin', 'Sạc USB-C, 70 ngày; sạc 1 phút dùng 3 giờ', 6),
('chuot-logitech-mx-anywhere-3s', 'Trọng lượng', '99 g', 7),
('chuot-logitech-mx-anywhere-3s', 'Hệ điều hành', 'Windows, macOS, ChromeOS, Linux, iPadOS', 8),

('chuot-gaming-logitech-g-pro-x-superlight-2', 'Mã sản phẩm', '910-006636', 1),
('chuot-gaming-logitech-g-pro-x-superlight-2', 'Cảm biến', 'HERO 2, tới 44.000 DPI, 888+ IPS', 2),
('chuot-gaming-logitech-g-pro-x-superlight-2', 'Kết nối', 'LIGHTSPEED không dây, polling tới 8 kHz', 3),
('chuot-gaming-logitech-g-pro-x-superlight-2', 'Switch', 'LIGHTFORCE quang-cơ, 70 triệu lần nhấn', 4),
('chuot-gaming-logitech-g-pro-x-superlight-2', 'Trọng lượng', '60 g', 5),
('chuot-gaming-logitech-g-pro-x-superlight-2', 'Số nút', '5', 6),
('chuot-gaming-logitech-g-pro-x-superlight-2', 'Pin', 'Đến 95 giờ, sạc USB-C', 7),
('chuot-gaming-logitech-g-pro-x-superlight-2', 'Feet', 'PTFE nguyên chất', 8),

('chuot-cong-thai-hoc-logitech-lift-vertical', 'Mã sản phẩm', '910-006472', 1),
('chuot-cong-thai-hoc-logitech-lift-vertical', 'Kiểu dáng', 'Chuột đứng công thái học, góc 57°', 2),
('chuot-cong-thai-hoc-logitech-lift-vertical', 'Cỡ tay', 'Nhỏ đến vừa', 3),
('chuot-cong-thai-hoc-logitech-lift-vertical', 'Kết nối', 'Bluetooth, Logi Bolt (kèm)', 4),
('chuot-cong-thai-hoc-logitech-lift-vertical', 'Số thiết bị', '3 (Easy-Switch)', 5),
('chuot-cong-thai-hoc-logitech-lift-vertical', 'Pin', '1 x AA, đến 24 tháng', 6),
('chuot-cong-thai-hoc-logitech-lift-vertical', 'Trọng lượng', '125 g (gồm pin)', 7),

('chuot-khong-day-logitech-signature-m650', 'Click', 'SilentTouch – giảm 90% tiếng ồn', 1),
('chuot-khong-day-logitech-signature-m650', 'Con lăn', 'SmartWheel', 2),
('chuot-khong-day-logitech-signature-m650', 'Kết nối', 'Bluetooth LE, Logi Bolt (kèm)', 3),
('chuot-khong-day-logitech-signature-m650', 'Phạm vi', '10 m', 4),
('chuot-khong-day-logitech-signature-m650', 'Pin', '1 x AA, đến 24 tháng', 5),
('chuot-khong-day-logitech-signature-m650', 'Trọng lượng', '101 g (cỡ M)', 6),

('chuot-logitech-pebble-mouse-2-m350s', 'Kết nối', 'Bluetooth', 1),
('chuot-logitech-pebble-mouse-2-m350s', 'Số thiết bị', '3 (Easy-Switch)', 2),
('chuot-logitech-pebble-mouse-2-m350s', 'Click', 'Silent Touch – giảm 90% tiếng ồn', 3),
('chuot-logitech-pebble-mouse-2-m350s', 'Pin', '1 x AAA, đến 24 tháng', 4),
('chuot-logitech-pebble-mouse-2-m350s', 'Trọng lượng', '76 g (gồm pin)', 5),
('chuot-logitech-pebble-mouse-2-m350s', 'Chất liệu', 'Trên 50% nhựa tái chế', 6),

('chuot-gaming-logitech-g502-x-plus', 'Mã sản phẩm', '910-006160', 1),
('chuot-gaming-logitech-g502-x-plus', 'Cảm biến', 'HERO 25K, tới 25.600 DPI', 2),
('chuot-gaming-logitech-g502-x-plus', 'Switch', 'LIGHTFORCE quang-cơ', 3),
('chuot-gaming-logitech-g502-x-plus', 'Kết nối', 'LIGHTSPEED không dây', 4),
('chuot-gaming-logitech-g502-x-plus', 'Số nút', '13 nút lập trình được', 5),
('chuot-gaming-logitech-g502-x-plus', 'Đèn', 'LIGHTSYNC RGB 8 LED', 6),
('chuot-gaming-logitech-g502-x-plus', 'Pin', 'Đến ~130 giờ (tắt đèn), sạc USB-C / POWERPLAY', 7),
('chuot-gaming-logitech-g502-x-plus', 'Trọng lượng', '106 g', 8),

('ban-phim-khong-day-logitech-mx-keys-s', 'Mã sản phẩm', '920-011406', 1),
('ban-phim-khong-day-logitech-mx-keys-s', 'Bố cục', 'Full-size, có phím số', 2),
('ban-phim-khong-day-logitech-mx-keys-s', 'Kiểu phím', 'Low-profile, mặt phím lõm cầu', 3),
('ban-phim-khong-day-logitech-mx-keys-s', 'Đèn nền', 'Thông minh – cảm biến tiệm cận và ánh sáng', 4),
('ban-phim-khong-day-logitech-mx-keys-s', 'Kết nối', 'Bluetooth LE, Logi Bolt', 5),
('ban-phim-khong-day-logitech-mx-keys-s', 'Số thiết bị', '3 (Easy-Switch)', 6),
('ban-phim-khong-day-logitech-mx-keys-s', 'Pin', 'Sạc USB-C: 10 ngày (bật đèn), 5 tháng (tắt đèn)', 7),
('ban-phim-khong-day-logitech-mx-keys-s', 'Hệ điều hành', 'Windows, macOS, ChromeOS, Linux, iPadOS', 8),

('ban-phim-co-khong-day-logitech-pop-keys', 'Mã sản phẩm', '920-010709', 1),
('ban-phim-co-khong-day-logitech-pop-keys', 'Switch', 'Cơ học tactile, 50 triệu lần nhấn', 2),
('ban-phim-co-khong-day-logitech-pop-keys', 'Keycap', 'Tròn kiểu máy đánh chữ', 3),
('ban-phim-co-khong-day-logitech-pop-keys', 'Phím đặc biệt', 'Phím emoji tùy chỉnh, 12 phím tắt FN', 4),
('ban-phim-co-khong-day-logitech-pop-keys', 'Kết nối', 'Bluetooth, Logi Bolt', 5),
('ban-phim-co-khong-day-logitech-pop-keys', 'Số thiết bị', '3 (Easy-Switch)', 6),
('ban-phim-co-khong-day-logitech-pop-keys', 'Pin', '2 x AAA, đến 3 năm', 7),
('ban-phim-co-khong-day-logitech-pop-keys', 'Màu sắc', 'Heartbreaker', 8),

('ban-phim-gaming-logitech-g515-lightspeed-tkl', 'Bố cục', 'TKL (không phím số)', 1),
('ban-phim-gaming-logitech-g515-lightspeed-tkl', 'Chiều cao', '22 mm', 2),
('ban-phim-gaming-logitech-g515-lightspeed-tkl', 'Switch', 'GL low-profile, điểm nhận 1,3 mm', 3),
('ban-phim-gaming-logitech-g515-lightspeed-tkl', 'Keycap', 'PBT double-shot', 4),
('ban-phim-gaming-logitech-g515-lightspeed-tkl', 'Kết nối', 'LIGHTSPEED, Bluetooth, USB-C có dây', 5),
('ban-phim-gaming-logitech-g515-lightspeed-tkl', 'Đèn', 'LIGHTSYNC RGB từng phím', 6),
('ban-phim-gaming-logitech-g515-lightspeed-tkl', 'Pin', 'Đến ~36 giờ (bật đèn)', 7),
('ban-phim-gaming-logitech-g515-lightspeed-tkl', 'Màu sắc', 'Trắng', 8),

('tai-nghe-logitech-zone-vibe-100', 'Mã sản phẩm', '981-001256', 1),
('tai-nghe-logitech-zone-vibe-100', 'Kiểu tai nghe', 'Chụp tai không dây, micro cần gập', 2),
('tai-nghe-logitech-zone-vibe-100', 'Driver', '40 mm', 3),
('tai-nghe-logitech-zone-vibe-100', 'Kết nối', 'Bluetooth đa điểm', 4),
('tai-nghe-logitech-zone-vibe-100', 'Thời lượng pin', '20 giờ nghe nhạc, 18 giờ đàm thoại', 5),
('tai-nghe-logitech-zone-vibe-100', 'Sạc nhanh', '5 phút dùng 1 giờ, USB-C', 6),
('tai-nghe-logitech-zone-vibe-100', 'Trọng lượng', '185 g', 7),
('tai-nghe-logitech-zone-vibe-100', 'Màu sắc', 'Graphite', 8);

-- Tùy chọn (mỗi sản phẩm tối đa 1 tùy chọn)
CREATE TEMPORARY TABLE tmp_tc (sp VARCHAR(255), ten VARCHAR(50), loai VARCHAR(20))
    DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
INSERT INTO tmp_tc VALUES
('cap-usb-c-anker-prime-240w-ben-soi-tai-che', 'Chiều dài', 'khac'),
('chuot-khong-day-logitech-signature-m650', 'Kích cỡ', 'phien_ban'),
('chuot-logitech-pebble-mouse-2-m350s', 'Màu sắc', 'mau_sac'),
('ban-phim-gaming-logitech-g515-lightspeed-tkl', 'Loại switch', 'phien_ban');

-- Biến thể: gia_tri NULL = không có tùy chọn; ma_mau chỉ cho tùy chọn màu
CREATE TEMPORARY TABLE tmp_bt (
    sp      VARCHAR(255),
    sku     VARCHAR(100),
    gia_ban BIGINT,
    gia_goc BIGINT,
    ton     INT,
    gia_tri VARCHAR(50),
    ma_mau  CHAR(7),
    thu_tu  INT
) DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
INSERT INTO tmp_bt VALUES
('cu-sac-anker-prime-100w-3-cong-gan', 'ANK-A2688', 1690000, 1990000, 60, NULL, NULL, 1),
('cu-sac-anker-prime-160w-3-cong-man-hinh', 'ANK-A2687', 3490000, 3890000, 25, NULL, NULL, 1),
('cu-sac-anker-nano-45w-man-hinh-gap-180', 'ANK-A121D', 890000, 1090000, 80, NULL, NULL, 1),
('de-sac-khong-day-anker-prime-3-in-1-maggo-aircool', 'ANK-A25X7', 4990000, 5690000, 15, NULL, NULL, 1),
('sac-du-phong-anker-maggo-10000mah-slim-qi2', 'ANK-A1664', 1590000, 1890000, 70, NULL, NULL, 1),
('sac-du-phong-anker-nano-5000mah-maggo-slim', 'ANK-A1665', 1190000, NULL, 50, NULL, NULL, 1),
('sac-du-phong-anker-prime-26250mah-300w', 'ANK-A110A', 4990000, 5490000, 20, NULL, NULL, 1),
('cap-usb-c-anker-prime-240w-ben-soi-tai-che', 'ANK-A88E2-09M', 590000, NULL, 100, '0,9 m', NULL, 1),
('cap-usb-c-anker-prime-240w-ben-soi-tai-che', 'ANK-A88E2-18M', 690000, NULL, 80, '1,8 m', NULL, 2),
('cap-usb-c-anker-nylon-100w-3m', 'ANK-A8758', 390000, 450000, 90, NULL, NULL, 1),
('tai-nghe-soundcore-liberty-4-nc', 'SDC-A3947', 2390000, 2790000, 45, NULL, NULL, 1),
('tai-nghe-chup-tai-soundcore-space-q45', 'SDC-A3040', 2990000, 3490000, 30, NULL, NULL, 1),
('tai-nghe-soundcore-space-a40', 'SDC-A3936', 1790000, 2190000, 40, NULL, NULL, 1),
('loa-bluetooth-soundcore-motion-300', 'SDC-A3135', 2590000, 2990000, 30, NULL, NULL, 1),
('loa-bluetooth-soundcore-boom-2', 'SDC-BOOM2', 3990000, 4490000, 20, NULL, NULL, 1),
('chuot-logitech-mx-anywhere-3s', 'LOG-910-006925', 2190000, 2490000, 55, NULL, NULL, 1),
('chuot-gaming-logitech-g-pro-x-superlight-2', 'LOG-910-006636', 3590000, 3990000, 35, NULL, NULL, 1),
('chuot-cong-thai-hoc-logitech-lift-vertical', 'LOG-910-006472', 1590000, 1890000, 40, NULL, NULL, 1),
('chuot-khong-day-logitech-signature-m650', 'LOG-M650-M', 690000, 850000, 90, 'M (tay nhỏ – vừa)', NULL, 1),
('chuot-khong-day-logitech-signature-m650', 'LOG-M650-L', 750000, 890000, 60, 'L (tay lớn)', NULL, 2),
('chuot-logitech-pebble-mouse-2-m350s', 'LOG-M350S-WHT', 450000, 550000, 100, 'Trắng Tonal White', '#F2F0EB', 1),
('chuot-logitech-pebble-mouse-2-m350s', 'LOG-M350S-STB', 590000, NULL, 30, 'Study Buddy (giới hạn)', '#B9B6F2', 2),
('chuot-gaming-logitech-g502-x-plus', 'LOG-910-006160', 3290000, 3990000, 30, NULL, NULL, 1),
('ban-phim-khong-day-logitech-mx-keys-s', 'LOG-920-011406', 2790000, 3190000, 40, NULL, NULL, 1),
('ban-phim-co-khong-day-logitech-pop-keys', 'LOG-920-010709', 2290000, 2590000, 35, NULL, NULL, 1),
('ban-phim-gaming-logitech-g515-lightspeed-tkl', 'LOG-G515-TAC', 3190000, 3590000, 25, 'Tactile', NULL, 1),
('ban-phim-gaming-logitech-g515-lightspeed-tkl', 'LOG-G515-LIN', 3190000, 3590000, 25, 'Linear', NULL, 2),
('tai-nghe-logitech-zone-vibe-100', 'LOG-981-001256', 2490000, 2790000, 30, NULL, NULL, 1);

-- Ảnh: file data/anh-san-pham/<slug>-<thu_tu>.jpg → /uploads/san-pham/<slug>-<thu_tu>.jpg; ảnh 1 là ảnh chính.
-- gia_tri: gắn ảnh với một giá trị tùy chọn (VD đổi màu thì đổi ảnh), NULL = ảnh chung.
CREATE TEMPORARY TABLE tmp_anh (sp VARCHAR(255), thu_tu INT, gia_tri VARCHAR(50))
    DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
INSERT INTO tmp_anh VALUES
('cu-sac-anker-prime-100w-3-cong-gan', 1, NULL),
('cu-sac-anker-prime-160w-3-cong-man-hinh', 1, NULL),
('cu-sac-anker-nano-45w-man-hinh-gap-180', 1, NULL),
('de-sac-khong-day-anker-prime-3-in-1-maggo-aircool', 1, NULL),
('sac-du-phong-anker-maggo-10000mah-slim-qi2', 1, NULL),
('sac-du-phong-anker-nano-5000mah-maggo-slim', 1, NULL),
('sac-du-phong-anker-prime-26250mah-300w', 1, NULL),
('cap-usb-c-anker-prime-240w-ben-soi-tai-che', 1, NULL),
('cap-usb-c-anker-nylon-100w-3m', 1, NULL),
('tai-nghe-soundcore-liberty-4-nc', 1, NULL),
('tai-nghe-chup-tai-soundcore-space-q45', 1, NULL),
('tai-nghe-soundcore-space-a40', 1, NULL),
('loa-bluetooth-soundcore-motion-300', 1, NULL),
('loa-bluetooth-soundcore-boom-2', 1, NULL),
('chuot-logitech-mx-anywhere-3s', 1, NULL), ('chuot-logitech-mx-anywhere-3s', 2, NULL), ('chuot-logitech-mx-anywhere-3s', 3, NULL),
('chuot-gaming-logitech-g-pro-x-superlight-2', 1, NULL), ('chuot-gaming-logitech-g-pro-x-superlight-2', 2, NULL), ('chuot-gaming-logitech-g-pro-x-superlight-2', 3, NULL),
('chuot-cong-thai-hoc-logitech-lift-vertical', 1, NULL), ('chuot-cong-thai-hoc-logitech-lift-vertical', 2, NULL),
('chuot-khong-day-logitech-signature-m650', 1, NULL), ('chuot-khong-day-logitech-signature-m650', 2, NULL),
('chuot-logitech-pebble-mouse-2-m350s', 1, 'Trắng Tonal White'), ('chuot-logitech-pebble-mouse-2-m350s', 2, 'Study Buddy (giới hạn)'),
('chuot-gaming-logitech-g502-x-plus', 1, NULL), ('chuot-gaming-logitech-g502-x-plus', 2, NULL), ('chuot-gaming-logitech-g502-x-plus', 3, NULL),
('ban-phim-khong-day-logitech-mx-keys-s', 1, NULL), ('ban-phim-khong-day-logitech-mx-keys-s', 2, NULL), ('ban-phim-khong-day-logitech-mx-keys-s', 3, NULL),
('ban-phim-co-khong-day-logitech-pop-keys', 1, NULL), ('ban-phim-co-khong-day-logitech-pop-keys', 2, NULL), ('ban-phim-co-khong-day-logitech-pop-keys', 3, NULL),
('ban-phim-gaming-logitech-g515-lightspeed-tkl', 1, NULL), ('ban-phim-gaming-logitech-g515-lightspeed-tkl', 2, NULL), ('ban-phim-gaming-logitech-g515-lightspeed-tkl', 3, NULL),
('tai-nghe-logitech-zone-vibe-100', 1, NULL), ('tai-nghe-logitech-zone-vibe-100', 2, NULL), ('tai-nghe-logitech-zone-vibe-100', 3, NULL);

-- ---------------------------------------------------------------------------------------------------
-- Ghi vào bảng thật – chỉ những sản phẩm chưa có
-- ---------------------------------------------------------------------------------------------------
CREATE TEMPORARY TABLE sp_moi (slug VARCHAR(255) PRIMARY KEY) DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
INSERT INTO sp_moi
SELECT t.slug FROM tmp_sp t
WHERE NOT EXISTS (SELECT 1 FROM san_pham s WHERE s.slug = t.slug AND s.deleted_at IS NULL);

INSERT INTO san_pham (danh_muc_id, thuong_hieu_id, ten, slug, mo_ta_ngan, mo_ta, bao_hanh_thang, noi_bat, luot_xem)
SELECT dm.id, th.id, t.ten, t.slug, t.mo_ta_ngan, t.mo_ta, t.bh, t.noi_bat, t.luot_xem
FROM tmp_sp t
JOIN sp_moi m ON m.slug = t.slug
JOIN danh_muc dm ON dm.slug = t.dm AND dm.deleted_at IS NULL
LEFT JOIN thuong_hieu th ON th.slug = t.th AND th.deleted_at IS NULL;

INSERT INTO thong_so (san_pham_id, ten, gia_tri, thu_tu)
SELECT sp.id, v.ten, v.gia_tri, v.thu_tu
FROM tmp_ts v
JOIN sp_moi m ON m.slug = v.sp
JOIN san_pham sp ON sp.slug = v.sp AND sp.deleted_at IS NULL;

INSERT INTO tuy_chon (san_pham_id, ten, loai)
SELECT sp.id, v.ten, v.loai
FROM tmp_tc v
JOIN sp_moi m ON m.slug = v.sp
JOIN san_pham sp ON sp.slug = v.sp AND sp.deleted_at IS NULL;

INSERT INTO gia_tri_tuy_chon (tuy_chon_id, gia_tri, ma_mau, thu_tu)
SELECT tc.id, v.gia_tri, v.ma_mau, v.thu_tu
FROM tmp_bt v
JOIN sp_moi m ON m.slug = v.sp
JOIN san_pham sp ON sp.slug = v.sp AND sp.deleted_at IS NULL
JOIN tuy_chon tc ON tc.san_pham_id = sp.id
WHERE v.gia_tri IS NOT NULL;

INSERT INTO bien_the (san_pham_id, sku, gia_ban, gia_goc, so_luong_ton)
SELECT sp.id, v.sku, v.gia_ban, v.gia_goc, v.ton
FROM tmp_bt v
JOIN sp_moi m ON m.slug = v.sp
JOIN san_pham sp ON sp.slug = v.sp AND sp.deleted_at IS NULL;

INSERT INTO bien_the_gia_tri (bien_the_id, gia_tri_tuy_chon_id)
SELECT bt.id, gt.id
FROM tmp_bt v
JOIN sp_moi m ON m.slug = v.sp
JOIN bien_the bt ON bt.sku = v.sku AND bt.deleted_at IS NULL
JOIN tuy_chon tc ON tc.san_pham_id = bt.san_pham_id
JOIN gia_tri_tuy_chon gt ON gt.tuy_chon_id = tc.id AND gt.gia_tri = v.gia_tri
WHERE v.gia_tri IS NOT NULL;

INSERT INTO hinh_anh_san_pham (san_pham_id, gia_tri_tuy_chon_id, duong_dan, mo_ta, thu_tu, la_anh_chinh)
SELECT sp.id, gt.id, CONCAT('/uploads/san-pham/', v.sp, '-', v.thu_tu, '.jpg'), sp.ten, v.thu_tu, v.thu_tu = 1
FROM tmp_anh v
JOIN sp_moi m ON m.slug = v.sp
JOIN san_pham sp ON sp.slug = v.sp AND sp.deleted_at IS NULL
LEFT JOIN tuy_chon tc ON tc.san_pham_id = sp.id
LEFT JOIN gia_tri_tuy_chon gt ON gt.tuy_chon_id = tc.id AND gt.gia_tri = v.gia_tri;

-- Tồn kho ban đầu (lịch sử kho khớp số lượng tồn)
INSERT INTO lich_su_ton_kho (bien_the_id, loai, so_luong_thay_doi, so_luong_sau, ghi_chu, nguoi_thuc_hien_id)
SELECT bt.id, 'khoi_tao', bt.so_luong_ton, bt.so_luong_ton, 'Tồn kho ban đầu (nạp bộ sản phẩm mẫu data/)',
       (SELECT id FROM nguoi_dung WHERE email = 'admin@techgear.vn')
FROM tmp_bt v
JOIN sp_moi m ON m.slug = v.sp
JOIN bien_the bt ON bt.sku = v.sku AND bt.deleted_at IS NULL
WHERE bt.so_luong_ton > 0;

-- Giá hiển thị của sản phẩm = biến thể đang bán rẻ nhất
UPDATE san_pham sp
JOIN sp_moi m ON m.slug = sp.slug
JOIN (SELECT san_pham_id, gia_ban, gia_goc,
             row_number() OVER (PARTITION BY san_pham_id ORDER BY gia_ban, id) AS thu_hang
      FROM bien_the WHERE hien_thi AND deleted_at IS NULL) r ON r.san_pham_id = sp.id AND r.thu_hang = 1
SET sp.gia_ban = r.gia_ban, sp.gia_goc = r.gia_goc
WHERE sp.deleted_at IS NULL;

-- Ảnh ô danh mục ở trang chủ (data/anh-danh-muc): sản phẩm thật trên nền ngà. Chỉ thay ảnh mẫu cũ (Wikimedia) hoặc
-- ô chưa có ảnh – ảnh quản trị viên đã tải lên thì giữ nguyên
UPDATE danh_muc dm
JOIN (VALUES
    ROW('sac-cap', '/uploads/danh-muc/sac-cap.jpg'),
    ROW('am-thanh', '/uploads/danh-muc/am-thanh.jpg'),
    ROW('phu-kien-may-tinh', '/uploads/danh-muc/phu-kien-may-tinh.jpg'),
    ROW('op-lung-bao-ve', '/uploads/danh-muc/op-lung-bao-ve.jpg')
) v(slug, hinh_anh) ON dm.slug = v.slug
SET dm.hinh_anh = v.hinh_anh
WHERE dm.deleted_at IS NULL AND (dm.hinh_anh IS NULL OR dm.hinh_anh LIKE 'https://%wikimedia.org/%');

SELECT COUNT(*) AS so_san_pham_moi_da_nap FROM sp_moi;

DROP TEMPORARY TABLE tmp_sp, tmp_ts, tmp_tc, tmp_bt, tmp_anh, sp_moi;
COMMIT;
