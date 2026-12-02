# OnlyJump 開發指示

## Mac mini 磁碟規則

每次開始本機 shell 工作前，先確認 Ext 已掛載，再設定暫存：

```sh
if ! /sbin/mount | /usr/bin/grep -Fq ' on /Volumes/Ext (' || [ ! -d /Volumes/Ext ]; then
  printf '%s\n' 'Ext 未掛載，請先接回外置碟。' >&2
  exit 72
fi
export TMPDIR=/Volumes/Ext/agent-tmp/OnlyJump/tmp && mkdir -p "$TMPDIR" || exit 73
```

- Ext 未掛載或暫存目錄建立失敗時，停止本機工作並通知 Penny。
- 開大工前執行 `python3 -c "import shutil;u=shutil.disk_usage('/');print(round(u.used/u.total*100,1),'%')"`。內置碟用量達 85% 時，先清理已確認可刪嘅項目，或者將工作放 Ext。
- 預計超過 100 MB 嘅暫存或一整批輸出放 `/Volumes/Ext/agent-tmp/OnlyJump/<批次名>/`，包括 Godot export、模型或壓縮包、瀏覽器 profile、測試副本同影片中間檔。外置 `TMPDIR` 只會影響尊重該變數嘅工具。現有 Godot Web export 指令寫入 `build/web`，要用 Ext 上嘅工作副本執行或先明確將 build 輸出導向該批次。
- 需要 uv 或 Hugging Face 時，分別用 `UV_CACHE_DIR=/Volumes/Ext/agent-tmp/cache/uv` 同 `HF_HOME=/Volumes/Ext/agent-tmp/cache/huggingface`，避開內置碟嘅系統暫存與快取。
- 驗收完成就刪除該批暫存，下載嘅 `.tar.bz2` 解壓成功後刪除。系統每日 04:30 和 16:30 搬走符合門檻嘅舊暫存（超過 48 小時冇改兼大過 200 MB）。要長期保留嘅工具、原始檔同交付物放持久位置。
- 清理時只處理已確認屬於 OnlyJump 嘅暫存。搬遷前用 `lsof +D` 確認無程序使用，然後 `rsync -a` 複製。核對兩邊檔案數及 `rsync -an --out-format='%n'` 後先刪原本，再按需要保留舊路徑 symlink。身份未明同其他工具或項目嘅資料交由 Penny 確認。
