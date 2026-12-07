"""Tạo ảnh ô danh mục trang chủ: ghép ảnh sản phẩm nền trắng lên nền ngà ấm (nhân màu nên nền trắng hòa vào nền)."""
import sys
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw, ImageFilter

ANH = Path(sys.argv[1])        # data/anh-san-pham
RA = Path(sys.argv[2])         # data/anh-danh-muc
RA.mkdir(parents=True, exist_ok=True)


def nen(w, h, mau_trong, mau_ngoai, tam=(0.68, 0.5)):
    """Nền gradient tròn: sáng ở giữa cụm sản phẩm, tối dần ra mép."""
    nho = Image.new('RGB', (w // 8, h // 8))
    px = nho.load()
    cx, cy = tam[0] * nho.width, tam[1] * nho.height
    r = max(nho.width, nho.height) * 0.75
    for y in range(nho.height):
        for x in range(nho.width):
            t = min(1.0, ((x - cx) ** 2 + (y - cy) ** 2) ** 0.5 / r)
            t = t * t * (3 - 2 * t)
            px[x, y] = tuple(round(a + (b - a) * t) for a, b in zip(mau_trong, mau_ngoai))
    return nho.resize((w, h), Image.BICUBIC)


def cat_san_pham(ten):
    im = Image.open(ANH / ten).convert('RGB')
    xam = ImageChops.invert(im.convert('L'))
    bbox = xam.point(lambda v: 255 if v > 10 else 0).getbbox()
    return im.crop(bbox)


def bong(canvas, x, y, w, h, dam=0.22):
    """Bóng mềm hình elip dưới chân sản phẩm."""
    lop = Image.new('L', canvas.size, 0)
    ImageDraw.Draw(lop).ellipse([x, y, x + w, y + h], fill=int(255 * dam))
    lop = lop.filter(ImageFilter.GaussianBlur(h * 0.6))
    toi = Image.new('RGB', canvas.size, (60, 48, 40))
    canvas.paste(toi, (0, 0), lop)


def dan(canvas, ten, cx, day, cao, xoay=0):
    """Dán sản phẩm: tâm ngang cx, đáy tại y=day, cao `cao` px; nhân màu với nền."""
    sp = cat_san_pham(ten)
    if xoay:
        sp = sp.rotate(xoay, resample=Image.BICUBIC, expand=True, fillcolor=(255, 255, 255))
    ti = cao / sp.height
    sp = sp.resize((round(sp.width * ti), cao), Image.LANCZOS)
    x, y = round(cx - sp.width / 2), day - cao
    bong(canvas, x + sp.width * 0.12, day - cao * 0.04, sp.width * 0.76, cao * 0.08)
    vung = canvas.crop((x, y, x + sp.width, y + sp.height))
    nhan = ImageChops.multiply(vung, sp)
    # Mặt nạ: phần khác trắng của sản phẩm (đè lên sản phẩm phía sau nếu chồng nhau)
    mat = ImageChops.invert(sp.convert('L')).point(lambda v: 0 if v < 8 else min(255, (v - 8) * 16))
    mat = mat.filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(1))
    canvas.paste(nhan, (x, y), mat)


def luu(canvas, ten):
    canvas.save(RA / ten, 'JPEG', quality=86, optimize=True, progressive=True)
    print(ten, canvas.size)


# Sạc & cáp – ô lớn (tỉ lệ ~1.45:1)
c = nen(1600, 1100, (247, 242, 235), (226, 216, 204), tam=(0.66, 0.55))
dan(c, 'cap-usb-c-anker-prime-240w-ben-soi-tai-che-1.jpg', 720, 860, 400)
dan(c, 'sac-du-phong-anker-prime-26250mah-300w-1.jpg', 1010, 840, 680, xoay=-8)
dan(c, 'cu-sac-anker-prime-160w-3-cong-man-hinh-1.jpg', 1320, 910, 400)
luu(c, 'sac-cap.jpg')

# Âm thanh – ô ngang (tỉ lệ ~3:1)
c = nen(2100, 700, (246, 241, 236), (222, 214, 206), tam=(0.7, 0.5))
dan(c, 'loa-bluetooth-soundcore-boom-2-1.jpg', 1180, 610, 330)
dan(c, 'tai-nghe-chup-tai-soundcore-space-q45-1.jpg', 1560, 640, 540, xoay=6)
dan(c, 'tai-nghe-soundcore-liberty-4-nc-1.jpg', 1900, 625, 260)
luu(c, 'am-thanh.jpg')

# Phụ kiện máy tính – ô nhỏ (tỉ lệ ~1.6:1)
c = nen(1280, 800, (245, 241, 237), (220, 213, 206), tam=(0.68, 0.55))
dan(c, 'ban-phim-khong-day-logitech-mx-keys-s-1.jpg', 900, 430, 240, xoay=-10)
dan(c, 'chuot-logitech-mx-anywhere-3s-1.jpg', 1150, 600, 190, xoay=14)
luu(c, 'phu-kien-may-tinh.jpg')


# Ốp lưng & bảo vệ – chưa có ảnh sản phẩm thật: vẽ ốp lưng + kính cường lực cùng phong cách
def op_lung(w, h, mau, mau_vien, s=3):
    """Ốp lưng điện thoại nhìn từ sau (vẽ to gấp s lần rồi thu nhỏ để mịn)."""
    W, H = w * s, h * s
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    r = int(W * 0.17)
    d.rounded_rectangle([0, 0, W - 1, H - 1], r, fill=mau_vien)
    k = int(W * 0.035)
    d.rounded_rectangle([k, k, W - 1 - k, H - 1 - k], r - k, fill=mau)
    # Cụm camera
    cm = int(W * 0.46)
    x0 = y0 = int(W * 0.08)
    d.rounded_rectangle([x0, y0, x0 + cm, y0 + cm], int(cm * 0.26), fill=mau_vien)
    o = int(cm * 0.3)
    for (fx, fy) in [(0.3, 0.3), (0.3, 0.72), (0.72, 0.51)]:
        cx, cy = x0 + cm * fx, y0 + cm * fy
        d.ellipse([cx - o / 2 - 6 * s, cy - o / 2 - 6 * s, cx + o / 2 + 6 * s, cy + o / 2 + 6 * s], fill=(28, 24, 25, 255))
        d.ellipse([cx - o / 2, cy - o / 2, cx + o / 2, cy + o / 2], fill=(52, 50, 58, 255))
        d.ellipse([cx - o / 5, cy - o / 5, cx + o / 5, cy + o / 5], fill=(18, 18, 26, 255))
    # Vòng nam châm MagSafe
    rr = W * 0.27
    cx, cy = W / 2, H * 0.55
    d.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=tuple(min(255, v + 18) for v in mau[:3]) + (255,), width=int(3 * s))
    d.line([cx, cy + rr, cx, cy + rr + W * 0.12], fill=tuple(min(255, v + 18) for v in mau[:3]) + (255,), width=int(3 * s))
    return im.resize((w, h), Image.LANCZOS)


def kinh(w, h, s=3):
    """Miếng kính cường lực: tấm trong mờ có vệt sáng."""
    W, H = w * s, h * s
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([0, 0, W - 1, H - 1], int(W * 0.15), fill=(255, 255, 255, 120), outline=(255, 255, 255, 235), width=4 * s)
    d.rounded_rectangle([W * 0.36, H * 0.025, W * 0.64, H * 0.05], 20 * s, fill=(40, 34, 36, 200))
    vet = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(vet).polygon([(W * 0.15, H), (W * 0.55, 0), (W * 0.75, 0), (W * 0.35, H)], fill=(255, 255, 255, 90))
    im = Image.alpha_composite(im, Image.composite(vet, Image.new('RGBA', (W, H)), im.split()[3].point(lambda v: 255 if v else 0)))
    return im.resize((w, h), Image.LANCZOS)


def dat(canvas, lop, cx, day, xoay):
    lop = lop.rotate(xoay, resample=Image.BICUBIC, expand=True)
    x, y = round(cx - lop.width / 2), day - lop.height
    # Bóng đổ theo hình
    b = Image.new('L', canvas.size, 0)
    b.paste(lop.split()[3].point(lambda v: int(v * 0.3)), (x + 18, y + 26))
    b = b.filter(ImageFilter.GaussianBlur(22))
    canvas.paste(Image.new('RGB', canvas.size, (60, 48, 40)), (0, 0), b)
    canvas.paste(lop, (x, y), lop)


c = nen(1280, 800, (246, 241, 235), (221, 212, 202), tam=(0.68, 0.5))
dat(c, kinh(190, 400), 1130, 510, -14)
dat(c, op_lung(190, 400, (196, 176, 156, 255), (176, 156, 136, 255)), 1010, 505, 10)
dat(c, op_lung(190, 400, (34, 30, 31, 255), (20, 17, 18, 255)), 890, 520, -4)
luu(c, 'op-lung-bao-ve.jpg')
