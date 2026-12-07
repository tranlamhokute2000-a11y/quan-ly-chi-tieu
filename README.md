# Quản lý chi tiêu cá nhân

Theo dõi giao dịch bằng VND, tổng hợp thu chi theo tháng và xem biến động dòng tiền trong Excel.

**[Mở hoặc tải file Excel](outputs/01a25120-5d6d-76c2-9b22-10aab36a13c5/Quan_ly_chi_tieu_ca_nhan.xlsx)** · **[Xem mã SQL cho PostgreSQL](quan_ly_chi_tieu.sql)**

## Sử dụng file Excel

1. Mở trang **Giao dịch**. Thay 36 dòng minh họa trong vùng `B9:I44` bằng giao dịch của bạn. Bảng có sẵn 500 dòng nhập.
2. Nhập mỗi giao dịch trên một dòng. Điền mã duy nhất, ngày, loại `THU` hoặc `CHI`, danh mục, nội dung và số tiền VND nguyên dương. Tài khoản và ghi chú là tùy chọn.
3. Mở trang **Dòng tiền**. Chọn năm báo cáo ở `C5` và nhập số dư tại đầu năm ở `F5`. Báo cáo tự cập nhật tiền vào, tiền ra, dòng tiền ròng và số dư theo tháng. Cột **Kiểm tra dữ liệu** ở trang **Giao dịch** chỉ ra các dòng cần sửa.
4. Mở trang **SQL** để xem ánh xạ cột Excel, kiểu dữ liệu và truy vấn tổng hợp. Hai biểu đồ ở trang **Dòng tiền** thể hiện thu chi và chênh lệch thu chi theo tháng.

Dòng tiền ròng bằng tiền vào trừ tiền ra. Số dư cuối tháng bằng số dư đầu tháng cộng dòng tiền ròng của tháng đó.

## Nhập giao dịch vào PostgreSQL

1. Chạy câu lệnh `CREATE TABLE` trong [file SQL](quan_ly_chi_tieu.sql) để tạo bảng `personal_transactions`.
2. Trong Excel, lọc cột `data_status` theo **Hợp lệ**. Sao chép các ô đang hiển thị từ cột `B` đến `I`, bắt đầu ở hàng `8` để giữ tên cột, sang một trang tính mới.
3. Đặt ngày theo `yyyy-mm-dd` và số tiền theo định dạng **General** (**Chung**), rồi lưu trang tính thành **CSV UTF-8**.
4. Nhập CSV vào PostgreSQL theo thứ tự cột bên dưới. Dùng dấu phân cách trong tệp CSV và ánh xạ giá trị trống của `account` và `note` thành `NULL`.
5. Chạy truy vấn bắt đầu bằng `WITH monthly_cash_flow` để xem tổng tiền vào, tiền ra và dòng tiền ròng của các tháng có giao dịch.

| Cột CSV | Kiểu PostgreSQL | Nội dung |
| --- | --- | --- |
| `transaction_id` | `INTEGER` | Mã giao dịch nguyên dương, khóa chính |
| `transaction_date` | `DATE` | Ngày giao dịch |
| `direction` | `VARCHAR(3)` | `THU` hoặc `CHI` |
| `category` | `VARCHAR(80)` | Danh mục |
| `description` | `VARCHAR(255)` | Nội dung chi tiết |
| `account` | `VARCHAR(80)` | Tài khoản hoặc phương thức thanh toán, tùy chọn |
| `amount_vnd` | `BIGINT` | Số tiền VND nguyên dương, tối đa 12 chữ số |
| `note` | `VARCHAR(255)` | Ghi chú, tùy chọn |
