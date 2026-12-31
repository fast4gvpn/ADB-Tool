#!/bin/bash
# Cài hoặc hoàn tác chặn Adobe Genuine Service. macOS 12+; chạy bằng sudo.
set -euo pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin

mode=${1:-}
if [ -z "$mode" ]; then
    if [ ! -t 0 ]; then
        echo "Cách dùng: bash $0 [download|drive|cleaner|install|status|undo]" >&2
        exit 2
    fi
    printf '%s\n' '=== Adobe Download Manager ===' \
        '1. Tải và mở bộ cài Creative Cloud' \
        '2. Chặn Adobe Genuine Service' \
        '3. Kiểm tra trạng thái AGS' \
        '4. Gỡ quyền chặn AGS' \
        '5. Tải app' \
        '6. Adobe Creative Cloud Cleaner' \
        '0. Thoát'
    read -r -p 'Chọn: ' choice
    case "$choice" in
        1) mode=download ;;
        2) mode=install ;;
        3) mode=status ;;
        4) mode=undo ;;
        5) mode=drive ;;
        6) mode=cleaner ;;
        0) exit 0 ;;
        *) echo 'Lựa chọn không hợp lệ.' >&2; exit 2 ;;
    esac
fi
case "$mode" in download|drive|cleaner|install|status|undo) ;; *) echo "Cách dùng: bash $0 [download|drive|cleaner|install|status|undo]" >&2; exit 2 ;; esac

if [ "$mode" = cleaner ]; then
    if [ "$(id -u)" -eq 0 ]; then
        echo 'Hãy chạy mục Cleaner bằng tài khoản người dùng, không dùng sudo.' >&2
        exit 1
    fi
    echo 'Đang tải Adobe Creative Cloud Cleaner chính thức cho macOS...'
    echo 'Công cụ có thể gỡ ứng dụng và cấu hình Adobe: hãy sao lưu và xem kỹ lựa chọn.'
    cleaner_dir=$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/adobe-cleaner.XXXXXXXX")
    cleaner_mount="$cleaner_dir/mount"
    cleaner_dmg="$cleaner_dir/AdobeCreativeCloudCleanerTool.dmg"
    cleaner_mounted=0
    cleanup_cleaner() {
        if [ "$cleaner_mounted" -eq 1 ]; then
            if ! /usr/bin/hdiutil detach "$cleaner_mount" -quiet; then
                echo "Không tháo được DMG; giữ file tại: $cleaner_dir" >&2
                return
            fi
        fi
        /bin/rm -rf "$cleaner_dir"
    }
    trap cleanup_cleaner EXIT
    /usr/bin/curl --fail --location --retry 2 --connect-timeout 20 \
        'https://swupmf.adobe.com/webfeed/CleanerTool/mac/AdobeCreativeCloudCleanerTool.dmg' -o "$cleaner_dmg"
    /usr/bin/hdiutil verify "$cleaner_dmg" >/dev/null
    /bin/mkdir "$cleaner_mount"
    /usr/bin/hdiutil attach -readonly -nobrowse -mountpoint "$cleaner_mount" "$cleaner_dmg" >/dev/null
    cleaner_mounted=1
    cleaner_app="$cleaner_mount/Adobe Creative Cloud Cleaner Tool.app"
    [ -d "$cleaner_app" ] && [ ! -L "$cleaner_app" ] || { echo 'Không tìm thấy ứng dụng Cleaner trong DMG.' >&2; exit 1; }
    /usr/bin/codesign --verify --deep --strict -R '=anchor apple generic and certificate leaf[subject.OU] = "JQ525L2MZD" and identifier "com.Adobe.Installers.AdobeCreativeCloudCleanerTool"' "$cleaner_app" || {
        echo 'Không xác minh được chữ ký Adobe của Cleaner; đã dừng.' >&2; exit 1;
    }
    echo 'Đã xác minh chữ ký Adobe. Đang mở Cleaner; hãy tự chọn thao tác trong công cụ.'
    /usr/bin/open -n -W "$cleaner_app"
    echo 'Đã đóng Cleaner.'
    exit 0
fi

if [ "$mode" = drive ]; then
    if [ "$(id -u)" -eq 0 ]; then
        echo 'Hãy chạy mục Drive bằng tài khoản người dùng, không dùng sudo.' >&2
        exit 1
    fi
    printf '%s\n' '=== Tải app ===' \
        '1. Photoshop 2026 v27.8.0.13' \
        '2. After Effects 2026 v26.0.0.67 x64' \
        '3. InDesign 2026 21.4.1.004 x64' \
        '4. Illustrator 2026 v30.1.0.136 x64' \
        '5. Media Encoder 2026 v26.0.0 x64' \
        '6. Premiere Pro 2026 v26.3.0.93 x64' \
        '7. Acrobat 2026 v26.3.22182 x64' \
        '8. Lightroom Classic 2026 15.5.1 x64' \
        '9. Adobe Activation Tool 1.2.9 (macOS DMG)' \
        '10. Nhập link Google Drive khác' \
        '0. Thoát'
    read -r -p 'Chọn app: ' app_choice
    case "$app_choice" in
        1) drive_url='https://drive.google.com/uc?export=download&id=1pf1x6u-3oApWn_9gZSxAK3UxJt8nWF68' ;;
        2) drive_url='https://drive.google.com/uc?export=download&id=1unqRTYQAnLi_0estDywQ6V858Lj3t6jN' ;;
        3) drive_url='https://drive.google.com/uc?export=download&id=1BygvWDo4NoSzNN-FRDmZiR6K7IFpLw0q' ;;
        4) drive_url='https://drive.google.com/uc?export=download&id=1chzfkV29dz_qA8NhPk1OoQSZcbLvgN2N' ;;
        5) drive_url='https://drive.google.com/uc?export=download&id=1dlS0GHFtu0d5Vb94h-m7mGPXYc4FRibK' ;;
        6) drive_url='https://drive.google.com/uc?export=download&id=1mZDkeLxCnpPas2GBv8MbMOcWuwnfYam9' ;;
        7) drive_url='https://drive.google.com/uc?export=download&id=13XGD_T1Tl8JobFHtSaqYf392Z2tj7WeF' ;;
        8) drive_url='https://drive.google.com/uc?export=download&id=1FpZisdzFse0IHFXXOdmLk2wrpApLCYA5' ;;
        9) echo 'Đang mở đường tải file do người dùng cung cấp.'; /usr/bin/open 'https://github.com/fast4gvpn/premium/raw/refs/heads/main/Adobe%20Activation%20Tool%201.2.9%20%5BMacKed%5D.dmg'; exit 0 ;;
        10)
            read -r -p 'Dán link chia sẻ Google Drive: ' drive_url
            if [[ ! "$drive_url" =~ ^https://drive\.google\.com/file/d/[A-Za-z0-9_-]+/view([?][A-Za-z0-9_=&%-]*)?$ ]]; then
                echo 'Link Google Drive không hợp lệ.' >&2; exit 1
            fi ;;
        0) exit 0 ;;
        *) echo 'Lựa chọn không hợp lệ.' >&2; exit 2 ;;
    esac
    echo 'Mở Google Drive; đăng nhập và xác nhận tải nếu Drive yêu cầu.'
    /usr/bin/open "$drive_url"
    exit 0
fi

if [ "$mode" = download ]; then
    if [ "$(id -u)" -eq 0 ]; then
        echo "Hãy chạy lựa chọn tải bằng tài khoản người dùng, không dùng sudo: bash $0 download" >&2
        exit 1
    fi
    arch=$(/usr/bin/uname -m)
    major=$(/usr/bin/sw_vers -productVersion | /usr/bin/cut -d. -f1)
    base='https://ccmdls.adobe.com/AdobeProducts/StandaloneBuilds/ACCC/ESD/6.11.1/1.9'
    case "$arch" in
        arm64) url="$base/macarm64/ACCCx6_11_1_1_9.dmg" ;;
        x86_64)
            if [ "$major" -lt 15 ]; then
                echo 'Hãy chọn đúng phiên bản macOS tại trang tải chính thức của Adobe.'
                /usr/bin/open 'https://helpx.adobe.com/download-install/apps/download-install-apps/creative-cloud-apps/download-creative-cloud-desktop-app-using-direct-links.html'
                exit 0
            fi
            url="$base/osx10/ACCCx6_11_1_1_9.dmg" ;;
        *) echo "Kiến trúc không hỗ trợ: $arch" >&2; exit 1 ;;
    esac
    downloads="$HOME/Downloads"
    [ -d "$downloads" ] || { echo 'Không tìm thấy thư mục Downloads.' >&2; exit 1; }
    tmp=$(/usr/bin/mktemp "$downloads/.creative-cloud-download.XXXXXXXX")
    trap '/bin/rm -f "$tmp"' EXIT
    echo 'Đang tải bộ cài chính thức từ Adobe...'
    /usr/bin/curl --fail --location --retry 2 --connect-timeout 20 --output "$tmp" "$url"
    /usr/bin/hdiutil verify "$tmp" >/dev/null || { echo 'Không xác minh được file DMG.' >&2; exit 1; }
    dest="$downloads/CreativeCloud-$(/usr/bin/uuidgen).dmg"
    /bin/mv -n "$tmp" "$dest"
    trap - EXIT
    echo "Đã tải: $dest"
    /usr/bin/open "$dest"
    echo 'Hãy mở Install trong ổ đĩa vừa hiện, đăng nhập nếu được yêu cầu và làm theo hướng dẫn.'
    exit 0
fi
if [ "$(id -u)" -ne 0 ]; then
    exec /usr/bin/sudo /bin/bash "$0" "$mode"
fi
hosts=/etc/hosts
client='/Library/Application Support/Adobe/AdobeGCClient'
parent='/Library/Application Support/Adobe'
marker="$parent/.skymac-ags-block"
acl='everyone deny add_file,add_subdirectory,delete,delete_child,writeattr,writeextattr'
begin='# BEGIN SKYMAC ADOBE GENUINE BLOCK'
end='# END SKYMAC ADOBE GENUINE BLOCK'

if [ "$mode" = status ]; then
    issues=0
    echo '=== Kiểm tra Adobe Genuine Service ==='
    for plist in \
        /Library/LaunchAgents/com.adobe.AdobeGCInvoker-1.0.plist \
        /Library/LaunchAgents/com.adobe.AGSService.plist \
        /Library/LaunchDaemons/com.adobe.agsservice.plist \
        /Library/LaunchDaemons/com.adobe.AGService.plist; do
        if [ -e "$plist" ] || [ -L "$plist" ]; then
            echo "CẦN KIỂM TRA: còn tệp khởi chạy: $plist"
            issues=1
        fi
    done
    running=$(/bin/ps -axo pid=,comm= | /usr/bin/awk '$2 ~ /(^|\/)(AdobeGCClient|AGSService|AGMService|Adobe_Genuine_Software_Integrity_Service)$/ { print }')
    if [ -n "$running" ]; then
        echo 'CẦN KIỂM TRA: phát hiện tiến trình có tên AGS:'
        printf '%s\n' "$running"
        issues=1
    else
        echo 'Không thấy tiến trình AGS theo tên đã biết.'
    fi
    for label in Adobe_Genuine_Software_Integrity_Service com.adobe.agsservice com.adobe.AGService; do
        if /bin/launchctl print "system/$label" >/dev/null 2>&1; then
            echo "CẦN KIỂM TRA: launchd còn đăng ký: $label"
            issues=1
        fi
    done
    if [ -f "$marker" ] && [ ! -L "$marker" ] && [ -d "$client" ] && [ ! -L "$client" ]; then
        perms=$(/usr/bin/stat -f '%u %Lp' "$client")
        acl_text=$(/bin/ls -lde "$client")
        if [ "$perms" = '0 0' ] && printf '%s\n' "$acl_text" | /usr/bin/grep -q 'deny.*add_file.*delete'; then
            echo 'Có thư mục chặn do script tạo; chủ sở hữu root, mode 000 và ACL từ chối ghi được nhận diện.'
        else
            echo 'CẦN KIỂM TRA: quyền thư mục chặn không như dự kiến.'
            issues=1
        fi
    else
        echo 'CẦN KIỂM TRA: không tìm thấy thư mục hoặc dấu đánh dấu chặn do script tạo.'
        issues=1
    fi
    echo 'Kết quả chỉ phản ánh tên và đường dẫn đã biết; trình cài có quyền quản trị vẫn có thể cài lại.'
    if [ "$issues" -eq 0 ]; then
        echo 'OK: không phát hiện AGS đang chạy hoặc tệp khởi chạy đã biết; quyền chặn hiện diện.'
    else
        echo 'Có mục cần kiểm tra; vui lòng gửi kết quả này để được hỗ trợ.'
        exit 1
    fi
    exit 0
fi

[ -f "$hosts" ] && [ ! -L "$hosts" ] || { echo 'Tệp hosts không hợp lệ.' >&2; exit 1; }
mkdir -p "$parent"
[ ! -L "$parent" ] && [ ! -L "$client" ] || { echo 'Từ chối đường dẫn Adobe dạng liên kết.' >&2; exit 1; }
tmp=$(/usr/bin/mktemp -t skymac-hosts.XXXXXX)
trap '/bin/rm -f "$tmp"' EXIT
# Remove only blocks previously written by this script. Preserve all other entries.
/usr/bin/awk -v begin="$begin" -v end="$end" '
    $0 == begin { if (inside) exit 2; inside=1; next }
    $0 == end { if (!inside) exit 2; inside=0; next }
    !inside { print }
    END { if (inside) exit 2 }
' "$hosts" > "$tmp" || { echo 'Khối hosts không hợp lệ; không thay đổi.' >&2; exit 1; }
# Migrate away from the previous release's managed block without touching
# user-created entries or other Adobe domains.
if ! /usr/bin/cmp -s "$hosts" "$tmp"; then
    backup="/etc/hosts.skymac-$(/bin/date +%Y%m%d-%H%M%S)-$$.bak"
    /bin/cp -p "$hosts" "$backup"
    /bin/cat "$tmp" > "$hosts" || { /bin/cp "$backup" "$hosts"; echo 'Không cập nhật được hosts.' >&2; exit 1; }
    /usr/bin/dscacheutil -flushcache || true
    /usr/bin/killall -HUP mDNSResponder 2>/dev/null || true
    echo "Đã xoá khối hosts do bản cũ tạo. Bản sao: $backup"
fi
if [ "$mode" = undo ]; then
    if [ -f "$marker" ] && [ -d "$client" ] && [ ! -L "$client" ]; then
        /bin/chmod -a "$acl" "$client" 2>/dev/null || true
        /bin/chmod 755 "$client"
        # Remove only an empty placeholder; preserve any data installed later.
        if /bin/rmdir "$client" 2>/dev/null; then
            echo 'Đã xoá thư mục chặn trống.'
        else
            echo 'Thư mục chứa dữ liệu hoặc chưa xoá được: giữ nguyên để tránh mất dữ liệu.'
        fi
        /bin/rm -f "$marker"
    fi
    echo 'Đã gỡ quyền chặn của script. Hãy thử lại trình cài Adobe; AGS có thể được cài lại.'
    exit 0
fi

failed=0
for plist in \
    /Library/LaunchAgents/com.adobe.AdobeGCInvoker-1.0.plist \
    /Library/LaunchAgents/com.adobe.AGSService.plist \
    /Library/LaunchDaemons/com.adobe.agsservice.plist \
    /Library/LaunchDaemons/com.adobe.AGService.plist; do
    [ -f "$plist" ] && [ ! -L "$plist" ] || continue
    label=$(/usr/libexec/PlistBuddy -c 'Print :Label' "$plist" 2>/dev/null || true)
    case "$plist:$label" in
        /Library/LaunchAgents/com.adobe.AdobeGCInvoker-1.0.plist:com.adobe.AdobeGCInvoker-1.0|/Library/LaunchAgents/com.adobe.AGSService.plist:com.adobe.AGSService|/Library/LaunchDaemons/com.adobe.agsservice.plist:com.adobe.agsservice|/Library/LaunchDaemons/com.adobe.agsservice.plist:Adobe_Genuine_Software_Integrity_Service|/Library/LaunchDaemons/com.adobe.AGService.plist:com.adobe.AGService) ;;
        *) echo "Bỏ qua plist có Label không khớp: $plist" >&2; failed=1; continue ;;
    esac
    case "$plist" in
        /Library/LaunchDaemons/*) /bin/launchctl bootout system "$plist" 2>/dev/null || true ;;
        *) uid=$(/usr/bin/stat -f '%u' /dev/console); if [ "$uid" -gt 0 ]; then /bin/launchctl bootout "gui/$uid" "$plist" 2>/dev/null || true; fi ;;
    esac
    if /bin/rm -f "$plist"; then echo "Đã xoá: $plist"; else failed=1; fi
done

# Remove the original client then create a root-owned restricted placeholder.
if [ -f "$marker" ] && [ -d "$client" ] && [ ! -L "$client" ]; then
    /bin/chmod -a "$acl" "$client" 2>/dev/null || true
    /bin/chmod 755 "$client"
fi
if [ -e "$client" ]; then /bin/rm -rf -- "$client" || failed=1; fi
if [ ! -e "$client" ]; then
    /bin/mkdir "$client" || failed=1
fi
if [ -d "$client" ] && [ ! -L "$client" ]; then
    /usr/bin/touch "$marker" || failed=1
    /usr/sbin/chown root:wheel "$client" || failed=1
    /bin/chmod 000 "$client" || failed=1
    /bin/chmod -a "$acl" "$client" 2>/dev/null || true
    if ! /bin/chmod +a "$acl" "$client"; then
        echo 'Không thiết lập được ACL; chưa thể chặn việc ghi vào thư mục.' >&2
        failed=1
    fi
else
    echo 'Không tạo được thư mục chặn.' >&2
    failed=1
fi
[ "$failed" -eq 0 ] || { echo 'Có bước thất bại; kiểm tra thông báo.' >&2; exit 1; }
echo 'LƯU Ý: Chặn thư mục AGS có thể gây lỗi cài đặt/cập nhật Creative Cloud (bao gồm lỗi 11). Dùng undo để gỡ chặn khi cần.'
echo 'Đã xử lý. Đang kiểm tra trạng thái hiện tại:'
/bin/bash "$0" status
echo 'Sau khi khởi động lại, chạy lại script với tham số status để kiểm tra.'
