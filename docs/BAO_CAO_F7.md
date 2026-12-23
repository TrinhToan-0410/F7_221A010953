# Lab F7 — Ghi chú lưu cục bộ

**Trịnh Thanh Toàn — MSSV 221A010953 — Lớp INT421104**

Dùng sqflite cho ghi chú và shared_preferences cho chế độ tối cùng thứ tự sắp xếp. Hỗ trợ thêm, sửa, ghim, tìm, vuốt xóa và hoàn tác. Phần nâng cao xuất ghi chú ra tệp TXT UTF-8 trong thư mục ứng dụng.

| STT | Kịch bản | Quan sát |
|---|---|---|
| 1 | Tạo ghi chú | Integration cũ xác nhận tạo và hiển thị; APK v1 thử mới nhập/lưu hai ghi chú qua UI |
| 2 | Tắt hẳn rồi mở lại | Bản thường ở lượt trước giữ note; bản v2 thử mới giữ đủ hai ghi chú tiếng Việt sau force-stop |
| 3 | Sửa tiêu đề | Integration cũ xác nhận sửa nội dung; chưa có chứng cứ riêng đầy đủ cho đổi tiêu đề rồi quay lại |
| 4 | Vuốt xóa → Hoàn tác | Integration cũ đạt, nội dung và trạng thái ghim còn khi mở lại DAO |
| 5 | Xóa dòng thứ hai trong danh sách 5 dòng | Chưa xác nhận đúng cấu hình 5 dòng/đúng dòng thứ hai; test vuốt đơn lẻ không thay ca này |
| 6 | Tìm từ khóa tiếng Việt có dấu | Chưa xác nhận riêng thao tác tìm có dấu; nhập/lưu UTF-8 đã có chứng cứ migration |
| 7 | Tìm một dấu nháy đơn | Truy vấn có tham số trong mã; chưa xác nhận UI ca này |
| 8 | Đổi tối, tắt rồi mở lại | Đạt bản thường ở lượt trước; APK v1→v2 và mở tiến trình mới giữ theme tối |
| 9 | Đổi sort, tắt rồi mở lại | Test bổ sung xác nhận đổi hai kiểu; APK thử giữ sort tiêu đề khi nâng cấp và sau force-stop/mở tiến trình mới |
| 10 | Ghim ghi chú cũ | Integration cũ xác nhận ghim, giữ giá trị khi mở lại DAO; chưa đo riêng mọi vị trí trong danh sách dài |

Các dòng trên theo đúng 10 tình huống của đề, không gộp migration vào một dòng thay cho ca tìm kiếm. [Kiểm thử 22/12](KIEM_THU_2026-12-22.md), [rà soát lỗi lưu](RA_SOAT_2026-12-23.md), [cài đè APK và kết quả bổ sung](CAI_DE_APK_V1_V2.md).

Đã kiểm tra APK schema v1 tái dựng → APK v2 thật cùng chữ ký/package thử riêng, giữ đủ 2/2 dòng, mọi cột cũ/ID và thêm ghim=0. Không gọi fixture v1 là APK lịch sử đã phát hành. Xuất TXT đã được integration cũ xác nhận. Analyzer hiện tại không lỗi; test bổ sung trước đó 1/1 đạt nay có log trong docs. Không thay đổi logic app trong lượt này; còn Word/PDF/video và các ca chưa xác nhận ghi rõ trong bảng.
