#!/usr/bin/env bash
# Cross-platform launcher: macOS Terminal or Windows Git Bash.
set -euo pipefail
revision='53ccfc2'
base="https://raw.githubusercontent.com/fast4gvpn/Adobe-Genuine-Manager/$revision"
system=$(uname -s)
case "$system" in
    Darwin) name='remove-adobe-genuine-macos.sh'; expected='5734023cefdd50f6219f1bcd3af331f8a780722b320fd645bc226d2d6d0bcc5b' ;;
    MINGW*|MSYS*) name='Adobe-Genuine-Manager-Windows.ps1'; expected='80e43e03935287125388f652dba1f63957f21d07f2b9499243443f41a3f8ce14' ;;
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
