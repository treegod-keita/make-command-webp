#!/bin/bash
# PNG → WebP 変換スクリプト
# cwebp で PNG を WebP に変換する
#
# Usage:
#   npm run webp           # 差分のみ変換（.webp が存在し PNG より新しければスキップ）
#   npm run webp -- --force # 全ファイルを再変換

set -euo pipefail

# 依存コマンドチェック
if ! command -v cwebp &>/dev/null; then
    echo "エラー: cwebp がインストールされていません。" >&2
    echo "  apt install webp  または  brew install webp  でインストールしてください。" >&2
    exit 1
fi

IMG_DIR="src/assets/images"
FORCE=false

for arg in "$@"; do
    case "$arg" in
    --force|-f) FORCE=true ;;
    esac
done

if "$FORCE"; then
    echo "=== モード: 全ファイル再変換 (--force) ==="
else
    echo "=== モード: 差分変換（新規・更新のみ） ==="
fi

echo ""
png_size=$(find "$IMG_DIR" -name "*.png" -exec wc -c {} + 2>/dev/null | awk 'END{print $1}')

find "$IMG_DIR" -name "*.png" | while read -r file; do
output="${file%.png}.webp"
if ! "$FORCE" && [ -f "$output" ] && [ "$output" -nt "$file" ]; then
    continue
fi
if cwebp -q 80 "$file" -o "$output" 2>/dev/null; then
    echo "  $file → $(basename "$output")"
else
    echo "  失敗: $file" >&2
fi
done

count=$(find "$IMG_DIR" -name "*.webp" | wc -l)
echo ""
echo "=== 完了: ${count} 個の WebP ファイル ==="

webp_size=$(find "$IMG_DIR" -name "*.webp" -exec wc -c {} + 2>/dev/null | awk 'END{print $1}')
awk -v png="${png_size:-0}" -v webp="${webp_size:-0}" 'BEGIN {
    if (png > 0) {
        printf "\nPNG:  %.2fMB\n", png / 1048576
        printf "WebP: %.2fMB (%.0f%% 削減)\n", webp / 1048576, (1 - webp / png) * 100
    } else {
        print "\n対象の PNG ファイルがありません"
    }
}'
