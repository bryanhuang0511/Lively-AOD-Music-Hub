# Lively AOD Music Hub

[English](README.md) | [中文 (繁體)](README_zh.md)

純黑 `#000000` OLED Always-On-Display（AOD）即時音訊 Lively Wallpaper 音樂視覺播放器（`v1.1.0`），結合 WebGL2 實例化星空、解析膠囊 SDF 虹彩光弧與多來源同步歌詞引擎，透過 Windows WASAPI 128 頻段音訊與 GSMTC 媒體中繼資料驅動。

---

## 視覺預覽

![Lively AOD Music Hub](assets/preview.png)

---

## 檔案清單與模組職責

| 路徑 | 角色 | 核心職責 |
| :--- | :--- | :--- |
| [`LivelyInfo.json`](LivelyInfo.json) | AOD 主程式資訊檔 | 桌布詮釋資料、預覽縮圖路徑與 `--audio --system-nowplaying` 執行參數（`1.1.0.0`）。 |
| [`index.html`](index.html) | AOD 主程式入口 | 承載 `#000000` 星空畫布、黑曜石玻璃膠囊與歌詞視埠容器。 |
| [`js/`](js/) | AOD 核心前端模組 | ES 模組拆分：`audio_listener.js`、`playback_session.js`、`starfield_engine.js`、`aura_beam.js`、`lyrics_engine.js` 與 `app.js`。 |
| [`css/style.css`](css/style.css) | AOD 視覺樣式表 | 深色玻璃圖層、GPU 合成提示、視埠剔除景深歌詞列與待機休眠規則。 |
| [`tools/`](tools/) | 輔助同步工具 | Chromium MV3 擴充功能（[`browser_sync_extension/`](tools/browser_sync_extension)，`1.1.0`）與選用 Windows GSMTC HTTP 橋接腳本（[`timeline_bridge.ps1`](tools/timeline_bridge.ps1)）。 |
| [`assets/`](assets/) | AOD 靜態資源 | 預覽縮圖（`preview.png`）與離線測試範例歌詞（`demo_lyrics.lrc`）。 |
| [`tests/`](tests/) | 自動化驗證測試 | 單元測試（`test_lyrics.js`、`test_rendering.js`、`test_session.js`）與無頭 Edge WebGL2／CPU 效能基準（`run_perf_test.js`、`benchmark.html`）。 |
| [`docs/`](docs/) | 工程技術文件 | 系統架構推導（[`ARCHITECTURE.md`](docs/ARCHITECTURE.md)）與領域術語表（[`DOMAIN_GLOSSARY.md`](docs/DOMAIN_GLOSSARY.md)）。 |
| [`build.ps1`](build.ps1) | 發布打包腳本 | 隔離建置並稽核 `Lively_AOD_Music_Hub_v1.1.0.zip` 至 `releases/`。 |
| [`verify_build.ps1`](verify_build.ps1) | 自動驗收腳本 | 檢查版本清單、執行單元測試與 Edge WebGL2／CPU 效能基準，並稽核 `.zip` 完整性。 |

---

## 系統架構與功能規格

- **WebGL2 GPU 渲染管線**：
  - `StarfieldEngine`：單次 `drawArraysInstanced` 粒子繪製器（`Float32Array` SOA 緩衝區、待機光學十字星芒、低音曲速曳尾、`dt * 60` 幀率獨立性與零漸層 Canvas 2D 備援）。
  - `AuraBeamEngine`：片段著色器解析膠囊 SDF，搭配預烘焙 `256x2` RGBA8 虹彩 LUT 紋理、三層光暈與 `30ms`／`330ms` Attack/Decay DSP 流速調變。
- **視埠歌詞剔除與待機省電**：
  - 僅渲染 `[activeIndex - 2, activeIndex + 2]` 可見歌詞列；靜音達 `30s` 自動進入 `standby` 休眠，暫停玻璃掃光 CSS 動畫並降低幀率。
- **多來源同步歌詞 (`LyricsEngine`)**：
  - 平行查詢 5 組 `LyricsPlus` 鏡像、`BetterLyrics` TTML 與 `LRCLIB`，搭配統一評分升級、OpenCC 臺灣正體中文轉換與 `aod_lrc_v3_` 本機快取。
- **零寬字元 GSMTC 快轉同步通道 (`tools/browser_sync_extension`)**：
  - 選用 Chromium MV3 內容腳本，將快轉與播放／暫停狀態編碼為不可見零寬字元寫入 MediaSession `artist` 欄位，供 Lively Wallpaper 即時讀取。

---

## 安裝與使用方式

1. 至 [GitHub Releases](https://github.com/bryanhuang0511/Lively-AOD-Music-Hub/releases) 下載 `Lively_AOD_Music_Hub_v1.1.0.zip`。
2. 開啟 [Lively Wallpaper](https://rocksdanister.github.io/lively/)，將 `.zip` 直接拖曳進 Lively 視窗即可匯入並套用。
3. *（選用）* 若需同步 YouTube Music、YouTube 或 Spotify 網頁版快轉時間軸，請於 `chrome://extensions` 或 `edge://extensions` 開啟「開發人員模式」並載入 [`tools/browser_sync_extension`](tools/browser_sync_extension)。

### Lively Wallpaper 效能與系統設定建議

- **全螢幕應用程式暫停**：於 Lively **設定 ➔ 效能** 開啟「其他應用程式全螢幕時：暫停」，在遊戲或全螢幕觀看影片時完全釋放算力。
- **關閉滑鼠輸入轉發**：本桌布為純顯示模式，建議於 Lively **設定 ➔ 輸入** 關閉滑鼠互動轉發，避免背景 `Lively.Player.WebView2` 產生不必要的 IPC 喚醒。
- **僅在桌面時擷取音訊（`AudioOnlyOnDesktop`）**：視需求開啟，可在非桌面前景時進一步降低後台 CPU 占用。
- **雙顯示卡筆電**：可於 Windows **設定 ➔ 系統 ➔ 顯示器 ➔ 圖形** 依插電或電池需求指定 `Lively.Player.WebView2.exe` 與 `msedgewebview2.exe` 的偏好顯示卡，避免跨 GPU 複製幀緩衝延遲。

---

## 開發建置與自動化驗證

環境需求：Node.js、PowerShell 與 Microsoft Edge（供無頭 WebGL2 驗證腳本使用）。

```powershell
# 1. 於 releases/ 產出乾淨的 Lively Wallpaper 發布 ZIP
.\build.ps1 -PackageZip

# 2. 驗證版本清單、執行單元測試、WebGL2 效能基準與 ZIP 完整性稽核
.\verify_build.ps1
```

---

## 關聯專案

- [Lively-OLED-Audio-Stages](https://github.com/bryanhuang0511/Lively-OLED-Audio-Stages) — 自本專案拆分獨立之 5 款 `#000000` OLED 即時音訊舞台（`ILLIT :II:+`、`BABYMONSTER BM`、`BABYMONSTER Full`、`Rainbow Lattice` 與〈CHOOM〉單曲特製版）。

---

## 授權條款

本專案採用 [MIT License](LICENSE) 授權。
