#!/usr/bin/env bash
# Cross-platform launcher: macOS Terminal or Windows Git Bash.
set -euo pipefail
revision='976e99b'
base="https://raw.githubusercontent.com/fast4gvpn/Adobe-Genuine-Manager/$revision"
system=$(uname -s)
case "$system" in
    Darwin) name='remove-adobe-genuine-macos.sh'; expected='97b466f18a26b12b1f7669d223429171e0334f430e4c283ad63860f72c193dc0' ;;
    MINGW*|MSYS*) name='Adobe-Genuine-Manager-Windows.ps1'; expected='7102d1f97a8d912c5fc55a59d0a5e4a7724aef58f220efb6432d6ca30fed24fe' ;;
    *) echo "Hệ điều hành không hỗ trợ: $system. Trên Windows hãy dùng Git Bash." >&2; exit 1 ;;
esac
command -v curl >/dev/null || { echo 'Cần cài curl.' >&2; exit 1; }
tmpdir=$(mktemp -d "${TMPDIR:-/tmp}/agm-launcher.XXXXXXXX")
trap 'rm -rf "$tmpdir"' EXIT
script="$tmpdir/$name"
curl -fLsS --connect-timeout 20 "$base/$name" -o "$script"
if command -v shasum >/dev/null; then
    actual=$(shasum -a 256 "$script" | awk '{print $1}')
elif command -v sha256sum >/dev/null; then
    actual=$(sha256sum "$script" | awk '{print $1}')
else
    echo 'Không tìm thấy công cụ kiểm tra SHA-256.' >&2; exit 1
fi
[ "$actual" = "$expected" ] || { echo 'Script tải về không khớp SHA-256; đã dừng.' >&2; exit 1; }
case "$system" in
    Darwin) /bin/bash "$script" "$@" ;;
    *)
        command -v cygpath >/dev/null && command -v powershell.exe >/dev/null || { echo 'Cần Git Bash và Windows PowerShell.' >&2; exit 1; }
        winpath=$(cygpath -w "$script")
        if [ -t 0 ] && command -v winpty >/dev/null; then
            winpty powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$winpath" "$@"
        else
            powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$winpath" "$@"
        fi
        ;;
esac
