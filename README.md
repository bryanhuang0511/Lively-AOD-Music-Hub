# Lively AOD Music Hub

[English](README.md) | [中文 (繁體)](README_zh.md)

Pure `#000000` OLED Always-On-Display (AOD) audio-reactive Lively Wallpaper music player (`v1.1.0`) combining a WebGL2 instanced starfield, an analytical SDF chroma aura capsule, and a multi-source synced lyrics engine driven by Windows WASAPI 128-bin audio and GSMTC metadata.

---

## Visual Preview

![Lively AOD Music Hub](assets/preview.png)

---

## File List and Component Roles

| Path | Role | Core Responsibility |
| :--- | :--- | :--- |
| [`LivelyInfo.json`](LivelyInfo.json) | Lively Manifest | Wallpaper metadata, preview thumbnail path, and `--audio --system-nowplaying` flags (`1.1.0.0`). |
| [`index.html`](index.html) | Main Entrypoint | Hosts the `#000000` starfield canvas, obsidian glass capsule, and lyrics viewport. |
| [`js/`](js/) | Core Runtime Modules | ES modules for `audio_listener.js`, `playback_session.js`, `starfield_engine.js`, `aura_beam.js`, `lyrics_engine.js`, and `app.js`. |
| [`css/style.css`](css/style.css) | Stylesheet | Obsidian glass surfaces, GPU compositing hints, viewport-culled lyric rows, and standby rules. |
| [`tools/`](tools/) | Companion Sync Tools | Chromium MV3 extension ([`browser_sync_extension/`](tools/browser_sync_extension), `1.1.0`) and optional Windows GSMTC HTTP bridge ([`timeline_bridge.ps1`](tools/timeline_bridge.ps1)). |
| [`assets/`](assets/) | Media Assets | Preview thumbnail (`preview.png`) and offline sample lyrics (`demo_lyrics.lrc`). |
| [`tests/`](tests/) | Automated Verification | Unit tests (`test_lyrics.js`, `test_rendering.js`, `test_session.js`) and headless Edge WebGL2/CPU benchmark (`run_perf_test.js`, `benchmark.html`). |
| [`docs/`](docs/) | Engineering Documentation | System architecture notes ([`ARCHITECTURE.md`](docs/ARCHITECTURE.md)) and domain glossary ([`DOMAIN_GLOSSARY.md`](docs/DOMAIN_GLOSSARY.md)). |
| [`build.ps1`](build.ps1) | Release Packager | Packages and audits `Lively_AOD_Music_Hub_v1.1.0.zip` into `releases/`. |
| [`verify_build.ps1`](verify_build.ps1) | Verification Runner | Validates manifests, runs unit tests, Edge WebGL2/CPU benchmark, and audits the packaged `.zip` archive. |

---

## Architecture and Features

- **WebGL2 GPU Render Pipeline**:
  - `StarfieldEngine`: Single-draw-call `drawArraysInstanced` particle renderer (`Float32Array` SOA buffers, optical standby cross-sparkle, bass-reactive warp streaks, `dt * 60` frame-rate independence, and zero-gradient Canvas 2D fallback).
  - `AuraBeamEngine`: Fragment-shader analytical Stadium Capsule SDF with a pre-baked `256x2` RGBA8 Chroma LUT texture, 3-layer bloom, and `30ms` / `330ms` attack/decay DSP velocity modulation.
- **Viewport Lyrics Culling and Standby Power Saving**:
  - Renders only `[activeIndex - 2, activeIndex + 2]` visible lyric rows, pauses glass sheen CSS animations after `30s` of silence (`standby`), and scales frame pacing on idle.
- **Multi-Source Synced Lyrics (`LyricsEngine`)**:
  - Parallel queries across 5 `LyricsPlus` mirrors, `BetterLyrics` TTML, and `LRCLIB`, with unified candidate scoring, OpenCC Traditional Chinese conversion, and `aod_lrc_v3_` local cache.
- **Zero-Width GSMTC Fast-Forward Tunnel (`tools/browser_sync_extension`)**:
  - Optional Chromium MV3 content script encoding seek/play/pause state into MediaSession `artist` metadata for timeline synchronization in Lively Wallpaper.

---

## Installation and Usage

1. Download `Lively_AOD_Music_Hub_v1.1.0.zip` from [GitHub Releases](https://github.com/bryanhuang0511/Lively-AOD-Music-Hub/releases).
2. Open [Lively Wallpaper](https://rocksdanister.github.io/lively/) and drag the `.zip` file directly into the Lively window to import and apply.
3. *(Optional)* To sync browser seek timestamps from YouTube Music, YouTube, or Spotify Web, open `chrome://extensions` or `edge://extensions`, enable Developer Mode, and load [`tools/browser_sync_extension`](tools/browser_sync_extension).

### Lively Wallpaper Recommended Settings

- **Pause on fullscreen apps**: In Lively **Settings -> Performance**, enable pausing when other applications run fullscreen to release GPU/CPU resources during games or fullscreen video playback.
- **Disable mouse input forwarding**: Because this wallpaper is display-only, disable mouse forwarding (`MouseInputMovAlways` / `InputForward`) under Lively **Settings -> Input** to avoid unnecessary background WebView2 IPC wakeups.
- **Audio capture scope (`AudioOnlyOnDesktop`)**: Enable if you want WASAPI spectrum processing to run only while the desktop is visible.
- **Dual-GPU laptops**: Adjust the preferred GPU for `Lively.Player.WebView2.exe` and `msedgewebview2.exe` in Windows **Settings -> System -> Display -> Graphics** according to battery vs. plugged-in needs to avoid cross-GPU framebuffer copies.

---

## Development and Verification

Prerequisites: Node.js, PowerShell, and Microsoft Edge (used by headless WebGL2 verification scripts).

```powershell
# 1. Build a clean release ZIP archive into releases/
.\build.ps1 -PackageZip

# 2. Validate manifests, run unit tests, WebGL2 benchmark, and audit the ZIP
.\verify_build.ps1
```

---

## Related Project

- [Lively-OLED-Audio-Stages](https://github.com/bryanhuang0511/Lively-OLED-Audio-Stages) — Five standalone `#000000` OLED audio-reactive stages extracted from this repository (`ILLIT :II:+`, `BABYMONSTER BM`, `BABYMONSTER Full`, `Rainbow Lattice`, and the `CHOOM` scripted special edition).

---

## License

Released under the [MIT License](LICENSE).
