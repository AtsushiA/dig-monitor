#!/bin/bash

# dig-monitor.sh - DNS変更監視スクリプト
# 使用方法: ./dig-monitor.sh <domain> [record_type] [interval_seconds]
# 例: ./dig-monitor.sh example.com A 60

set -euo pipefail

# 引数チェック
if [ $# -lt 1 ]; then
    echo "使用方法: $0 <domain> [record_type] [interval_seconds]"
    echo "例: $0 example.com A 60"
    echo ""
    echo "  domain          : 監視するドメイン名"
    echo "  record_type     : DNSレコードタイプ (デフォルト: A)"
    echo "  interval_seconds: 監視間隔（秒） (デフォルト: 60)"
    exit 1
fi

DOMAIN="$1"
RECORD_TYPE="${2:-A}"
INTERVAL="${3:-60}"

# 一時ファイルの保存先
TEMP_DIR="${HOME}/.dig-monitor"
mkdir -p "$TEMP_DIR"
LAST_RESULT_FILE="${TEMP_DIR}/${DOMAIN}_${RECORD_TYPE}.last"

# macOS通知を送信する関数
send_notification() {
    local title="$1"
    local message="$2"
    osascript -e "display notification \"$message\" with title \"$title\" sound name \"Glass\""
}

# dig結果を取得して正規化する関数
get_dig_result() {
    # ANSWERセクションのみを抽出し、TTLなどの変動する部分を除外
    dig +short "$DOMAIN" "$RECORD_TYPE" | sort
}

# 初回実行
echo "監視開始: $DOMAIN ($RECORD_TYPE レコード) - 監視間隔: ${INTERVAL}秒"
echo "Ctrl+C で終了します"
echo ""

CURRENT_RESULT=$(get_dig_result)

if [ -f "$LAST_RESULT_FILE" ]; then
    LAST_RESULT=$(cat "$LAST_RESULT_FILE")
    echo "前回の結果を読み込みました"
else
    echo "初回実行です。現在の状態を保存します。"
    LAST_RESULT=""
fi

echo "現在のDNS情報:"
echo "$CURRENT_RESULT"
echo ""

# 初回は現在の結果を保存
echo "$CURRENT_RESULT" > "$LAST_RESULT_FILE"

# 初回の通知
send_notification "DNS監視開始" "監視対象: ${DOMAIN} (${RECORD_TYPE})"

# メインループ
while true; do
    sleep "$INTERVAL"

    CURRENT_RESULT=$(get_dig_result)
    LAST_RESULT=$(cat "$LAST_RESULT_FILE")

    if [ "$CURRENT_RESULT" != "$LAST_RESULT" ]; then
        TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
        echo "[$TIMESTAMP] DNS変更を検出しました!"
        echo ""
        echo "【変更前】"
        echo "$LAST_RESULT"
        echo ""
        echo "【変更後】"
        echo "$CURRENT_RESULT"
        echo ""

        # 通知を送信
        send_notification "DNS変更検出: $DOMAIN" "${RECORD_TYPE}レコードが変更されました"

        # 新しい結果を保存
        echo "$CURRENT_RESULT" > "$LAST_RESULT_FILE"
    else
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] 変更なし"
    fi
done
