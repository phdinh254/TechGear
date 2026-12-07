# Nạp bộ sản phẩm mẫu: chép ảnh vào thư mục upload của backend rồi chạy san-pham-mau.sql vào CSDL.
# Chạy từ thư mục gốc dự án:  powershell -ExecutionPolicy Bypass -File data\nap-du-lieu.ps1
# Mặc định nạp vào container MySQL của docker-compose.yml (techgear-mysql). Dùng MySQL khác:
#   powershell -ExecutionPolicy Bypass -File data\nap-du-lieu.ps1 -MySql "C:\duong-dan\mysql.exe" -Port 3306 -User root -Password "" -Database techgear
param(
    [string]$MySql = "",
    [int]$Port = 3306,
    [string]$DbHost = "127.0.0.1",
    [string]$User = "techgear",
    [string]$Password = "techgear",
    [string]$Database = "techgear",
    [string]$Container = "techgear-mysql"
)
$ErrorActionPreference = "Stop"
# PowerShell 5.1 mặc định gửi chuỗi qua pipe bằng ASCII – phải ép UTF-8 (không BOM) để giữ tiếng Việt
$OutputEncoding = New-Object System.Text.UTF8Encoding $false
$data = $PSScriptRoot
$goc = Split-Path $data -Parent

# 1. Ảnh → source/backend/uploads/san-pham (backend phục vụ tại /uploads/san-pham/...)
$dich = Join-Path $goc "source\backend\uploads\san-pham"
New-Item -ItemType Directory -Force $dich | Out-Null
$anh = Get-ChildItem (Join-Path $data "anh-san-pham") -Filter *.jpg
$anh | Copy-Item -Destination $dich -Force
Write-Host "Da chep $($anh.Count) anh vao $dich"

# Ảnh ô danh mục ở trang chủ → source/backend/uploads/danh-muc
$dichDm = Join-Path $goc "source\backend\uploads\danh-muc"
New-Item -ItemType Directory -Force $dichDm | Out-Null
$anhDm = Get-ChildItem (Join-Path $data "anh-danh-muc") -Filter *.jpg
$anhDm | Copy-Item -Destination $dichDm -Force
Write-Host "Da chep $($anhDm.Count) anh danh muc vao $dichDm"

# 2. SQL (đọc UTF-8, gửi qua stdin)
$sql = Join-Path $data "san-pham-mau.sql"
if ($MySql -eq "") {
    Get-Content $sql -Raw -Encoding UTF8 | docker exec -i $Container mysql --default-character-set=utf8mb4 "-u$User" "-p$Password" $Database
} else {
    $pw = if ($Password -ne "") { "-p$Password" } else { $null }
    Get-Content $sql -Raw -Encoding UTF8 | & $MySql --default-character-set=utf8mb4 -h $DbHost -P $Port "-u$User" $pw $Database
}
if ($LASTEXITCODE -ne 0) { throw "Nap SQL that bai (ma loi $LASTEXITCODE)" }
Write-Host "Xong. Mo http://localhost:5173 de xem san pham moi."
