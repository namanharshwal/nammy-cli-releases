<div align="center">

<img src="logo.png" alt="nammy-cli — Robotics Cyber Arm CLI" width="260"/>

# nammy-cli

**The autonomous terminal agent that listens, designs, automates, verifies, and ships.**

Speak or type an outcome in plain language — `nammy-cli` routes to the best live model,
runs zero-latency OS and live CAD actions, drives desktop apps in the background without
stealing your mouse, verifies its own work, and delivers. Across every OS and chip you own.

[![Release](https://img.shields.io/badge/release-v2.6.1-6C63FF.svg)](https://github.com/namanharshwal/nammy-cli-releases/releases/latest)
[![Version](https://img.shields.io/badge/version-2.6.1-6C63FF.svg)](https://github.com/namanharshwal/nammy-cli-releases)
[![License](https://img.shields.io/badge/license-Commercial-red.svg)](LICENSE)
[![Node](https://img.shields.io/badge/node-18%2B-339933.svg)](https://nodejs.org/)
[![Platforms](https://img.shields.io/badge/Win%20%7C%20macOS%20%7C%20Linux%20%7C%20Pi%20%7C%20Jetson-blue.svg)](#-verified-platforms--per-os-guide)

[Quick Install](#-quick-install-10-seconds) · [Per-OS Guide](#-verified-platforms--per-os-guide) · [Live Demos](#-real-live-demos--cad-cae-unreal-engine-gaming--web-ui) · [Voice & Desktop](#-unified-nammy--hands-free-voice-floating-orb--desktop-control) · [Connect a Model](#-connect-a-model) · [Commands](#-command-reference) · [IDE / MCP](#-connect-to-vs-code-cursor-windsurf-claude-cline-roo-continue-zed-antigravity-opencode-amazon-q-jetbrains--neovim) · [FAQ](#-troubleshooting--faq) · [Security](SECURITY.md)

</div>

### ⚡ Quick Install (10 Seconds)

**Windows (PowerShell):**
```powershell
irm https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.ps1 | iex
```

**macOS / Linux / Raspberry Pi / NVIDIA Jetson:**
```bash
# Full install (core + /nammy neural voice)
curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash

# Tiny core-only install (~1.1 MB download / ~4 MB disk, ~3s)
curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash -s -- --core
```

**Storage Required** *(printed automatically with free-disk check before downloading — add `--dry-run` or `NAMMY_DRY_RUN=1` to preview)*:

| Component | Download | Disk Space | Notes |
|---|---|---|---|
| `nammy-cli` core | `~1.1 MB` | **`~3.6 MB`** | Pure JS, zero `node_modules` |
| Node.js 22 LTS | `~30–38 MB` | `~95–236 MB` | Only if Node 18+ missing |
| `/nammy` voice (`faster-whisper` + `edge-tts`) | `~128 MB` | `~450 MB` | Optional (`--core` / `NAMMY_SKIP_VOICE=1` skips) |
| `ffmpeg` + `ffplay` | `~75–90 MB` | `~200–280 MB` | Only if missing and voice enabled |
| Whisper STT model cache | `~75–150 MB` | `~75–150 MB` | On-demand on first `/nammy` listen (not during install) |
| Windows CAD Python deps (`pywin32`/`pillow`/`numpy`) | `~25 MB` | `~90 MB` | Windows only (`NAMMY_SKIP_CAD=1` skips) |
| Local AI video engine (`video-env`) | — | `~5 GB` | Optional on-demand, **not** installed by default |

**Update or Uninstall anytime:** `nammy-cli update` (direct SHA-256 self-update) · `nammy-cli uninstall --dry-run` (preview) · `nammy-cli uninstall` (keeps `~/.nammy-cli` chats/config) · `nammy-cli uninstall --purge` (removes config/voice-env too).

> **What's New in `v2.6.1` (Connect ANY API Key + Base URL in Settings & Issue #11 BlackArch/Linux PATH Fix):** Added **Settings → Connect API key & base URL** (and `/settings connect`, `/settings providers`, `/settings remove`, plus `/model`) with **15 presets** (incl. **AIMLAPI** `https://api.aimlapi.com/v1` / `alibaba/qwen3.7-max`, OpenRouter, Groq, DeepSeek, OpenAI, Together, Fireworks, Cerebras, Mistral, xAI, Claude, Gemini, Ollama, LM Studio), **one-paste `curl` snippet parser**, masked key input (`••••`), live `/models` browser, real test ping, and DPAPI/`0600` encrypted storage · Fixed **Issue #11** (`bash: nammy: command not found` on BlackArch/Arch Linux): updates `.bash_profile` + `fish` + links `/usr/local/bin` when sudo is cached, and prints an explicit `export PATH="$HOME/.local/bin:$PATH"` banner when needed · Includes all **`v2.6.0`** single Microsoft Neural voice (`en-US-BrianMultilingualNeural`), Wayland parity, `nammy-cli uninstall`, and **`v2.5.8`** upgrades.

> **Distribution & Privacy:** Prebuilt, minified archives with published `SHA256SUMS.txt` (source repo is private). API keys stay strictly local (**Windows DPAPI** / POSIX `0600`). Zero telemetry.

### 🎥 Real Live Demos — CAD, CAE, Unreal Engine Gaming & Web UI

| ANSYS Discovery 2024 R1 Drone Airflow CFD | Live Crew UI/UX Web Build (Light + Dark Mode) |
| :---: | :---: |
| <a href="assets/ansys-drone-cfd-demo.jpg"><img src="assets/ansys-drone-cfd-demo.gif" alt="Real ANSYS Discovery 2024 R1 drone airflow CFD simulation driven alongside nammy-cli terminal" width="100%"/></a> | <a href="assets/web-ui-demo.jpg"><img src="assets/web-ui-demo.gif" alt="Apple-style animated grocery storefront built live by nammy-cli UI/UX Designer crew" width="100%"/></a> |
| <sub>Real unedited capture: drone CFD airflow + <code>nammy-cli</code> CAD/CAE terminal. Click for full-res.</sub> | <sub>Real unedited capture: <code>LIVE CREW</code> bot building animated e-commerce UI (light & dark). Click for full-res.</sub> |

| Siemens NX 2007 — 6-Axis Robotic Arm CAD | SOLIDWORKS 2024 — Car Mechanical Parts | Unreal Engine 5.3 — 3D Kingdom World |
| :---: | :---: | :---: |
| <a href="assets/nx-robot-arm-demo.jpg"><img src="assets/nx-robot-arm-demo.gif" alt="Real Siemens NX 2007 6-axis robotic arm assembly driven by nammy-cli LIVE CREW" width="100%"/></a> | <a href="assets/solidworks-car-parts-demo.jpg"><img src="assets/solidworks-car-parts-demo.gif" alt="Real SOLIDWORKS 2024 mechanical car parts modeled and opened by nammy-cli" width="100%"/></a> | <a href="assets/unreal-kingdom-demo.jpg"><img src="assets/unreal-kingdom-demo.gif" alt="Real Unreal Engine 5.3 KingdomWorld 3D game environment with PBR textures and golden-hour lighting built by nammy-cli" width="100%"/></a> |
| <sub>Real capture: 8-component NX assembly (<code>09_ASSEMBLY_FINAL.prt</code>, Parasolid verified) + <code>LIVE CREW</code>. Click for full-res.</sub> | <sub>Real capture: live SOLIDWORKS Premium 2024 multi-part car modeling (<code>2_Brake_Disc.SLDPRT</code> &amp; more). Click for full-res.</sub> | <sub>Real capture: UE5.3 <code>KingdomWorld</code> (19 PBR textures, golden-hour lighting, 989 actors). Click for full-res.</sub> |

---

## What is nammy-cli?

**`nammy-cli`** (`◈ ⟡ N a m m y - C L I ⟡ ◈`) is a full-spectrum **agentic terminal workbench**.
Describe an outcome by keyboard or open-mic voice — it plans, orchestrates **95 registered tools**,
**125 interactive slash commands**, **51 built-in skills** (plus **9 opt-in ecosystem packs** covering `ECC`, `superpowers`, `gsd-core`, CodeRabbit, AAS 3.9k+, Unity/Godot/Unreal/Blender/KiCad MCP, UI/UX Pro Max, Vercel, Google Stitch, Android, Expo, Flutter, Microsoft, Anthropic, Scientific — **5,181+ auto-skills** & **415 agents** with `8 ms` warm matching), **23 app scaffolds**, **16 document types**,
and an **elastic multi-agent swarm** covering software engineering, live **SOLIDWORKS / Siemens NX /
ANSYS / Abaqus** CAD & CAE, **Isaac Sim / MuJoCo / ROS 2** robotics, **background desktop automation**,
**neural voice interaction**, **CapCut/Canva-grade media editing**, **patent & IEEE/ACM research
orchestration**, and **enterprise DevOps** — verifying every result before reporting back.

```text
$ nammy "audit this project for hardcoded secrets and fix them"

  ● Planning… 3 steps identified
  ● Scanning source files… 2 findings
  ● Applying fix to src/config.js
  ● Verifying with tests… passing

  ✔ Done — 2 fixes applied. Nothing left in plain text.
```

No pipelines to configure. No plugins to hunt for. It just works.

---

## ◆ Why nammy-cli

| Pillar | What You Get Out of the Box |
|---|---|
| ◎ **Unified `/nammy` Voice + Desktop Agent** | Combines **Skydive + Freefall + NOCA** in one command: open-mic continuous listening (optional `--wake`), `ffmpeg` `afftdn -25dB` noise cancellation, `550ms` turn-taking, **hardware-tiered offline `faster-whisper`** (`tiny`/`base`/`small`) with `cpu_threads` & greedy live decoding (`beam=1`), **fast voice model switching**, **single-voice Microsoft Multilingual Neural TTS via warm `edge_tts_worker.py`** (`en-US-BrianMultilingualNeural`, zero dual-voice overlap, zero automatic robotic SAPI/pytts fallback), **60 FPS floating cosmic smoky starry logo orb across ALL OSes** (Windows `UpdateLayeredWindow`, Linux/RPi/Jetson `GTK3+Cairo` RGBA, macOS `PyQt`/`systemTransparent`), virtual-mic bypass, echo guard & live voice abort |
| ⚡ **Two-Tier Zero-LLM Fast-Intent Engine** | Executes crisp single-step OS queries (`time`, `date`, `battery`, `cpu`/`ram`/`disk space`, `uptime`, `os version`, `running apps`, `screenshot`, `cad status`), **instant PDF/video intents** (`create a test pdf`, `open the pdf`/`documentation`, `animate <scene>`), **media & window controls** (`volume up/down`, `mute`, `play/pause`, `next/prev`, PipeWire `wpctl`/PulseAudio `pactl`/ALSA `amixer`, `show desktop`, `open windows`, `switch to <app>`), folders/sites, safe math, cross-OS app open/close (`xdg-open`/`termux-open`), and live **SOLIDWORKS COM** ops in milliseconds |
| ◩ **Unified Multimodal (Image, Video & Audio)** | Drag/drop or paste local paths straight into normal chat! **Images** (`/image <path...>`, up to 8, auto vision routing), **Videos** (`/video <path> [prompt]`: `ffprobe` + scaled JPEG keyframes + offline `faster-whisper` audio transcript), and **Audio** (`/audio <path> [prompt]`: offline 90+ language timestamped transcript), plus `media` tool `analyze`/`transcribe` actions |
| ⬢ **13 FPS Futuristic Live Crew & Multitasking** | Always-on **non-overlapping Mission Control strip** right above the prompt box with **8-frame cyber emblems, dual-tone neon palettes, class badges** (`[SWM]`/`[AGT]`/`[BOT]`/`[DMN]`/`[TSK]`/`[DOT]`), scanning laser borders, and unique per-role pulse visualizers (`75ms` / ~13.3 FPS modern, `125ms` conhost). **Preemptive `Ctrl+M` / `Enter` live steering** redirects active tasks immediately without queueing! Run `/ops`, `/inspect <id>`, `/bg`, `/tasks`, `/army --bg`, and `/bots run ... --bg` concurrently |
| ▣ **Background Ghost Cursor & NOCA Runtime** | App-scoped (`bind-app`) virtual **Ghost Cursor** with Win32 UI Automation `ui-tree`, `PostMessage`/`BM_CLICK`/`CB_SETCURSEL` (including Delphi `TComboBox` `set-value`), and `PrintWindow` — **works in the background without stealing your mouse**. Blocks false `WM_CHAR` on Chromium/Firefox (routes web tasks to CDP `browser` instead). Backed by NOCA `obsId` TOCTOU freshness checks, prompt-injection scanning, Planner → Executor → Assessor DAG, hard GUI Safety Gate, takeover guard & redacted audit log |
| ◎ **Interactive CDP Browser & Multi-Engine Search** | Zero-dependency Chrome/Edge/Chromium/Brave **CDP automation** (`browser`): persistent clean profile (zero `"Who's using Chrome?"` picker!), single-window reuse, Shadow-DOM indexed **`navigate`**, **`snapshot`**, **`click`**, **`fill`/`type`** (React/Vue native-setter + `contenteditable`), **`press`**, **`select`**, **`scroll`**, **`wait`**, **`back`/`forward`/`reload`**, **`tabs`**, **`eval`**, **`screenshot`** (incl. `fullPage`), **`cookies`**, SPA auto-upgrade, password/payment Safety Gate + **3-engine resilient `websearch`** (DuckDuckGo HTML → Lite → Bing RSS) |
| ⬡ **Live SOLIDWORKS & CATIA V5 COM** | Unsaved in-memory **SOLIDWORKS** docs (`Part1` / `Assembly1`) via `cad exec`, `live-status` & `feature` (pre-loaded `sw_boilerplate` + `cad_math`, mm helpers, `list_sketches()`, `list_features()`, `edit_extrude_mm()`, `delete_feature()`, `undo()`, mates, renders, URDF) **plus** live **CATIA V5** COM bridge (`src/tools/catia_live.js`) |
| ⬢ **Universal CAD / CAE / EDA / 3D** | **Siemens NX 2007+ / Designcenter NX** (live GUI bridge w/ auto-reload, `save_part` safe overwrite, strict `script_validator`, `nx_mini_drone`, `nx_modern_cup`, lossless Parasolid `.x_t`), full **ANSYS v241** Workbench & multi-physics (`/ansys`: Discovery 2024 R1 GPU Explore `--run-script`, MAPDL, Fluent CFD/CHT/VOF, CFX, CFD-Post, Icepak, SystemCoupling FSI, optiSLang, Aqwa, Polyflow, ACP, Additive, Motion, FENSAP-ICE, TurboGrid, SIwave, Lumerical, EnSight, DPF), **SIMULIA Abaqus**, AutoCAD, Fusion 360, Inventor, Solid Edge, FreeCAD, Blender, OpenSCAD, KiCad, CATIA, Creo, Rhino, COMSOL, SALOME, Inkscape + pure-Python Mesh/2D |
| ▤ **Cross-OS App Discovery & Single-Window Reuse** | Native indexing on **Windows** (`Get-StartApps`, `.lnk`, `App Paths`, dynamic `ANSYS Inc`, `shell:AppsFolder`), **macOS** (`.app` bundles & Chrome PWAs), and **Linux** (Snap, Flatpak, AppImage, `.desktop`, `gtk-launch`). Enforces **strict single-window reuse** across `apps` AND `bash` (blocks duplicate GUI spawns on Win/macOS/Linux while still allowing `/export=`, `--export`, `--headless`, `--batch`, `--version`, `--help`) |
| ◈ **Smart 6-Domain Router, Hedge & Failover** | Always-on routing across **`vision`, `cad`, `coding`, `research`, `reasoning`, and `fast`** — 3-tier reliability sorting (skips dead `0/N` & flaky `<65%` endpoints), expires transient `500/502/503/504/529` in **2 min**, **fails over cleanly on socket drops** without poisoning cache, **speculative parallel hedge** (`8s` normal / `12s` heavy — races backup and aborts loser), `temp <= 0.30` accuracy cap, CAD/NX `.prt` copy guard + `PartLoadStatus` decoder + debug-churn stuck guard |
| ◇ **Unified Harness, Self-Skills & Goal Mode** | Discovers `NAMMY.md`, `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `DEEPSEEK.md`, `KIMI.md`, `ZCODE.md`, `.cursorrules` & `.github/copilot-instructions.md`; **always-on auto-activating skills** across **51 built-in** + Claude/Gemini/Codex/Cursor/plugin skills; **GitHub open-source search & self-skill authoring/import** (`skill search-repos \| search-online \| create \| import-url \| verify-repo \| safe-clone \| scan-path`); **storage-aware auto-setup** (`setup`: 28 engines incl. `clamav`, `winget`/`choco`/`brew`/`apt`/`dnf`/`pacman`/`apk`/`zypper`/`pkg` + PEP 668 safe, free-disk disclosure & consent); **real Windows Defender / ClamAV + static malware/hook scan + quarantine clone** |
| 🧠 **Adaptive Local RL & 3× `Ctrl+C`** | Background contextual-bandit learner (`/rl status \| train \| best`) improves local model selection and injects distilled failure lessons (never modifies remote LLM weights). `Ctrl+C` cancels the running task immediately on press 1 (including live voice abort) and exits cleanly on 3 consecutive presses |
| ⬢ **Elastic Infinity Army, Bots & Dots** | Wave-batched multi-agent **`/swarm`** & **`/army`** (`--agents N`, `--parallel P`) running 4-phase Architect → Build → Verify → Fix workflows, **16 built-in persistent specialist bots** (`/bots` / `/grokbot`) plus custom bots, and ambient goal-watching **`/dots`** |
| ⛭ **Robotics Sims & Edge SBCs** | **NVIDIA Isaac Sim**, Isaac Lab, **MuJoCo** (MJCF gen/validate), Gazebo, Webots, CoppeliaSim, RViz 2, Foxglove, PlotJuggler, MATLAB/Simulink, ROS 2 scaffolding, URDF/SDF validation, FK/IK/PID/torque math — built for **Raspberry Pi** and **NVIDIA Jetson** |
| ▶ **Media Studio (Video, Photo & Free Animate)** | Local FFmpeg + Pillow editing (`/media`, `/video`, `/photo`): trim, concat, 9:16 Reels/Shorts blur-pad, speed, color grading, titles, `.srt` subtitles, audio mastering (`-16 LUFS`), GIFs, slideshows, title-card MP4, **FREE offline procedural 2D animated MP4 + synthesized audio (`animate`: football, space, ocean, cinematic)**, photo edits + BYOK AI image/video generation (honestly notes `build.nvidia.com` hosts text model `minimaxai/minimax-m3.1-flash`, not MiniMax Hailuo/H3 video) |
| § **Document Studio, Real PDF & Research** | **16 doc types** (`/patent`, `/paper`, `/article`, `/doc`) with USPTO/EPO/PCT claim validator, IEEE/ACM/arXiv IMRaD validator, pure-JS `.docx`/`.tex`/`.bib`/`.html` **+ real cross-OS `.pdf` export** (headless Chrome/Edge/Chromium print-to-PDF + zero-dep pure-Node PDF 1.4 fallback, auto-emitted on every patent/paper/doc!) & **`/orchestrate`** parallel search across **arXiv, CrossRef, OpenAlex, PubMed** with live DOI verification |
| 🌐 **Full-Stack Web, Mobile & Desktop Scaffolds** | **23 built-in scaffolds**: `static-web`, `jquery-bootstrap`, `lamp-php`, `flask`, `django`, `express`, `fastapi`, `react`, `vue`, `sveltekit`, `nextjs`, `fullstack-ts`, `graphql-api`, `websocket-chat`, `pwa`, `react-native-expo`, `flutter`, `electron`, `tauri`, `node`, `python`, `rust`, `go` |
| ◈ **56 Themes, 21 Display Fonts, 13 FX & 14 Loaders** | Full-terminal truecolor themes (`/theme`, cleanly restored on exit), **21 Unicode display font presets** (`/font`, with raw live previews) + **14 OS TTF font recommendations**, **13 live terminal animations** (`/fx`: `stars`, `boot`, `matrix`, `radar`, `wave`, `pulse`, `dna`, `tunnel`, `cube`, `spectrum`, `neural`, `aurora`, `tour`), and **14 task-aware kinetic loaders** (`/loaders`) |
| ⌨ **Live `/` Palette, Prompt Coach & Productivity** | Zero-flicker `/` autocomplete with argument hints & work previews, real-time inline ghost text + Prompt Suggestions (`Tab` accept · `Alt+S` cycle · `→` accept ghost), `/suggest`, `/enhance`, **bracketed multi-line paste chips**, live steering dock while busy, `/canvas`, `/deep-research`, `/preset`, `/calc` (safe zero-`eval` sci-calc & unit converter), `/notes`, `/bookmark`, `/focus` (`/pomodoro`), `/timer`, `/sysmon` |
| ⇄ **Connect to ANY IDE / AI App (MCP)** | Built-in **MCP stdio server** (`nammy mcp serve [--all]`) + 1-command **`nammy ide setup <vscode\|cursor\|windsurf\|claude\|cline\|continue\|zed\|all>`** — expose CAD, Discovery, Desktop, Robotics, Media & Docs inside your editor |
| ▣ **Isolated History, Snapshots & Security** | SQLite-free local chat DB with **strict per-chat ↑/↓ command recall**, bulk-tool recap collapsing, `/history` (`Ctrl+R` rename, resume, fork, search), git-free **`/snapshot`** save/restore, API keys stored locally in `~/.nammy-cli/auth.json` (mode `0600`), zero telemetry, and pure-JS cross-platform portability |

---

## ◎ Unified `/nammy` — Hands-Free Voice, Floating Orb & Desktop Control

One command launches the complete **Skydive + Freefall + NOCA** runtime:

```bash
# Open-mic continuous hands-free mode (NO wake word required by default)
/nammy

# Execute a task immediately with live voice narration + background desktop control
/nammy open SOLIDWORKS and create a new part

# Optional flags (combine freely)
/nammy --wake                         # Require "Hey Nammy" prefix (noisy rooms)
/nammy --once                         # Listen for one utterance, execute, then return
/nammy --ptt                          # Push-to-talk via global Ctrl+Space hotkey (Windows)
/nammy --mute                         # Listen & execute silently (no TTS playback)
/nammy --no-narrate                   # Speak final smart answer only (skip step narration)
/nammy --mic "Microphone Array"       # Pin a specific hardware input device
/nammy --voice indian                 # Presets: auto|male|female|andrew|brian|william|indian|oliver|ava|emma|<voiceId>
/nammy --lang auto                    # Native auto-detection across 30+ languages (en, hi, es, fr, de, ja, ko, ...)

# Subcommands for inspection, background targeting & safety control
/nammy status                         # Full voice, daemon, Safety Gate & NOCA readiness
/nammy widget on|off|status|demo      # Floating bottom-center smoky starry logo orb
/nammy app <window|pid|clear>         # Bind/unbind target window for app-scoped Ghost Cursor
/nammy cursor [background|foreground] # Background UIA/PostMessage (default) vs physical mouse
/nammy noca <task>                    # Run strict NOCA Planner → Executor → Assessor loop
/nammy ui-tree [filter]               # Inspect live accessibility controls & coordinates
/nammy pause | resume                 # Pause or resume desktop automation immediately
/nammy safety | audit | daemon        # Safety Gate state, redacted JSONL audit & warm daemon
```

**Built-in voice & safety engineering:**
- **Open-mic default & real-time interrupt:** speak naturally without repeating a wake word. Say **`"stop"`**, **`"cancel"`**, **`"mute"`**, **`"unmute"`**, or **`"stop listening"`** mid-task for immediate control — or start a new instruction to steer live.
- **Clean neural STT & zero hallucinations:** auto-skips virtual/loopback default mics, applies real-time `ffmpeg` `highpass=f=85,lowpass=f=7600,afftdn=nf=-25:tn=1` noise reduction with `550ms` end-of-speech turn-taking, runs a persistent warm **`faster-whisper`** offline worker with tuned `no_speech_threshold` / `log_prob_threshold` and silence/repetition hallucination filters.
- **Single-voice natural Microsoft Neural TTS:** powered by a persistent warm **`edge_tts_worker.py`** defaulting to flagship **`en-US-BrianMultilingualNeural`** (`2.0–5.9s` live, 5/5 `attempts: 1`, 3 jittered retries for WebSocket `1006` drops, sentence-chunk prefetch playback, `shapeForNaturalSpeech()`, `+3%` natural cadence via `NAMMY_TTS_RATE`, MP3 cache, and TTS echo suppression). Synchronous process-tree kill (`taskkill /T /F` / `SIGKILL`) + global playback mutex eliminate dual-voice overlap. Robotic OS TTS (`System.Speech` / `espeak-ng`) is **disabled by default** (opt-in only via `NAMMY_ALLOW_SYSTEM_TTS=1` or `NAMMY_TTS_ENGINE=system`; `--voice andrew` remains selectable).
- **Cross-OS floating logo orb:** transparent icon-only bottom-center smoky starry orb synced live to agent state (`UpdateLayeredWindow` on Windows, `GTK3+Cairo` RGBA on Linux/RPi/Jetson, `PyQt`/`systemTransparent` on macOS).
- **Hard DSH-parity Safety Gate, consent & Wayland parity:** per-app explicit user consent (`desktop-consent.json` via `consent-status|allow|revoke|reset`), **`allowForegroundControl` OFF by default** (`foreground-permission` — asks once before physical mouse/keyboard control), expanded UAC / `(Administrator)` / `LockApp` / `Windows Security` / `win+l` / `ctrl+shift+esc` guards, **cached `hasCmd` + Linux Wayland/X11 parity** (`ydotool`, `wtype`, `hyprctl`, `swaymsg`, `xprop`), `obsId` TOCTOU freshness checks, prompt-injection scanning, and redacted audit logs in `~/.nammy-cli/desktop-audit.jsonl`.

---

## ⚡ Instant Zero-LLM Actions & Live SOLIDWORKS COM Workbench

### Tier 1 — Zero-LLM Fast-Intents (~0.2–1.0s, always verified)

Crisp single-step requests bypass the LLM completely, execute directly against the OS or live COM API, and verify the real outcome (PID check / active document / feature count):

| Category | Natural Voice or Text Examples |
|---|---|
| **OS & System** | `"what time is it"`, `"today's date"`, `"battery level"`, `"cpu usage"`, `"ram usage"`, `"disk space"`, `"uptime"`, `"os version"`, `"running apps"`, `"cad status"`, `"take a screenshot"` |
| **Media & Window Multitasking** | `"volume up"`, `"volume down"`, `"mute audio"`, `"play pause"`, `"next track"`, `"previous track"`, `"show desktop"`, `"open windows"`, `"switch to Chrome"` |
| **Apps, Folders & Math** | `"open WizTree"`, `"open VS Code"`, `"SOLIDWORKS kholo"`, `"close Chrome"`, `"open downloads"`, `"calculate 12 * 45"` |
| **Web Search & Direct URLs** | `"search google for robotics"`, `"google nammy cli"`, `"search youtube for quadcopter"`, `"open github.com"`, `"go to https://example.com"` |
| **SOLIDWORKS Docs & Planes** | `"create a new part in SOLIDWORKS"`, `"new assembly in SOLIDWORKS"`, `"select Front Plane"`, `"start a sketch on Top Plane"`, `"zoom to fit"` |
| **Sketches & Primitives** | `"create a 100x100mm rectangle"`, `"create a 50mm diameter circle"`, `"create a radius 25mm circle"`, `"create a 100x60x20mm box"`, `"create a 40x80mm cylinder"`, `"create a 60mm hexagon"` |
| **Features & Inspection** | `"extrude 20mm"`, `"cut extrude 10mm"`, `"cut through all"`, `"revolve 360 deg"`, `"2mm fillet"`, `"1mm chamfer"`, `"shell 2mm"`, `"mirror about Right Plane"`, `"mass properties"`, `"bounding box"`, `"export as step"` (`stl`, `iges`, `x_t`, `3mf`, `pdf`, `dxf`, `obj`) |

Conversational prefixes (e.g., *"in the current open SOLIDWORKS window, please now..."*) are stripped automatically, while compound multi-step tasks seamlessly escalate to the full agent loop.

### Tier 2 — Live SOLIDWORKS COM Scripting (`cad exec` / `live-status` / `feature`)

Works directly on **unsaved in-memory documents** (`Part1`, `Assembly1`) with `sw_boilerplate` and `cad_math` pre-imported and mm-unit helpers pre-bound:

- **Sketch & Create:** `circle_mm`, `create_circle`, `rect_mm`, `box_mm`, `cylinder_mm`, `polygon_mm` (accepts flexible `cx`/`cy` and `cx_mm`/`cy_mm` kwargs)
- **Model & Modify:** `extrude_mm`, `cut_mm` (explicit `sketch="SketchN"` selection!), `edit_extrude_mm` (in-place `ModifyDefinition`), `delete_feature`, `undo`, `revolve_deg`, `fillet_mm`, `chamfer_mm`, `shell_mm`, `mirror_about`
- **Inspect & Export:** `list_sketches()` (real dimensions, ignoring construction diagonals), `list_features()` (depths & reverse flags), `select_sketch()`, `mass_props()`, `bbox_mm()`, `export_as()`, `zoom_fit()`, `new_part()`, `new_assembly()`
- **Full `sw_boilerplate` Library:** assembly mates (`mate_planes`, `mate_concentric`), `insert_component`, `check_interference`, `set_material_preset`, `render_views` (multi-view PNG + contact sheet), `export_urdf`, and `win32com` `_oleobj_` safety guards.

---

## ▤ Cross-OS App Discovery & Single-Window Reuse

- **Windows:** `Get-StartApps`, Start Menu `.lnk` target resolution, Registry `App Paths`, dynamic `ANSYS Inc` version discovery, and `shell:AppsFolder` launches.
- **macOS:** depth-2 `.app` bundle scanning across system & user Applications plus Chrome PWAs.
- **Linux:** Snap, Flatpak, AppImage, parsed `.desktop` entries, and `gtk-launch`.
- **Single-window enforcement (Windows, macOS, Linux):**
  - `apps` normalizes process names across bitness/architecture/version suffixes (`WizTree` ↔ `WizTree64.exe`, aliases like `solidworks` → `SLDWORKS`, `nx` → `ugraf`, `.lnk`/`.desktop` targets, macOS `.app` arguments) and **reuses running windows** instead of spawning duplicates.
  - Opening a file with `apps open` (`path` + `name`) reuses the open window or routes via the OS file handler.
  - `bash` blocks duplicate GUI launches via `start "" ...exe` / direct `C:\...exe` (Windows), `open -n -a` (macOS), and `gtk-launch` / backgrounded GUI processes (Linux) while **allowing headless/CLI flags** (`/export=`, `--export`, `--headless`, `--batch`, `--version`, `--help`).

---

## ◈ Smart Multi-Model Router & Adaptive RL

When `/router on` is enabled (automatic on NVIDIA Build free-tier setups):

1. **6 Task Domains:** classifies every turn into `vision`, `cad`, `coding`, `research`, `reasoning`, or `fast`.
2. **Newest-Measured Latency & Capability Pools:** ranks live healthy models using the freshest probe latency and non-snail capability pools (preferring strong fast models like `nvidia/nemotron-3.5-super-vl-120b-a12b` over slow/tiny fallbacks for CAD & coding).
3. **Single-Route-Per-Turn Lock:** locks the chosen model for the entire turn (`routedThisTurn`) — no mid-turn thrashing between models while still failing over cleanly if a provider returns 429/timeout/empty.
4. **Clean Context & Voice Speed:** injects live CAD/desktop state as a transient `systemHint` (keeps chat history compact) and clamps voice turns to low latency (`effort=low`, `temp<=0.2`, `maxTokens<=4096`).
5. **Adaptive Local RL (`/rl`):** tracks outcome latency/errors in a local contextual bandit (`~/.nammy-cli/rl-policy.json`) to rank models per domain and inject distilled failure lessons. *(Does not modify remote model weights.)*

---

## ▣ Install

**One-line user-space install** (zero `sudo`, zero Admin, zero `E404`/`EACCES` — works on Ubuntu, Kali, BlackArch, macOS, Windows, WSL, Termux):

**Ubuntu / Kali / BlackArch / macOS / WSL / Termux:**
```bash
curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash
```

**Windows 7/8/10/11 PowerShell** *(do not use `curl ... | bash` in PowerShell)*:
```powershell
irm https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.ps1 | iex
```

**Windows Command Prompt (`cmd.exe`)**:
```cmd
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.ps1 | iex"
```

**Installer flags (storage plan printed with free-disk check before downloading):**
```bash
# Linux/macOS/RPi/Jetson:
curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash -s -- --core     # ~1.1 MB dl / ~3.6 MB disk
curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash -s -- --dry-run  # preview storage, zero writes
curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash -s -- --verbose  # stream apt/pip logs live
# Windows PowerShell env equivalents: NAMMY_SKIP_VOICE=1 | NAMMY_SKIP_CAD=1 | NAMMY_DRY_RUN=1 | NAMMY_VERBOSE=1
```

**Update or Uninstall anytime (SHA-256 verified, safe across all OSes):**
```bash
nammy-cli update                        # Atomic safe-overlay self-update (or `/update` in chat)
nammy-cli update --check                # Check for a newer release without installing
nammy-cli uninstall --dry-run           # Preview exact removals (install dir, shims, PATH)
nammy-cli uninstall                     # Remove app & shims (keeps ~/.nammy-cli & user projects)
nammy-cli uninstall --purge             # Also delete ~/.nammy-cli config, chats, cache & voice-env
# Mandatory /nammy neural voice stack (auto-installed unless --core / NAMMY_SKIP_VOICE=1)
nammy voice setup
# Hardware-aware optional setup wizard (detects GPU/VRAM/RAM/disk — strictly opt-in!)
nammy setup --check
nammy setup --pack ecc              # MIT affaan-m/ECC (329 skills, 72 agents, 99 cmds, 22 rule packs)
nammy setup --pack ecosystem-packs  # 32 AV-scanned MIT/Apache/CC0 web/app/workflow/agent/rules repos
nammy setup --pack local-ai-video   # Isolated PyTorch CUDA/MPS/ROCm + Diffusers (Wan 2.1 / LTX-Video / SDXL-Turbo)
```

> **Continuous execution & clean stop:** Tasks run continuously until complete (no default iteration/token/streak self-stops; opt-in caps via `NAMMY_CAP_TOKENS=1`, `NAMMY_STOP_ON_STREAK=1`, `NAMMY_CONTINUOUS=0`). Press **`Ctrl+C` once** to immediately stop the active task, `/nammy` voice listener, speech, and floating orb (press 3× to exit).

The Windows installer checks for Node.js, prefers real Python 3.12 (skipping Microsoft Store stubs & newer 3.14 when 3.12 exists), logs verbose `pip`/`winget` output quietly to `~/.nammy-cli/install.log`, installs `pywin32`, `pillow`, and `numpy` for SOLIDWORKS/CAD/Mesh, and **automatically installs the `/nammy` neural voice stack** (`faster-whisper` + `edge-tts` `en-US-BrianMultilingualNeural` + `ffmpeg`/`ffplay`). `install.sh` and `nammy-cli update` do the same automatically on Linux/macOS/RPi/Jetson (isolated PEP-668-safe & ROS-isolated `~/.nammy-cli/voice-env`, `--no-cache-dir`, lightweight `edge-tts`-only mode on ARMv6/ARMv7/Alpine `musl`/Termux/`<1 GB` RAM; set `--core` or `NAMMY_SKIP_VOICE=1` to skip).

Prebuilt binaries & checksums are published under [Releases](https://github.com/namanharshwal/nammy-cli-releases/releases/latest) (`nammy-cli-dist.tar.gz`, `nammy-cli-dist.zip`, `SHA256SUMS.txt`).

Verify:

```bash
nammy --version
nammy --help
nammy doctor
```

---

## ⚡ 60-Second Start (NVIDIA Build — Free Tier & Live Models)

```bash
# 1. Guided browser login — auto-opens https://build.nvidia.com with step-by-step
#    signup/API-key instructions, saves key (0600), syncs & probes live models!
nammy login nvidia

# 2. Launch the interactive workbench (`nammy chat` works as an alias)
nammy-cli --stream
```

*(Pass `--no-browser` or `--skip-probe` to `nammy login nvidia` anytime.)*

Inside chat try `/nammy`, `/suggest`, `/enhance <draft>`, `/model`, `/router on`, `/cad`, `/ansys`, `/abaqus`, `/isaac`, `/mujoco`, `/swarm <task>`, `/bots`, `/dots`, `/voice`, `/media`, `/preset`, `/canvas <topic>`, `/orchestrate <topic>`, `/patent <title>`, `/paper <title>`, `/deep-research <topic>`, `/fx tour`, `/loaders`, `/theme`, `/font`, `/rl status`, `/effort`, `/settings`, `/history`, `/verify [fix]`, `/snapshot`, `/doctor --deep`, or `!git status`.
Get a free API key at [build.nvidia.com](https://build.nvidia.com) and run `nammy login nvidia`.

> Note: `nammy-cli` maximizes free-tier efficiency (smart routing, trimmed tool payloads, auto-compaction, output continuation across calls, 429 RPM rotation, automatic failover across live models). Provider-side rate limits, account availability, and credits are always controlled by NVIDIA Build.

---

## ◆ Connect a Model

nammy-cli speaks **three dialects** — all with **true SSE streaming** and tool calling:

| Dialect | Providers |
|---|---|
| `openai-compatible` | NVIDIA Build/NIM, OpenAI, Groq, OpenRouter, Ollama, LM Studio, Mistral, DeepSeek, Together, Cerebras, xAI — any `/v1/chat/completions` endpoint |
| `anthropic` | Anthropic Claude (`claude-sonnet-4-20250514`, Opus, Haiku) |
| `gemini` | Google Gemini (`gemini-2.5-flash`, `gemini-2.5-pro`) |

**Pattern for every provider:**

```bash
nammy model set <name> <dialect> <endpoint> <model-id> <API_KEY_ENV_NAME>
nammy model use <name>
```

### Free endpoints

| Provider | Endpoint | Key env | Get a key |
|---|---|---|---|
| **NVIDIA Build** | `https://integrate.api.nvidia.com/v1` | `NVIDIA_API_KEY` | [build.nvidia.com](https://build.nvidia.com) — free credits |
| **Groq** | `https://api.groq.com/openai/v1` | `GROQ_API_KEY` | [console.groq.com](https://console.groq.com) — free tier |
| **OpenRouter** | `https://openrouter.ai/api/v1` | `OPENROUTER_API_KEY` | [openrouter.ai](https://openrouter.ai) — models tagged `:free` |
| **Google AI Studio** | `https://generativelanguage.googleapis.com/v1beta` | `GEMINI_API_KEY` | [aistudio.google.com](https://aistudio.google.com) — free tier |
| **Ollama** *(offline)* | `http://localhost:11434/v1` | `OLLAMA_API_KEY` *(any value)* | [ollama.com](https://ollama.com) — 100% local |
| **LM Studio** *(offline)* | `http://localhost:1234/v1` | `LMSTUDIO_API_KEY` *(any value)* | [lmstudio.ai](https://lmstudio.ai) — 100% local |

> **Fully offline:** Ollama and LM Studio run models on your own machine — ideal for Jetson,
> Raspberry Pi, and air-gapped environments. Local servers don't issue keys, so set the env
> var to any placeholder value.

```bash
# Free — NVIDIA Build (live streaming model probe + automatic failover)
nammy model set nvidia openai-compatible https://integrate.api.nvidia.com/v1 nvidia/nemotron-3.5-super-vl-120b-a12b NVIDIA_API_KEY

# Free — Groq (ultra-low latency)
nammy model set groq openai-compatible https://api.groq.com/openai/v1 llama-3.3-70b-versatile GROQ_API_KEY

# Free — OpenRouter (pick any model tagged ":free")
nammy model set openrouter openai-compatible https://openrouter.ai/api/v1 meta-llama/llama-3.3-70b-instruct:free OPENROUTER_API_KEY

# Free — Google AI Studio
nammy model set gemini gemini https://generativelanguage.googleapis.com/v1beta gemini-2.5-flash GEMINI_API_KEY

# Free & offline — Ollama
nammy model set ollama openai-compatible http://localhost:11434/v1 llama3.2 OLLAMA_API_KEY
```

### Paid endpoints

| Provider | Endpoint | Dialect | Key env |
|---|---|---|---|
| **OpenAI** | `https://api.openai.com/v1` | `openai-compatible` | `OPENAI_API_KEY` |
| **Anthropic Claude** | `https://api.anthropic.com/v1` | `anthropic` | `ANTHROPIC_API_KEY` |
| **Google Gemini** | `https://generativelanguage.googleapis.com/v1beta` | `gemini` | `GEMINI_API_KEY` |
| **Mistral** | `https://api.mistral.ai/v1` | `openai-compatible` | `MISTRAL_API_KEY` |
| **DeepSeek** | `https://api.deepseek.com/v1` | `openai-compatible` | `DEEPSEEK_API_KEY` |
| **Together AI** | `https://api.together.xyz/v1` | `openai-compatible` | `TOGETHER_API_KEY` |
| **xAI (Grok)** | `https://api.x.ai/v1` | `openai-compatible` | `XAI_API_KEY` |

```bash
# Claude
nammy model set claude anthropic https://api.anthropic.com/v1 claude-sonnet-4-20250514 ANTHROPIC_API_KEY

# Gemini Pro
nammy model set gemini gemini https://generativelanguage.googleapis.com/v1beta gemini-2.5-pro GEMINI_API_KEY

# OpenAI
nammy model set openai openai-compatible https://api.openai.com/v1 gpt-4o OPENAI_API_KEY
```

> Manage everything with `nammy model list`, `nammy model use <name>`, `nammy model remove <name>`,
> and override per-run with `nammy --model <name> "task"`.

---

## ▸ Quick Use Cases

**Write & refactor code**
```bash
nammy "add input validation to src/api/users.js and update the tests"
nammy "convert this project's callbacks to async/await"
```

**DevOps, Git & databases**
```bash
nammy docker ps
nammy "write a docker-compose.yml for postgres, redis and my app, then verify it"
nammy git status && nammy git commit "feat: add streaming chat"
nammy db query --query "SELECT * FROM users LIMIT 5" --connect sqlite:///app.db
nammy ssh exec --host myserver --user root --command "df -h"
nammy task add "nightly-backup" "0 2 * * *" "nammy backup create nightly"
```

**Interactive workbench & live steering**
```bash
nammy-cli
# startup menu: start new chat, open previous chat, pick a theme, OR open settings
# hotkeys: Alt+M (model picker) · Shift+Tab (mode) · Ctrl+O (expand)
#          Ctrl+C (cancel task; 3× to exit) · Esc×2 (stop) · Tab (accept suggestion)
#          Alt+S (cycle prompt suggestion) · Ctrl+R (rename chat in /history)
```

**Universal CAD / CAE / Robotics**
```bash
nammy cad status                              # discover every installed CAD/CAE suite
nammy cad nx live mini_drone.py               # watch Siemens NX build & edit live
nammy cad fusion script bracket.py            # install script + manifest (Shift+S)
nammy cad open part.dwg                       # auto-routes by extension or imports
nammy robotics sim-status                     # inspect Isaac Sim / MuJoCo / ROS 2
```

---

## ⌨ Command Reference

Every single CLI top-level command (**95 commands/aliases**) and interactive slash command (**131 commands/aliases**) shipped in `v2.6.1`:

### Interactive Slash Commands (Inside `nammy` Chat)

| Area | Commands |
|---|---|
| **Unified Voice & Desktop** | `/nammy [task] [--once\|--wake\|--mute\|--no-narrate\|--ptt\|--mic\|--voice\|--lang]` · `/nammy status\|widget\|app\|cursor\|noca\|harness\|ui-tree\|pause\|resume\|safety\|audit\|daemon` · `/desktop` · `/voice [live\|listen\|auto\|off\|setup\|status]` · `/speak` · `/ps` · `/top` |
| **Agent, Live Crew & Multitasking** | `/ops` (`/live`) · `/inspect <id>` · `/bg [role\|bot] <task>` · `/tasks [list\|status\|input\|kill]` · `/goal` · `/boost` · `/grill-me` · `/learn` · `/swarm [--agents N --bg]` · `/army [--agents N --parallel P --bg]` · `/bots` (`/grokbot`) · `/dots` · `/agents` · `/subagent` · `/workflow` · `/teamwork` |
| **Execution Modes, Models & Routing** | `/model` · `/models` · `/api-models` · `/login` · `/nvidia` · `/nvidia-api` · `/router [on\|off\|status]` · `/effort` (`/levels`) · `/preset` · `/rl [status\|train\|best]` · `/arena` · `/mode` · `/auto` · `/plan` · `/fast` · `/permissions` |
| **Prompt Coach, Research & Docs** | `/suggest [topic]` · `/enhance <draft>` · `/canvas <topic>` · `/deep-research <topic>` · `/orchestrate <topic>` · `/patent` · `/paper` · `/article` · `/doc` (`/docs`) |
| **CAD / CAE / Robotics Sims** | `/cad` · `/ansys` · `/abaqus` · `/isaac` · `/mujoco` |
| **Media Studio & Understanding** | `/image <path...> [prompt]` · `/video <path\|task>` · `/audio <path> [prompt]` · `/media` · `/photo` |
| **Quality, Workspace, Safety & Files** | `/verify [fix]` · `/snapshot [save\|list\|restore]` · `/rewind` · `/undo` · `/diff` · `/review` · `/doctor [--deep]` · `/setup` · `/init` · `/tools` · `/skills [list\|match\|status\|run]` · `/hooks` · `/mcp` · `/schedule` · `/browser` · `/artifact` · `/add-dir` · `/cd` (`/cwd`) · `/logs` |
| **History, Session & Stats** | `/history` (`/conversations`, `/chats`) · `/last` · `/resume` · `/fork` · `/new` · `/rename` · `/search` · `/clear` · `/clear-history` · `/compact` · `/context` · `/usage` · `/cost` · `/stats` · `/status` · `/dashboard` · `/hud` · `/export` · `/copy` · `/retry` · `/pin` · `/pins` · `/session` · `/memory` |
| **Themes, Fonts, FX & Utilities** | `/theme` (56) · `/font` (`/fonts`: 21 + 14 TTF) · `/fx [mode\|tour\|on\|off]` (13) · `/loaders` (14) · `/stars` · `/calc` · `/notes` · `/bookmark` · `/focus` (`/pomodoro`) · `/timer` · `/sysmon` · `/settings` (`/config`: incl. **Connect API key & base URL**, `connect`, `providers`, `remove`) · `/shortcuts` (`/keybindings`) · `/help` (`/h`) · `/version` · `/update` · `/exit` (`/quit`, `/q`) |

### Top-Level CLI Commands (`nammy <cmd>` / `nammy-cli <cmd>`)

| Area | Commands |
|---|---|
| **Chat, Auth, Models & Config** | `chat` · `login` · `auth` · `model` · `provider` · `nvidia` · `config` · `session` · `memory` · `history` · `alias` · `policy` · `quota` · `dotenv` · `secret` · `theme` · `fx` · `undo` |
| **Voice, Desktop, Media & Engineering** | `desktop` (`skydive`, `freefall`) · `voice` · `media` (`video`, `photo`) · `cad` · `robotics` · `hardware` (`board`) · `apps` · `docs` (`doc`, `patent`, `paper`) · `orchestrate` (`research`) |
| **Dev, Build, Testing & Maintenance** | `init` · `setup` · `doctor` · `update` · `uninstall` · `shell-integration` · `completion` · `plugin` · `mcp` · `ide` · `scaffold` · `lint` · `test` · `build` · `deploy` · `ci` · `git` · `github` · `pkg` · `docker` · `ssh` · `curl` · `server` · `web` · `webhook` · `task` · `backup` · `cache` · `health` · `metrics` · `logs` · `monitor` · `links` · `tag` · `wait` · `watch` |
| **Databases, Brokers & Service Mesh** | `db` · `mongodb` · `cassandra` · `memcached` · `nats` · `etcd` · `consul` · `airflow` · `bigquery` |
| **Cloud, Serverless, Registries & Storage** | `lambda` · `azureFunctions` · `gcf` · `cloudflareWorkers` · `ecr` · `gcr` · `acr` · `fastly` · `b2` · `r2` · `acme` |
| **Chaos, AI Hub & FinOps** | `chaosMesh` · `huggingface` · `costMgmt` |

**Extend further with plugins (`nammy plugin`), MCP servers (`nammy mcp`), and native IDE integration (`nammy ide`)** — connect `nammy-cli` into any editor or connect any external tool into `nammy-cli`.

---

## ⇄ Connect to VS Code, Cursor, Windsurf, Claude, Cline, Roo, Continue, Zed, Antigravity, OpenCode, Amazon Q, JetBrains & Neovim

`nammy-cli` ships a built-in **MCP (Model Context Protocol, 2024-11-05) stdio server** (`nammy mcp serve`). Connect it in **one command** to give **11 supported IDEs** (plus JetBrains, Neovim, Claude Code, and Codex CLI via snippet) full access to `nammy-cli`'s CAD/CAE (`nx`, `solidworks`, `ansys`, `abaqus`), background desktop control (`desktop click-element` / `ui-tree` / screenshots), Robotics (`isaac`, `mujoco`, `ros2`), Media Studio, Process Manager, Hardware, History, and Filesystem tools.

### 1. One-command auto-setup (merges safely, writes `.nammy.bak` backup)

```bash
nammy ide status                    # Check which IDEs are already linked
nammy ide setup vscode              # VS Code User mcp.json (add --workspace for .vscode/mcp.json)
nammy ide setup cursor              # ~/.cursor/mcp.json
nammy ide setup windsurf            # ~/.codeium/windsurf/mcp_config.json
nammy ide setup claude              # Claude Desktop config
nammy ide setup cline               # VS Code Cline
nammy ide setup roo                 # Roo Code
nammy ide setup continue            # Continue.dev (VS Code / JetBrains)
nammy ide setup zed                 # Zed Editor context_servers
nammy ide setup antigravity         # Antigravity IDE MCP config
nammy ide setup opencode            # OpenCode local MCP config
nammy ide setup amazonq             # Amazon Q Developer MCP config
nammy ide setup all                 # Configure all 11 supported IDEs in one shot

# Expose ALL 95 tools (default exposes the 16 core engineering/OS/CAD/robotics tools):
nammy ide setup vscode --all
```

### 2. Copy-paste configs for any other editor / CLI

```bash
nammy ide config claude-code        # prints: claude mcp add nammy-cli -- nammy mcp serve
nammy ide config codex              # prints TOML snippet for Codex CLI
nammy ide config jetbrains          # prints mcpServers JSON snippet for JetBrains AI
nammy ide config neovim             # prints Lua table for mcphub.nvim / avante.nvim
nammy ide config vscode --all       # prints JSON snippet with all 95 tools
```

**Manual VS Code (`.vscode/mcp.json`) snippet:**
```json
{
  "servers": {
    "nammy-cli": {
      "type": "stdio",
      "command": "nammy",
      "args": ["mcp", "serve"]
    }
  }
}
```

**Manual Cursor / Windsurf / Claude Desktop / Cline (`mcp.json`) snippet:**
```json
{
  "mcpServers": {
    "nammy-cli": {
      "command": "nammy",
      "args": ["mcp", "serve"]
    }
  }
}
```

**Verify inside your IDE:**
- **VS Code:** `Ctrl+Shift+P` → `MCP: List Servers` → start **`nammy-cli`** → switch Copilot Chat to **Agent** mode.
- **Cursor:** Settings → **MCP** → confirm **`nammy-cli`** shows green.
- **Windsurf:** Cascade → MCP icon → **Refresh**.
- **Security note:** headless `nammy mcp serve` passes `confirmCallback = null`, so the hard GUI Safety Gate **fails closed** on passwords, payments, secrets, and destructive hotkeys.

---

## ◆ Complete Capability Matrix

| Capability | Key Entrypoint / Details |
|---|---|
| **Unified `/nammy` voice + orb** | Open-mic default (`--wake` opt-in), hardware-tiered `faster-whisper` (`tiny`/`base`/`small` + `cpu_threads`, greedy live decoding) + `afftdn -25dB` noise cancellation, **single-voice Microsoft Multilingual Neural TTS via persistent warm `edge_tts_worker.py`** (`en-US-BrianMultilingualNeural`, zero dual-voice overlap, zero automatic SAPI/pytts fallback, sentence-chunk prefetch, `550ms` turn-taking), `desktop_daemon` pre-warm, bottom-center smoky starry orb |
| **Zero-LLM fast-intent engine** | Instant OS/disk/uptime/window/media/folder/math checks, EN/Hinglish/Hindi app open/close, and live SOLIDWORKS COM docs/planes/sketches/features/mass/bbox/export/zoom |
| **Multimodal understanding** | Auto drag-drop path detection, `/image` (multi-image), `/video <path>` (FFmpeg keyframes + offline `faster-whisper` transcript), `/audio <path>` (90+ lang transcript), `media` `analyze`/`transcribe` |
| **Pinned Live Crew & Multitasking** | Non-overlapping animated panel above the prompt box (aligned zero-star bot/swarm/agent/daemon/task icons), `/ops` (`/live`), `/inspect`, `/bg`, `/tasks`, `--bg` wave armies |
| **Live SOLIDWORKS & CATIA V5 COM** | Unsaved in-memory SOLIDWORKS docs (`Part1`) + pre-bound `sw_boilerplate` / `cad_math` + live CATIA V5 COM bridge (`src/tools/catia_live.js`) |
| **Siemens NX 2007+ & ANSYS v241** | Designcenter NX discovery, `save_part` safe overwrite, bridge auto-reload, hardened `script_validator`, `nx_mini_drone`, `nx_modern_cup`, lossless `.x_t`, full ANSYS v241 & Abaqus |
| **Background Ghost Cursor & NOCA** | `bind-app` scoped Win32 UIA/PostMessage/`TComboBox` `set-value`/`PrintWindow`, Chromium `WM_CHAR` guard, **DSH-parity per-app consent & `allowForegroundControl` OFF by default**, cached `hasCmd` + **Linux Wayland/X11 parity** (`ydotool`, `wtype`, `hyprctl`, `swaymsg`, `xprop`), `obsId` TOCTOU checks, prompt-injection scan, Planner → Executor → Assessor DAG, Safety Gate, takeover guard |
| **Interactive CDP Browser & Search** | Zero-dep Chrome/Edge/Chromium/Brave CDP (`navigate`, `snapshot`, `click`, `fill`, `press`, `select`, `scroll`, `wait`, `tabs`, `eval`, `fullPage` `screenshot`, `cookies`) + DuckDuckGo/Bing RSS fallback |
| **Cross-OS single-window reuse** | Normalized process matching across Win/macOS/Linux (`WizTree` ↔ `WizTree64.exe`, aliases, `.lnk`/`.desktop`), `apps` + `bash` duplicate GUI guard (headless/export flags allowed) |
| **Smart router, failover & Harness** | 6-domain routing, `0/N` dead-model skip, 2-min transient `500/502/503/504/529` recovery, 5-backup / 95s failover budget, `ZERO-FAKE` guard, **always-on auto-skills** (51 built-in + 9 opt-in ecosystem packs + Claude/Gemini/Codex/Cursor/plugin discovery), universal rule files, cross-chat sub-memories & `GOAL MODE GATE` |
| **Elastic Infinity Army, Bots & Dots** | `/swarm` & `/army` wave-batched parallel agents (distinct backup model retry), 16 built-in + custom `/bots` (`/grokbot`), ambient `/dots` watchers |
| **Live `/` palette & prompt coach** | 125 slash commands with previews, inline ghost text (`Tab` / `Alt+S` / `→`), `/suggest`, `/enhance`, bracketed multi-line paste chips |
| **56 themes, 21 fonts, 13 FX, 14 loaders** | `/theme` (clean exit restore), `/font` (raw preview + 14 TTF guides), `/fx` (`dna`, `tunnel`, `cube`, `spectrum`, `neural`, `aurora`, `tour`), `/loaders` |
| **Productivity utilities** | `/calc` (zero-`eval` sci-calc & unit converter), `/notes`, `/bookmark`, `/focus` (`/pomodoro`), `/timer`, `/sysmon` |
| **Full-stack scaffolds & Media** | 23 legacy + modern scaffolds (`static-web` → `nextjs`, `flutter`, `tauri`, `electron`) + `/media`, `/video`, `/photo` (FFmpeg/Pillow + AI gen) |
| **Patents, Papers & Robotics** | 16 doc types (`.docx`/`.tex`/`.bib`/`.html`), `/orchestrate` (arXiv/CrossRef/OpenAlex/PubMed + live DOI check), `/isaac`, `/mujoco`, ROS 2, URDF/SDF, FK/IK/PID |
| **Isolated history & 3× `Ctrl+C`** | Strict per-chat ↑/↓ command recall, bulk-tool recap collapsing, `/history` (`Ctrl+R` rename) & `/resume`; `Ctrl+C` cancels press 1, exits on 3 consecutive presses |

---

## ⚿ Privacy, Hardening & Reverse-Engineering Protection

- **Two-repo privacy model:** source code lives in a **private** repository; the **public** distribution repository contains only `README.md`, `logo.png`, legal/security files, OS installers, and prebuilt minified release archives + `SHA256SUMS.txt`.
- **Distribution hardening:** releases are built with `scripts/build.js` + `scripts/obfuscate.js` (comment/whitespace stripping, syntax check with automatic rollback, runtime smoke test, and SHA-256 `integrity.sig`).
- **Honest security note:** no client-side JavaScript (even minified or obfuscated) can be made **100% impossible** to inspect by a determined reverse engineer with a debugger. Keep truly confidential IP, license-signing private keys, or paid backend workflows on a **remote server API** (never inside the distributed CLI archive).
- **Commercial licensing & payment flow:** free-tier BYOK use of unmodified official releases is supported today. Paid tiers or QR/UPI checkout gateways should **verify payments server-side** (e.g., Razorpay/Stripe/Lemon Squeezy webhook → signed license key / short-lived download token), never via a hardcoded static QR link inside a public installer script that users could bypass.

---

## ⚿ API Keys & Security

- Keys come from **environment variables** or `nammy login <provider>`, which stores them locally in `~/.nammy-cli/auth.json` (mode `0600`) — never committed and never logged
- Conversations, tool logs, RL policy, notes, desktop audit logs, and snapshots stay strictly local under `~/.nammy-cli/`
- Built-in guards block destructive commands; risky operations ask first (skipped only in explicit `/auto` mode); GUI Safety Gate blocks passwords/payments/secrets and fails closed in headless MCP mode
- `nammy doctor` (or `/doctor --deep` in chat) verifies your whole setup, live model health, CAD suites, robotics stack, and DB in one command
- **Note on npm & commercial use**: `nammy-cli` is distributed as prebuilt release archives via the public one-line installers above (source repository is private). It ships free under a BYOK (Bring Your Own Key) model today — contact the maintainer via GitHub Issues for commercial licensing inquiries. Third-party CAD/CAE names (SolidWorks, Siemens NX, ANSYS, AutoCAD, Fusion 360, Inventor, CATIA, Creo, Rhino, COMSOL, Abaqus) are trademarks of their respective owners; `nammy-cli` automates user-licensed installations.

---

## ▣ Verified Platforms & Per-OS Guide

`nammy-cli` is pure JavaScript (zero `node_modules` / zero native Node addons) with dedicated OS installers, audio pipelines, desktop backends, and secret storage across every major OS and chip. **Node.js ≥ 18** works (20 / 22 LTS / 24 recommended).

| Platform | x64 | ARM64 / SBC | Verification Status (`v2.6.1`) |
|---|---|---|---|
| **Windows** 7 / 8 / 10 / 11 | ✅ | ✅ Snapdragon / Surface | **x64 live-tested** (`41/41` cleanroom, `7/7` CDP, `5/5` Brian TTS) · ARM64 CI static* |
| **macOS** 13+ | ✅ | ✅ Apple Silicon | Installer & code ready · hosted macOS runner retired (Intel) / manual dispatch |
| **Ubuntu / Debian** 22.04 / 24.04+ | ✅ | ✅ Cloud ARM / SBC | Installer & code ready · last hosted green Ubuntu CI `52536698872` (`v2.6.0`) |
| **Kali Linux** (rolling) | ✅ | ✅ | Installer & code ready · manual-dispatch distro check |
| **BlackArch / Arch** (rolling) | ✅ | ✅ | **Issue #11 PATH fix shipped (`v2.6.1`)** · `bash -n` verified (not yet run on live BlackArch) |
| **Fedora / openSUSE / Alpine (`musl`)** | ✅ | ✅ | `dnf`/`zypper`/`apk` auto-detected · Alpine uses light `edge-tts`-only voice |
| **WSL** (1 & 2) | ✅ | ✅ | Linux CLI works natively (run Windows `nammy-cli` for Win32 GUI/COM CAD) |
| **Raspberry Pi** (Zero–Pi 5 / CM) | — | ✅ `arm64` + `armv6l`/`armv7l` | Hardware auto-detect + light voice mode on 32-bit / `<1 GB` RAM |
| **NVIDIA Jetson** (Thor/Orin/Xavier/Nano/TX/TK) | — | ✅ JetPack 5/6/7 native | JetPack 4 / TK1 (`glibc < 2.28`) uses Docker `node:22-bookworm` fallback |
| **Android / Termux** | — | ✅ | `pkg install` path + light `edge-tts`-only voice |

<sub>*Note: on `windows-11-arm`, DPAPI timed out at `20s` during earlier `v2.5.6` CI (non-blocking). Private-repo CI runs on manual `workflow_dispatch` only (`$0` cost).</sub>

### 1. Windows 7 / 8 / 10 / 11 (x64 & ARM64)
```powershell
# PowerShell (standard install — core + /nammy voice + CAD Python helpers)
irm https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.ps1 | iex

# Core-only (~1.1 MB dl / ~3.6 MB disk) or dry-run preview
$env:NAMMY_SKIP_VOICE='1'; $env:NAMMY_SKIP_CAD='1'; irm https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.ps1 | iex
$env:NAMMY_DRY_RUN='1'; irm https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.ps1 | iex
```
- **Command Prompt (`cmd.exe`)**: `powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.ps1 | iex"`
- **Shims & PATH**: installs to `%USERPROFILE%\.local\share\nammy-cli` with `.cmd`-only shims in `%USERPROFILE%\.local\bin` (safe under PowerShell `Restricted` policy) and adds to User `PATH` automatically.
- **Voice & Desktop**: warm `edge_tts_worker.py` (`en-US-BrianMultilingualNeural`) + `faster-whisper` + `ffmpeg`/`ffplay`, virtual-mic bypass, Win32 UI Automation `ui-tree` / background Ghost Cursor / `PrintWindow` / `UpdateLayeredWindow` 60 FPS orb, `Ctrl+Space` PTT.
- **Secrets**: encrypted at rest with **Windows DPAPI** (`DataProtectionScope::CurrentUser`).
- **CAD / CAE**: full live COM bridges for **SOLIDWORKS**, **Siemens NX 2007+**, **CATIA V5**, **ANSYS v241**, **Abaqus**, plus multi-drive app discovery (including nested Blender 4.x).
- **Update / Uninstall**: `nammy-cli update` (safe in-place atomic overlay + `repairUserShims`) · `nammy-cli uninstall [--dry-run|--yes|--purge]` (cleans shims & User `PATH`).
- **Caveats**: elevated `(Admin)` windows, locked screens, and UAC prompts block automation from a standard user session. Custom GPU/Slate viewports (Unreal Editor, Blender viewport) ignore `WM_CHAR` — use adapter/CLI actions instead.

### 2. macOS (Apple Silicon & Intel)
```bash
# Full install (core + /nammy neural voice)
curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash

# Tiny core-only install
curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash -s -- --core
```
- **Package manager**: Homebrew (`brew install python@3.12 ffmpeg`), user-space `~/.local/share/nammy-cli` + `~/.local/bin` (adds to `~/.zshrc` / `~/.zprofile` / `~/.bash_profile` / `fish`).
- **Voice & Desktop**: warm `edge_tts_worker.py` + `faster-whisper` (`~/.nammy-cli/voice-env`), `avfoundation` mic capture, `screencapture` + `osascript` + `pbcopy`/`pbpaste` + `cliclick` (optional for mouse), `PyQt`/`systemTransparent` floating orb.
- **Secrets**: stored locally in `~/.nammy-cli/auth.json` with strict mode `0600`.
- **Update / Uninstall**: `nammy-cli update` · `nammy-cli uninstall [--dry-run|--yes|--purge]`.
- **Caveats**: grant **Accessibility** and **Screen Recording** permissions in macOS System Settings for GUI control; locked screens block automation; Win32 COM CAD bridges (SOLIDWORKS/NX/CATIA) are Windows-only (use FreeCAD, Blender, KiCad, OpenSCAD, Mesh/2D).

### 3. Ubuntu / Debian (22.04 / 24.04+)
```bash
curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash
# Core-only / dry-run / verbose:
curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash -s -- --core
```
- **Package manager**: `apt-get` (quietly logged to `~/.nammy-cli/install.log`). Strictly isolated PEP-668-safe venv (`~/.nammy-cli/voice-env`, no `--system-site-packages` so ROS 2/system packages never conflict).
- **Voice & Desktop**: PulseAudio/PipeWire first with automatic ALSA fallback; `grim`/`scrot`/`gnome-screenshot`, `wl-copy`/`xclip`, `notify-send`, **X11 (`wmctrl`, `xdotool`, `xprop`) + Wayland (`ydotool`, `wtype`, `hyprctl`, `swaymsg`)**, `GTK3+Cairo` RGBA orb.
- **Update / Uninstall**: `nammy-cli update` · `nammy-cli uninstall [--dry-run|--yes|--purge]`.
- **Caveats**: Wayland input requires compositor support / `ydotool` daemon running; X11 `ui-tree` is vision-only fallback. If `nammy` isn't found in the same terminal, run `export PATH="$HOME/.local/bin:$PATH"`.

### 4. Kali Linux (rolling)
```bash
curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash
```
- **Package manager**: `apt-get` (PEP-668-safe isolated venv `~/.nammy-cli/voice-env`).
- **Extras**: includes built-in `kali-blackarch-authorized-lab` skill for setting up **local offline LLMs (Ollama / LM Studio)** for authorized testing & research labs, plus full shell/network/DevOps tools.
- **Caveats**: same X11/Wayland notes as Ubuntu/Debian; `nammy` prints `export PATH="$HOME/.local/bin:$PATH"` if `~/.local/bin` wasn't on your parent shell `PATH`.

### 5. BlackArch / Arch Linux (rolling)
```bash
curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash
# If your existing shell still says `nammy: command not found` (non-sudo installs):
export PATH="$HOME/.local/bin:$PATH"
```
- **Package manager**: `pacman` (`ffmpeg`, `alsa-utils`, `python-pip`).
- **Issue #11 fix (`v2.6.1`)**: updates `~/.bashrc` (creates if missing), `~/.bash_profile`, `~/.zprofile`, `~/.profile`, and `~/.config/fish/config.fish` (`fish_add_path`), **auto-links `/usr/local/bin/{nammy,nammy-cli}` when `sudo` is already cached** (e.g. right after `pacman` prompted) so `nammy` works immediately in the same terminal, and prints the exact `export PATH` one-liner when needed.
- **Extras**: includes `kali-blackarch-authorized-lab` skill for local offline models on authorized security labs.
- **Update / Uninstall**: `nammy-cli update` · `nammy-cli uninstall [--dry-run|--yes|--purge]` (also cleans owned `/usr/local/bin` symlinks when writable).

### 6. Fedora / openSUSE / Alpine Linux (`musl`)
```bash
curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash
```
- **Package managers**: auto-detects `dnf` (Fedora/RHEL), `zypper` (openSUSE), and `apk` (Alpine).
- **Alpine / `musl` note**: automatically uses lightweight **`edge-tts`-only** voice mode (skips `faster-whisper`/`ctranslate2` because `musl` lacks prebuilt wheels; set `GROQ_API_KEY` or `OPENAI_API_KEY` for cloud Whisper STT).

### 7. WSL (Windows Subsystem for Linux)
```bash
curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash
```
- **Best setup**: use WSL `nammy-cli` for Linux coding, Docker, ROS 2, and Git workflows; run Windows PowerShell `nammy-cli` for Win32 GUI automation, microphone `/nammy`, and COM CAD (SOLIDWORKS / NX / CATIA / ANSYS).
- **Caveats**: native Win32 desktop automation is not supported inside WSL (`desktop status` reports this transparently).

### 8. Raspberry Pi (Pi 1 / Zero / Zero W / Zero 2 W / 3 / 4 / 5 / CM)
```bash
curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash
# Or ultra-light core-only (~3.6 MB disk) on SD cards:
curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash -s -- --core
```
- **Architecture support**: `arm64` native, plus `armv6l` (unofficial Node.js builds) and `armv7l` tarballs auto-installed by `install.sh`.
- **Voice & RAM**: Pi Zero / `armv6l` / `armv7l` / `<1 GB` RAM automatically switch to lightweight `edge-tts`-only voice (use `GROQ_API_KEY` / `OPENAI_API_KEY` for Whisper STT) and print a low-RAM `NODE_OPTIONS="--max-old-space-size=..."` tip.
- **Hardware**: `nammy hardware [--json]` inspects model, thermals, throttling, RAM/swap, GPIO/I2C/SPI/UART/camera interfaces.

### 9. NVIDIA Jetson (Thor / Orin / Xavier / Nano / TX1 / TX2 / TK1)
```bash
# JetPack 5 / 6 / 7 (glibc >= 2.28 — native):
curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash

# JetPack 4 / TK1 (glibc < 2.28 — zero OS breakage via Docker):
docker run -it --rm --net=host -e NVIDIA_API_KEY="$NVIDIA_API_KEY" \
  -v "$HOME/.nammy-cli:/root/.nammy-cli" -v "$PWD:/work" -w /work node:22-bookworm \
  bash -lc 'curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash && nammy'
```
- **Hardware & Robotics**: `nammy hardware [--json]` detects Jetson model, L4T/JetPack/CUDA stack, thermals, throttling, and CSI/I2C/SPI/UART/CAN interfaces alongside `nammy robotics` (ROS 2, URDF, MuJoCo, Isaac Sim).

### 10. Android / Termux
```bash
pkg update -y && pkg install -y curl nodejs-lts
curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash
```
- **Package manager**: auto-detects `pkg`; installs lightweight **`edge-tts`-only** voice (Termux lacks prebuilt `ctranslate2` wheels — set `GROQ_API_KEY` / `OPENAI_API_KEY` for Whisper STT).
- **Open & Desktop**: uses `termux-open` for files/links; GUI desktop mouse/window control is unavailable on headless Android shells.

**Node.js:** 20 · 22 · 24 (any ≥ 18 works) · **Shell note:** prefers `bash` and falls back to `/bin/sh` elsewhere. Install Node via `apt`/`pacman`/`brew`/`winget` or [nodesource](https://github.com/nodesource/distributions).

---

## ⍰ Troubleshooting & FAQ

- **Why is `/nammy` silent or showing `edge-tts` unreachable?** `v2.6.0` refuses to silently fall back to robotic Windows SAPI/David or `espeak-ng` so you always hear one consistent Microsoft Neural voice (`en-US-BrianMultilingualNeural`). Check internet access and `nammy voice status`, run `nammy voice setup` if missing, or explicitly opt into OS speech with `NAMMY_ALLOW_SYSTEM_TTS=1`.
- **`nammy-cli update` says another copy is earlier on PATH?** Remove the duplicate copy reported in the warning (or put `~/.local/bin` first on `PATH`) so updates take effect everywhere.
- **Want a tiny install without voice packages?** Re-run `install.sh` with `--core` (`~1.1 MB` download / `~3.6 MB` disk) or set `$env:NAMMY_SKIP_VOICE='1'` before `install.ps1`.
- **How do I cleanly remove `nammy-cli`?** Run `nammy-cli uninstall --dry-run` to preview, `nammy-cli uninstall` to remove app + shims (keeps `~/.nammy-cli` and all project files), or `nammy-cli uninstall --purge` to wipe config/cache/voice-env too.
- **Is `nammy-cli` safe on Raspberry Pi, Jetson, Kali, BlackArch, or low-RAM laptops?** Yes — ARMv6/ARMv7/Alpine `musl`/Termux/`<1 GB` RAM automatically switch to lightweight `edge-tts`-only voice mode, and `setup` discloses storage/RAM before installing any optional pack.
- **Does `nammy-cli` hijack my physical mouse?** No — default mode is background app-scoped Ghost Cursor + UIA/PostMessage. Physical mouse/keyboard control (`allowForegroundControl`) is **OFF by default** and asks once per session.

### Recent Releases

| Version | Highlights |
|---|---|
| **`v2.6.1`** | Settings **Connect API key & base URL** wizard (15 presets incl. AIMLAPI, one-paste `curl` parser, masked input, live `/models`, connection test, DPAPI/`0600` storage) & **Issue #11** BlackArch/Arch Linux PATH fix (`.bash_profile`, `fish`, cached-sudo `/usr/local/bin`, immediate reload hint) |
| **`v2.6.0`** | Persistent warm `edge_tts_worker.py` (`en-US-BrianMultilingualNeural`, zero dual-voice overlap, zero auto SAPI/pytts fallback), `afftdn -25dB` + `550ms` turn-taking, cached `hasCmd` + Linux Wayland/X11 parity, full cross-OS `nammy-cli uninstall`, plus all `v2.5.7`/`v2.5.8` upgrades |
| **`v2.5.8`** | Upfront Storage & Installation Plan + free-disk check, quiet logged installs (`--core`/`--dry-run`/`--verbose`), legacy `.git` migration, DSH-parity per-app consent & `allowForegroundControl` OFF by default |
| **`v2.5.7`** | Bulletproof Windows `safe-overlay` self-updater (`retryFs`, `repairUserShims`, native `ZipFile` extract, stale sibling cleanup) |
| **`v2.5.6`** | Cross-OS `BAD_APP_EXE_RE` filter inside `scanAllDrivesForExes()` (skips uninstallers/setup stubs on every OS) |
| **`v2.5.5`** | Multi-drive `setup.js` CAD probes & `bash.js` silent `winget`/`choco`/`apt` CAD reinstall guards |
| **`v2.5.4`** | All-drive portable EXE scanner, deep `findBlender()` (beats broken stubs), Windows `Uninstall` v3 index & `.blend`/`.lnk` auto-recovery |

---

## § Copyright, Ownership & Security

**© 2026 Naman Harshwal, Developer & Manager. All rights reserved.**

- **Author & Owner:** [Naman Harshwal](https://github.com/namanharshwal) — Developer & Manager (`ethicalrobotics@gmail.com`)
- **License:** Proprietary license (free-tier BYOK use of official unmodified releases permitted; no redistribution, modification, resale, or reverse engineering) — see [LICENSE](LICENSE)
- **Trademark & Attribution Notice:** [NOTICE](NOTICE)
- **Security Policy & Checksums:** [SECURITY.md](SECURITY.md) (private vulnerability reporting, SHA-256 verification, `integrity.sig`, `.github/CODEOWNERS`)
- **Citation Metadata:** [CITATION.cff](CITATION.cff)

## ⇄ Links

[Repository](https://github.com/namanharshwal/nammy-cli-releases) ·
[Issues](https://github.com/namanharshwal/nammy-cli-releases/issues) ·
[Releases](https://github.com/namanharshwal/nammy-cli-releases/releases) ·
[Security](SECURITY.md) ·
[Owner (@namanharshwal)](https://github.com/namanharshwal)

<div align="center">

**◈ ⟡ If nammy-cli saves you time, bookmark and share it with your team. ⟡ ◈**

</div>
