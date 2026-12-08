"được làm bằng SQL Server 2022"
# HƯỚNG DẪN CÀI ĐẶT VÀ CHẠY KIỂM THỬ CƠ SỞ DỮ LIỆU
**Đề tài:** Hệ thống quản lý bán hàng và kho nguyên liệu quán cà phê  
**Hệ quản trị:** Microsoft SQL Server 2019+ (Docker Linux / Windows)  
**Công cụ thực thi:** SQL Server Management Studio (SSMS) hoặc JetBrains DataGrip  

---

## 1. Cấu trúc thư mục nộp bài
* `BaoCaoTieuLuanQuanLyQuanCaPhe.docx`: Báo cáo tiểu luận hoàn chỉnh (Chương 1 – Chương 6).
* `01_KhoiTao_CSDL.sql`: Khởi tạo database `QuanLyQuanCaPhe`, 20 bảng, 8 Index, 3 View, 2 Trigger, 8 Stored Procedure, dữ liệu mẫu và các truy vấn báo cáo (Chương 4).
* `02_PhanQuyen_Backup.sql`: Tạo Role, Login, User, phân quyền RBAC chi tiết cho 5 vai trò và kịch bản sao lưu/phục hồi dữ liệu (Chương 5).
* `03_KiemThu.sql`: Bộ 24 kịch bản kiểm thử tự động về ràng buộc toàn vẹn, quy trình nghiệp vụ, kiểm soát tồn kho và phân quyền bảo mật (Chương 6).
* `README.md`: Tài liệu hướng dẫn cài đặt và vận hành nhanh.

---

## 2. Yêu cầu môi trường
* **Microsoft SQL Server 2019** trở lên (cài đặt trực tiếp trên Windows hoặc chạy qua Docker container).
* Công cụ kết nối cơ sở dữ liệu: **SSMS** hoặc **JetBrains DataGrip**.
* Kết nối bằng tài khoản có quyền quản trị hệ thống (`sa` hoặc tài khoản thuộc nhóm `sysadmin` / `db_owner`).

---

## 3. Các bước cài đặt và thực thi (theo đúng thứ tự)

### Bước 1: Khởi tạo cơ sở dữ liệu và dữ liệu mẫu
1. Mở **SSMS** hoặc **JetBrains DataGrip** và kết nối tới SQL Server bằng tài khoản `sa`.
2. Mở file `01_KhoiTao_CSDL.sql` và nhấn **Execute** (chạy toàn bộ file).
3. Hệ thống sẽ tự động:
   * Tạo CSDL `QuanLyQuanCaPhe` (an toàn, không xóa dữ liệu nếu đã tồn tại).
   * Tạo 20 bảng đạt chuẩn 3NF, các chỉ mục (`IX_*`), 3 khung nhìn (`vw_CanhBaoTonKho`, `vw_MonVaCongThuc`, `vw_DoanhThuTheoNgay`), 2 Trigger và 8 Stored Procedure nghiệp vụ.
   * Nạp dữ liệu mẫu cho 5 nhân viên, 5 vai trò, thực đơn, công thức và các chứng từ mẫu.
   * Hiển thị kết quả các truy vấn báo cáo doanh thu, món bán chạy và xuất – nhập – tồn.

### Bước 2: Thiết lập phân quyền bảo mật (RBAC) và Sao lưu
1. Mở file `02_PhanQuyen_Backup.sql` trên kết nối `sa` và nhấn **Execute**.
2. Hệ thống sẽ khởi tạo 4 Database Role (`Role_QuanLy`, `Role_ThuNgan`, `Role_PhaChe`, `Role_Kho`), 4 Server Login (`login_quanly`, `login_thungan`, `login_phache`, `login_kho`) và áp dụng phân quyền chi tiết.
3. *(Tùy chọn)* Đối với phần **5.4 Sao lưu & Phục hồi**:
   * Trên **SQL Server Docker (Linux)**: sử dụng đường dẫn mặc định `/var/opt/mssql/data/`.
   * Trên **SQL Server Windows**: đổi đường dẫn `TO DISK` sang thư mục đã tồn tại trên ổ đĩa (ví dụ: `N'C:\Backup\QuanLyQuanCaPhe_Full.bak'`).

### Bước 3: Chạy bộ kịch bản kiểm thử (24 Test Cases)
1. Mở file `03_KiemThu.sql` và nhấn **Execute**.
2. Toàn bộ 24 kịch bản (`TC-DL01`→`05`, `TC-NV01`→`07`, `TC-TK01`→`07`, `TC-PQ01`→`05`) đều được bọc trong `BEGIN TRAN ... ROLLBACK TRAN` hoặc tự động dọn dẹp sau khi chạy nên không làm sai lệch tồn kho gốc.
3. Riêng kịch bản **`TC-TK05`** (kiểm thử tranh chấp đồng thời hai thu ngân bán cùng lúc nguyên liệu sắp hết) được đặt trong khối chú thích để chạy song song trên 2 cửa sổ Query Console độc lập nhằm quan sát cơ chế khóa `WITH (UPDLOCK, HOLDLOCK)`.

---

## 4. Danh sách tài khoản kiểm thử phân quyền

| Vai trò | SQL Server Login | Mật khẩu | Database User | Phạm vi quyền hạn chính |
| :--- | :--- | :--- | :--- | :--- |
| **Admin** | `sa` | *(Theo cấu hình máy)* | `dbo` | Toàn quyền quản trị hệ thống, tài khoản và sao lưu/phục hồi |
| **Quản lý** | `login_quanly` | `QuanLy@2026!` | `user_quanly` | Quản lý thực đơn, công thức, phê duyệt phiếu và xem báo cáo doanh thu |
| **Thu ngân** | `login_thungan` | `ThuNgan@2026!` | `user_thungan` | Tạo đơn hàng, thanh toán, hủy đơn trước pha chế; bị chặn sửa giá & kho |
| **Pha chế** | `login_phache` | `PhaChe@2026!` | `user_phache` | Xem món, công thức, cập nhật tiến độ pha chế; bị chặn xem chứng từ kho |
| **Nhân viên kho** | `login_kho` | `Kho@2026!` | `user_kho` | Lập phiếu nhập/xuất/kiểm kê, xem tồn kho; bị chặn xem đơn hàng & doanh thu |
