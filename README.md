# Lịch Bloc Hải Phòng 2027 - Lê Tiến Dũng (`Lich2027-LTD` · v1.0)

Ứng dụng **Lịch Bloc Dương – Âm chuẩn Việt Nam (GMT+7)** dành cho iOS, hoạt động **100% offline, không quảng cáo**, tích hợp Widget Màn hình khóa, Widget Màn hình chính đa định dạng, nhắc Rằm / Mùng 1 / Ngày Cúng Giỗ và quản lý Công việc.

---

## Tính năng nổi bật (v1.0)

- **Lịch Âm – Dương chuẩn Việt Nam (GMT+7, 1900 – 2100):**
  - Thuật toán thiên văn Hồ Ngọc Đức chính xác 100%, đã kiểm chứng **73.414/73.414 ngày** (0 sai lệch), chuẩn cả các năm Việt Nam lệch ngày so với Trung Quốc (GMT+8) như Tết 1985 (`21/01`), Tết 2007 (`17/02`), Tháng 6 nhuận 2025 (`25/07`), Tết Đinh Mùi 2027 (`06/02`), Tết Canh Tuất 2030 (`02/02`).
  - Đầy đủ Can Chi Ngày/Tháng/Năm, 24 Tiết Khí và Giờ Hoàng Đạo chi tiết theo khung giờ.
- **4 Tab gọn gàng trong App:**
  1. **Tờ Lịch:** Xé lịch hằng ngày với **6 địa danh TP. Hải Phòng** (*Nhà Hát Lớn, Hồ Tam Bạc, Vịnh Lan Hạ – Cát Bà, Cầu Hoàng Văn Thụ, Cầu Bính, Hải Đăng Hòn Dấu*) hoặc **ảnh chọn trực tiếp từ Album điện thoại**.
  2. **Lịch Tháng (1900 – 2100):** Tra cứu nhanh mọi tháng/năm về trước và về sau, đánh dấu chấm tròn cho ngày có hẹn và gạch chân đỏ cho ngày giỗ.
  3. **Công Việc:** Liệt kê tách bạch công việc/cuộc hẹn theo tháng Dương lịch + Ngày giỗ Âm lịch tự quy đổi hàng năm, hỗ trợ đánh dấu hoàn thành & nhắc hẹn.
  4. **Tùy Chọn:** 5 Theme (**Glass iOS 27**, **Dark Room**, **Sáng**, **Tối**, **Giấy Dó**), chọn ảnh Album, 4 định dạng Widget Màn hình chính, 5 định dạng Icon theo ngày, và **Sao lưu / Khôi phục gộp ra file `.lich`** (đổi máy không mất dữ liệu).
- **Màn Hình Khóa Tết Đinh Mùi 2027:**
  - 4 hình nền Tết 2027 (Hoa Đào & Dê Vàng, Hoa Mai & Lồng Đèn, Đông Hồ Dê Vàng, 3D Dê Vàng) kèm hiệu ứng **pháo hoa 3 tầng sắc nét** (mở màn 2 chùm, bắn đều 1 quả mỗi 3 giây).

---

## 3 cách cài đặt lên điện thoại iPhone

### Cách 1: Cài file `.ipa` từ GitHub Release `v1.0` (Native SwiftUI + WidgetKit — Không cần Mac)
1. Vào mục **Releases → v1.0** của repo này và tải file `Lich2027-LTD-v1.0-unsigned.ipa` (được GitHub Actions tự động biên dịch từ mã nguồn SwiftUI trên macOS).
2. Dùng **Sideloadly** (trên Windows/Mac) hoặc **AltStore / SideStore** để ký bằng Apple ID cá nhân và cài trực tiếp lên iPhone (hỗ trợ đầy đủ Widget Màn hình chính & Màn hình khóa).

### Cách 2: Cài trực tiếp bằng Xcode (Nếu có máy Mac)
```bash
brew install xcodegen
xcodegen generate
open Lich2027LTD.xcodeproj
```
Chọn Team Apple ID cá nhân ở mục *Signing & Capabilities* cho cả 2 target (`Lich2027LTD` & `LichWidgetExtension`), cắm iPhone và bấm **Run (⌘R)**.

### Cách 3: Cài bản Web App Offline (PWA) ngay trong 10 giây qua Safari
1. Trong GitHub Repo **Settings → Pages**, chọn Source: **Deploy from a branch** → Branch: `main`, folder: `/docs` → Save.
2. Mở đường dẫn `https://<tên-github-của-bạn>.github.io/Lich2027-LTD/` bằng **Safari** trên iPhone.
3. Nhấn nút **Chia sẻ (Share)** → **Thêm vào MH chính (Add to Home Screen)** — ứng dụng chạy toàn màn hình, hoạt động offline hoàn toàn với đầy đủ lịch 1900–2100, công việc, ảnh Album và sao lưu file `.lich`.
