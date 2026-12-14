"""
Tách nền ảnh sản phẩm TechGear thành ảnh WebP trong suốt (chạy trong container Python, không cần cài Python lên máy).

Đầu vào : ds.tsv  – mỗi dòng "id<TAB>slug<TAB>thu_tu<TAB>duong_dan" (xuất từ bảng hinh_anh_san_pham)
          duong_dan là /uploads/... (đọc từ thư mục --uploads) hoặc link http(s) (tải về)
Đầu ra  : <out>/<slug>-<thu_tu>.webp – sản phẩm cắt sát, đặt giữa khung vuông trong suốt (lề 8%), cạnh tối đa 1000px
          <out>/ket-qua.tsv – "id<TAB>duong_dan_moi" cho các ảnh tách được (ảnh lỗi giữ nguyên, ghi ra màn hình)

Chạy (từ thư mục gốc dự án, PowerShell):
  docker run --rm -v "${PWD}/data:/data" -v "${PWD}/source/backend/uploads:/uploads:ro" -v "<thu-muc-lam-viec>:/work" `
    python:3.12-slim sh -c "pip install -q 'rembg[cpu]' && python /data/tach-nen-anh.py /work/ds.tsv /work/out --uploads /uploads"
"""
import argparse
import csv
import io
import os
import sys
import urllib.request

from PIL import Image
from rembg import new_session, remove

UA = {"User-Agent": "TechGearImageTool/1.0 (student project)"}


def doc_anh(duong_dan: str, uploads: str) -> Image.Image:
    if duong_dan.startswith("http"):
        with urllib.request.urlopen(urllib.request.Request(duong_dan, headers=UA), timeout=60) as r:
            du_lieu = r.read()
    else:
        tuong_doi = duong_dan.removeprefix("/uploads/")
        with open(os.path.join(uploads, tuong_doi), "rb") as f:
            du_lieu = f.read()
    return Image.open(io.BytesIO(du_lieu)).convert("RGBA")


def tach_nen(anh: Image.Image, phien) -> Image.Image | None:
    cat = remove(anh, session=phien, post_process_mask=True)
    # Bỏ các điểm gần như trong suốt khi tính khung sản phẩm
    khung = cat.getchannel("A").point(lambda a: 255 if a > 12 else 0).getbbox()
    if not khung:
        return None
    cat = cat.crop(khung)
    w, h = cat.size
    if w * h < 0.02 * anh.width * anh.height:  # mô hình chỉ giữ lại một mảnh rất nhỏ: coi là thất bại
        return None
    canh = int(max(w, h) / 0.84)  # lề 8% mỗi phía
    nen = Image.new("RGBA", (canh, canh), (0, 0, 0, 0))
    nen.paste(cat, ((canh - w) // 2, (canh - h) // 2), cat)
    nen.thumbnail((1000, 1000), Image.LANCZOS)
    return nen


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("danh_sach")
    p.add_argument("thu_muc_ra")
    p.add_argument("--uploads", default="/uploads")
    p.add_argument("--mo-hinh", default="isnet-general-use")
    a = p.parse_args()

    os.makedirs(a.thu_muc_ra, exist_ok=True)
    phien = new_session(a.mo_hinh)
    ket_qua, loi = [], []
    with open(a.danh_sach, encoding="utf-8") as f:
        dong = [d for d in csv.reader(f, delimiter="\t") if len(d) == 4]
    for i, (id_, slug, thu_tu, duong_dan) in enumerate(dong, 1):
        ten = f"{slug}-{thu_tu}.webp"
        dich = os.path.join(a.thu_muc_ra, ten)
        try:
            if not os.path.exists(dich):
                anh = tach_nen(doc_anh(duong_dan, a.uploads), phien)
                if anh is None:
                    raise ValueError("không tìm thấy sản phẩm trong ảnh")
                anh.save(dich, "WEBP", quality=88, method=6)
            ket_qua.append((id_, f"/uploads/san-pham/{ten}"))
            print(f"[{i}/{len(dong)}] OK  {ten}", flush=True)
        except Exception as e:  # noqa: BLE001 – ghi lỗi từng ảnh, làm tiếp ảnh khác
            loi.append((id_, duong_dan, str(e)))
            print(f"[{i}/{len(dong)}] LỖI {ten}: {e}", flush=True)

    with open(os.path.join(a.thu_muc_ra, "ket-qua.tsv"), "w", encoding="utf-8", newline="") as f:
        csv.writer(f, delimiter="\t").writerows(ket_qua)
    print(f"Xong: {len(ket_qua)} ảnh tách nền, {len(loi)} lỗi", flush=True)
    for id_, duong_dan, e in loi:
        print(f"  lỗi id={id_} {duong_dan}: {e}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
