## Một lệnh cho macOS Terminal và Windows CMD

Chạy trong thư mục bạn có quyền ghi, trên macOS hoặc Windows 10/11 có sẵn `curl` và `tar`:

```text
curl -fLsS https://raw.githubusercontent.com/fast4gvpn/ADB-Tool/main/run.tar -o adb-tool-download.tar && tar -xf adb-tool-download.tar && "./ADBTool/run.cmd"
```

Mỗi lần chạy, lệnh tải bản mới và cập nhật các tệp của công cụ trong thư mục `ADBTool` tại thư mục hiện tại. Tệp tải xuống `adb-tool-download.tar` cũng nằm tại đó; các tệp trùng tên sẽ bị ghi đè. Chạy trong thư mục bạn có quyền ghi. Kiểm tra mã nguồn và nội dung `run.tar` trước khi chạy; các chức năng thay đổi hệ thống có thể yêu cầu quyền quản trị.

# Adobe Download Manager — Windows & macOS

Dự án độc lập, không thuộc SkyMyMac. Script xử lý các đường dẫn Adobe Genuine Service đã biết trên macOS, không cố ý chặn các ứng dụng Adobe khác.

## Lưu ý về lệnh chung

Không dùng mẫu `bash ... || powershell.exe ...` có `exit 0`: nó có thể hiển thị lỗi giả và che lỗi thật. Lệnh Bash chung bên dưới dành cho macOS và **Git Bash**. Đối với Command Prompt không có Git Bash, dùng lệnh Windows riêng bên dưới để tránh gọi Bash không tồn tại và giữ mã lỗi.

## Một lệnh chung cho macOS và Windows

Mở **Terminal** trên macOS hoặc **Git Bash** trên Windows, rồi chạy:

```bash
curl -fLsS https://raw.githubusercontent.com/fast4gvpn/ADB-Tool/main/launcher.sh -o "$HOME/agm-launcher.sh" && bash "$HOME/agm-launcher.sh"
```

Windows cần cài Git for Windows để có Git Bash; Command Prompt không chạy được cú pháp Bash này. Để dùng chức năng AGS trên Windows, mở Git Bash bằng **Run as administrator**. Bộ khởi chạy kiểm tra hệ điều hành và SHA-256 của script con trước khi chạy. Phiên bản script con được ghim vào bản cụ thể; khi cập nhật menu cần cập nhật launcher.

## Windows 10/11 — Command Prompt

Mở **Command Prompt** (chọn Run as administrator nếu sử dụng mục AGS), dán một dòng:

```cmd
curl -fLsS https://raw.githubusercontent.com/fast4gvpn/ADB-Tool/main/windows-launcher.cmd -o "%TEMP%\agm-launcher.cmd" && call "%TEMP%\agm-launcher.cmd"
```

Lệnh dùng Windows PowerShell có sẵn, không cần Git Bash. Bộ khởi chạy kiểm tra SHA-256 của script menu. Chưa kiểm thử trực tiếp trên Windows.

## Windows 10/11 — PowerShell

Mở PowerShell và chạy:

```powershell
Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/fast4gvpn/ADB-Tool/main/Adobe-Genuine-Manager-Windows.ps1' -OutFile "$env:USERPROFILE\Downloads\Adobe-Genuine-Manager-Windows.ps1"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\Adobe-Genuine-Manager-Windows.ps1"
```

Chọn 1 để tải và mở trình cài Creative Cloud chính thức. Đối với lựa chọn 2, 3 hoặc 4, mở PowerShell bằng **Run as administrator** trước khi chạy lệnh thứ hai. Lựa chọn 2 chỉ nhắm vào tên service, task, tiến trình và đường dẫn AGS được liệt kê trong script. Lựa chọn 4 gỡ ACL do script tạo; dịch vụ đã xoá không được khôi phục tự động.

**Windows chưa được kiểm thử thực tế.** ACL có thể gây lỗi cài/cập nhật Creative Cloud; không thể bảo đảm ngăn AGS cài lại nếu trình cài có quyền quản trị. Nếu gặp lỗi, chọn 4 để gỡ chặn rồi thử lại trình cài Adobe.

## macOS

Chạy menu bằng tài khoản người dùng (không thêm sudo):

```bash
bash remove-adobe-genuine-macos.sh
```

- Chọn **1** để tải và mở DMG Creative Cloud chính thức. Mở ứng dụng Install trong DMG và hoàn tất theo hướng dẫn Adobe; bước này không tự cài im lặng.
- Chọn **2** để xử lý Adobe Genuine Service; macOS sẽ yêu cầu mật khẩu quản trị nếu cần.
- Chọn **3** để kiểm tra AGS, hoặc **4** để hoàn tác chặn.

Có thể gọi trực tiếp `bash remove-adobe-genuine-macos.sh download`, `install`, `status` hoặc `undo`. Tải trực tiếp hỗ trợ Apple Silicon và Intel chạy macOS 15 trở lên; Intel chạy macOS cũ hơn sẽ mở trang tải chính thức của Adobe.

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

## Tải app

Chọn mục 5 để xem danh sách và chọn ứng dụng theo số. Các link Google Drive và GitHub được cấu hình sẵn trong mã nguồn công khai; quyền tải phụ thuộc vào cài đặt chia sẻ của từng file. Google Drive có thể yêu cầu đăng nhập hoặc xác nhận file lớn. Công cụ kích hoạt DMG chỉ hiển thị trên Mac; tên `x64` không đủ để xác nhận hệ điều hành tương thích. Các file do người dùng cung cấp chưa được xác minh nguồn gốc, an toàn hoặc khả năng tương thích; script không tự giải nén hay chạy chúng.

## Adobe Creative Cloud Cleaner

Chọn **6** trong menu để tải trực tiếp từ Adobe, xác minh chữ ký và mở Adobe Creative Cloud Cleaner phù hợp với Windows hoặc macOS. Tự chọn ứng dụng cần dọn theo [hướng dẫn Adobe](https://helpx.adobe.com/download-install/apps/troubleshoot/download-failure/cc-cleaner-tool-installation-problems.html). Hãy sao lưu và xem kỹ danh sách: công cụ có thể xoá ứng dụng và cấu hình Adobe. Menu không tự thực hiện xoá; công cụ có thể yêu cầu quyền quản trị.
