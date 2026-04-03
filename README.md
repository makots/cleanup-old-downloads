# Downloadsフォルダの古いファイルをゴミ箱に入れる

## インストール方法

```
# 1. コンパイルしてバイナリを配置
swiftc -O -o /usr/local/bin/cleanup-old-downloads cleanup-old-downloads.swift

# 2. 動作確認
/usr/local/bin/cleanup-old-downloads
log show --predicate 'subsystem == "com.makots.cleanup-downloads"' --last 5m

# 3. plist を配置して登録（既に登録済みなら先にアンロード）
launchctl unload ~/Library/LaunchAgents/com.makots.cleanup-downloads.plist 2>/dev/null
cp ~/Makoto/com.makots.cleanup-downloads.plist ~/Library/LaunchAgents/
launchctl load ~/Library/LaunchAgents/com.makots.cleanup-downloads.plist
```

## ログの確認方法

```
# 直近1日
log show --predicate 'subsystem == "com.makots.cleanup-downloads"' --last 1d

# 期間指定
log show --predicate 'subsystem == "com.makots.cleanup-downloads"' --start "2026-04-01" --end "2026-04-04"
```