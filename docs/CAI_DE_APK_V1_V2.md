# F7 — cài đè APK schema v1 → v2, 23/12/2026

Đã cài hai APK thật cùng package `vn.edu.vhu.ltdd.f7_ghichu.upgrade`, cùng chứng thư debug, versionCode **1 → 2** trên Medium Phone API 37.1. Package và namespace đều riêng, không dùng ứng dụng F7 chính. `install -r` không xóa dữ liệu.

**Nguồn gốc v1:** repo không có APK lịch sử schema v1. `test_support/legacy_v1.dart` tái dựng một ứng dụng nhập ghi chú tối thiểu theo schema cũ (chưa có `ghim`), có guard package riêng. Đây là APK v1 tái dựng, không tuyên bố là bản v1 từng phát hành. Bản v2 dùng nguyên mã `lib/` hiện tại của F7. Không chép SQLite fixture vào thiết bị trong ca này.

## Kết quả

1. Cài APK v1 và dùng giao diện nhập/lưu hai ghi chú: `Zulu cũ` / `Nội dung tiếng Việt, "giữ nguyên"` và `Alpha mới` / `Dòng thứ hai sau cài đè`.
2. Dừng tiến trình, đọc bản sao CSDL: `user_version=1`, bốn cột `id,tieu_de,noi_dung,cap_nhat_luc`, hai dòng với ID 1/2. Theme tối và sort tiêu đề được v1 ghi bằng cùng khóa preferences của F7.
3. Cài đè APK v2 bằng `adb install -r`, mở ứng dụng thật để `onUpgrade` chạy. CSDL thành phiên bản 2, thêm `ghim=0` cho cả hai dòng. **Mọi cột cũ, ID, tiếng Việt và thời điểm đều giữ nguyên**.
4. Force-stop rồi mở tiến trình mới: theme tối còn, `Alpha mới` đứng trước `Zulu cũ`, sort đọc lại từ preferences. Đối chiếu DB sau cài đè và preferences xác nhận giá trị đã lưu.

[Đối chiếu trước/sau](doi_chieu_apk_v1_v2.json), [chữ ký v1](apk_v1_chu_ky.txt), [chữ ký v2](apk_v2_chu_ky.txt), [SHA-256 và nhận diện APK](apk_v1_v2_metadata.json). Cả hai chứng thư SHA-256 trùng nhau; APK mang versionCode 1/2. Hai APK dùng khóa debug cho môi trường thử, không phải bản phát hành ký khóa riêng.

Ảnh thật: [v1 đã nhập](minh_chung/cai_de_01_v1_da_nhap.png), [v2 giữ dữ liệu](minh_chung/cai_de_02_v2_giu_du_lieu.png), [mở lại giữ sort](minh_chung/cai_de_03_mo_lai_sort.png). XML tương ứng lấy từ máy ảo. Clipboard phục vụ nhập Unicode được trả về nội dung trước thử; không đưa clipboard cũ vào log.

## Chạy lại

Chạy `node scripts/prepare-upgrade.cjs` từ thư mục F7. Script chép các tệp được Git theo dõi và tệp mới không bị ignore vào `build/upgrade-fixture/v1` và `v2`; đổi cả namespace, applicationId và package MainActivity thành `.upgrade`. Bản v1 thay entry point bằng fixture. Không dùng `.upgrade` làm package phát hành.

```powershell
# Trong build/upgrade-fixture/v1
flutter build apk --debug --build-number=1
# Trong build/upgrade-fixture/v2
flutter build apk --debug --build-number=2
```

Cài v1 trên package thử chưa có dữ liệu, nhập ghi chú qua UI, sao lưu/đối chiếu DB, rồi cài v2 bằng `install -r` cùng thiết bị/khóa. Không `pm clear` giữa hai APK. Chỉ dọn package `.upgrade` sau khi đã chốt chứng cứ. `analysis_options.yaml` loại project sinh trong `build/upgrade-fixture` khỏi analyzer chính; fixture nguồn `test_support/legacy_v1.dart` vẫn được phân tích.

## Chứng cứ bổ sung đã đồng bộ

`integration_test/remaining_cases_test.dart` và [log 1/1 đạt](bo_sung_integration_2026-12-23.txt) từ phiên trước kiểm tra tiêu đề trống, hai kiểu sort, dựng lại widget/DAO và hủy/xác nhận xóa hết. Bộ đó có guard chỉ cho package `.remaining`. Không coi dựng lại widget là khởi động lại tiến trình; ca APK ở trên bổ sung bước còn thiếu. [Analyzer hiện tại](bo_sung_analyze_2026-12-23.txt) không lỗi.

Các lần điều khiển ban đầu không đạt vì dán Unicode/đồng bộ cửa sổ và parser preferences giả định sai kiểu XML; không tính các lượt đó là test ứng dụng đạt. Lượt cuối nhập bằng Ctrl+V khi form/IME sẵn sàng, đối chiếu preferences dạng `long` đúng với tệp thật. Không có thay đổi logic ứng dụng F7 trong đợt này. Chưa thử APK v1 lịch sử không có trong repo, reboot, mọi lỗi I/O hay mọi thiết bị; chưa có video/Word/PDF.
