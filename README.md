# Adobe Genuine Manager — macOS

Dự án độc lập, không thuộc SkyMyMac. Script xử lý các đường dẫn Adobe Genuine Service đã biết trên macOS, không cố ý chặn các ứng dụng Adobe khác.

## Sử dụng

```bash
sudo bash remove-adobe-genuine-macos.sh install
```

Sau khi khởi động lại, kiểm tra trạng thái (chỉ đọc):

```bash
sudo bash remove-adobe-genuine-macos.sh status
```

Để gỡ quyền hạn chế do script tạo:

```bash
sudo bash remove-adobe-genuine-macos.sh undo
```

Lệnh install xoá các thành phần AGS tìm được, thêm ACL hạn chế ghi vào thư mục AGS và xoá khối hosts do phiên bản SkyMac cũ tạo nếu có. Nó không thêm quy tắc chặn mạng mới. Undo không khôi phục dịch vụ đã xoá; dùng bộ cài Adobe nếu cần khôi phục.

ACL không ngăn chắc chắn trình cài chạy quyền quản trị thay đổi quyền hoặc cài lại; script chưa được kiểm thử với mọi phiên bản Adobe/macOS. Kiểm tra script trước khi chạy và sao lưu dữ liệu cần thiết.

## Khi Creative Cloud báo lỗi cài đặt hoặc cập nhật

ACL chặn AGS có thể ngăn trình cài xoá hoặc cập nhật AdobeGCClient. Adobe mô tả trường hợp này trong [hướng dẫn lỗi 11](https://helpx.adobe.com/download-install/apps/troubleshoot/error-codes-1-99/ags_error11.html). Không có bảo đảm rằng việc chặn AGS tương thích với mọi bản cài Creative Cloud.

Chạy `sudo bash remove-adobe-genuine-macos.sh undo`, sau đó thử lại trình cài. Undo chỉ xoá thư mục chặn nếu thư mục trống; nếu có dữ liệu thì giữ lại. Adobe có thể cài lại AGS.
