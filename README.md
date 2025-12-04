# dig-checker

DNS レコードの変更を監視して通知するシェルスクリプト

## 概要

`dig-checker` は、指定したドメインの DNS レコードを定期的に監視し、変更があった場合に macOS 通知センターで通知するツールです。DNS の切り替え作業時の確認や、予期しない DNS 変更の検出に便利です。

## 必要な環境

- macOS（通知機能に `osascript` を使用）
- `dig` コマンド（通常 macOS にプリインストール済み）

## インストール

```bash
git clone <repository-url>
cd dig-checker
chmod +x dig-monitor.sh
```

## 使用方法

### 基本的な使い方

```bash
./dig-monitor.sh <domain> [record_type] [interval_seconds]
```

### パラメータ

- `domain` (必須): 監視するドメイン名
- `record_type` (オプション): DNS レコードタイプ（デフォルト: `A`）
- `interval_seconds` (オプション): 監視間隔（秒）（デフォルト: `60`）

### 実行例

```bash
# example.com の A レコードを 60 秒ごとに監視
./dig-monitor.sh example.com

# example.com の AAAA レコードを監視
./dig-monitor.sh example.com AAAA

# example.com の MX レコードを 30 秒ごとに監視
./dig-monitor.sh example.com MX 30

# NS レコードを 5 分（300 秒）ごとに監視
./dig-monitor.sh example.com NS 300
```

## 機能

- **定期監視**: 指定した間隔で DNS レコードを自動チェック
- **変更検出**: DNS 情報に変更があった場合に即座に検出
- **通知**: macOS 通知センターに変更を通知（通知音付き）
- **履歴管理**: 前回の結果を保存し、変更前後の比較を表示
- **複数レコードタイプ対応**: A, AAAA, MX, TXT, CNAME, NS など各種レコードタイプに対応

## 通知について

変更が検出されると、以下の情報が表示されます：

- **macOS 通知センター**: 「DNS 変更検出: <ドメイン名>」という通知
- **ターミナル出力**: 変更前後の DNS レコード内容の詳細

## データの保存場所

監視結果は `~/.dig-monitor/` ディレクトリに保存されます：

```
~/.dig-monitor/
  └── <domain>_<record_type>.last
```

例: `example.com` の `A` レコードを監視している場合は `~/.dig-monitor/example.com_A.last`

## 停止方法

監視を停止するには、ターミナルで `Ctrl+C` を押してください。

## 使用例シナリオ

### DNS 切り替え作業の確認

```bash
# DNS を切り替える前に監視を開始
./dig-monitor.sh mysite.com A 10

# 別のターミナルで DNS レコードを変更
# → 変更が反映されると通知が届く
```

### 複数のレコードを同時に監視

```bash
# ターミナル 1: A レコードを監視
./dig-monitor.sh example.com A 60

# ターミナル 2: MX レコードを監視
./dig-monitor.sh example.com MX 60

# ターミナル 3: NS レコードを監視
./dig-monitor.sh example.com NS 300
```

## トラブルシューティング

### 通知が表示されない

- macOS のシステム環境設定で、ターミナル（または使用しているターミナルアプリ）の通知が許可されているか確認してください
- 通知センターの設定: システム環境設定 > 通知 > ターミナル

### dig コマンドが見つからない

```bash
# dig がインストールされているか確認
which dig

# インストールされていない場合は bind をインストール
brew install bind
```

## ライセンス

MIT License

## 作者

Created with Claude Code
