<div align="center">

<img src="logo.png" alt="nammy-cli — Robotics Cyber Arm CLI" width="260"/>

# nammy-cli

**The agentic CLI that works while you think.**

Give it a task in plain language — it plans, executes, verifies, and delivers.
On your machine. With your models. Across every OS and chip you own.

[![Release](https://img.shields.io/badge/release-v2.1.0-6C63FF.svg)](https://github.com/namanharshwal/nammy-cli-releases/releases/latest)
[![Version](https://img.shields.io/badge/version-2.1.0-6C63FF.svg)](https://github.com/namanharshwal/nammy-cli-releases)
[![License](https://img.shields.io/badge/license-Commercial-red.svg)](LICENSE)
[![Node](https://img.shields.io/badge/node-18%2B-339933.svg)](https://nodejs.org/)
[![Platforms](https://img.shields.io/badge/Win%20%7C%20macOS%20%7C%20Linux%20%7C%20ARM64-blue.svg)](#-verified-platforms)

[Connect a Model](#-connect-a-model) · [Commands](#-command-reference)

</div>

---

## What is nammy-cli?

nammy-cli is an **agentic terminal assistant**. You describe an outcome — it plans,
uses **94 registered tools** and **18 built-in engineering/robotics/media/docs/web skills** (files,
shell, git, docker, databases, cloud CLIs, **legacy & modern full-stack web + mobile/desktop apps**,
**4-phase Architect → Build → Verify → Fix swarm coding**, **patents & IEEE/ACM/arXiv research papers
with `.docx`/`.tex`/`.bib`/`.html` export**, **scholarly Research Orchestrator (arXiv, CrossRef,
OpenAlex, PubMed + DOI verification)**, **CapCut/Canva/Premiere-style video & photo editing**,
**Freefall/Skydive visual desktop control**, **terminal voice commands (STT/TTS)**,
**full process management**, Universal CAD/CAE/EDA/3D, **Isaac Sim / MuJoCo / ROS 2 robotics**,
browser, subagents, workflows), checks its own work, and iterates until the job is done.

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

## ✨ Why nammy-cli

| | |
|---|---|
| 🧠 **Truly agentic** | Plans → acts → observes → verifies → iterates until done (`/goal`, `/boost`, `/swarm`, `/verify fix`) |
| 🎬 **Media Studio (Video & Photo)** | Local FFmpeg + Pillow editing (`/media`, `/video`, `/photo`, `nammy media`): trim, concat, 9:16 Reels/Shorts blur-pad, speed, color grading, titles, `.srt` subtitles, audio mastering (`-16 LUFS`), GIFs, slideshows, animated title-card MP4, photo edits, plus BYOK AI image/video gen |
| 🪂 **Freefall / Skydive desktop agent** | Warm persistent Windows daemon, fast PNG/JPEG screen-vision, **UI Automation `ui-tree`**, click-through glowing **on-screen overlays & pre-click reticles**, **`Ctrl+Space` global push-to-talk live mode** (`/skydive live`), **hard GUI Safety Gate** (blocks passwords/payments/risky hotkeys), **mouse-move takeover auto-pause**, redacted audit log & **built-in MCP stdio server** (`nammy mcp serve`) |
| 🎙️ **Terminal voice commands** | Built-in speech-to-text & TTS (`/voice`, `/speak`, `/voice auto`) — offline Windows `System.Speech`, plus macOS/Linux Whisper & `say`/`espeak-ng` |
| ⌨️ **Live steering dock** | Persistent pinned bottom textbox — echoes submitted prompts clearly in history and lets you type, steer, switch modes (`Shift+Tab`), or queue `/model` (`Alt+M`) **while the agent is running** |
| 🔌 **Smart multi-model routing** | NVIDIA Build, OpenAI, Claude, Gemini, Groq, OpenRouter, Ollama — SSE streaming across all 3 dialects + `/router` auto-picks the fastest healthy live model per task |
| 🎨 **Canvas, presets & deep research** | `/canvas` builds & opens live interactive HTML/JS artifacts in your browser, `/deep-research` synthesizes cited reports, `/preset` switches tuned profiles (`coder`, `cad`, `robotics`, `skydive`, `speed`, `deep`, `writer`) |
| 🎨 **56 themes + 21 display fonts** | Full-terminal truecolor themes (`/theme`, restored cleanly on exit) + **21 Unicode display font presets** (`/font`: Serif Bold/Italic, Sans Bold/Italic, Script, Gothic Fraktur, Double-Struck, Monospace, Small Caps, Bubble, Wide, Cyber, Tech, Minimal, Retro) + 14 recommended OS TTF fonts |
| ✨ **Live `/` palette & prompt coach** | Instant themed `/` command autocomplete with work previews, **real-time inline ghost text + Prompt Suggestions bar** (`Tab` accept · `Alt+S` cycle · `→` accept ghost), `/suggest`, `/enhance`, and **bracketed multi-line paste chips** |
| 🔌 **Connect to ANY IDE / AI app** | Built-in **MCP stdio server** (`nammy mcp serve [--all]`) + 1-command **`nammy ide setup <vscode\|cursor\|windsurf\|claude\|cline\|continue\|zed\|all>`** — invoke CAD, Discovery, Skydive, Robotics, Media & Docs directly inside your editor |
| 🧠 **Adaptive RL policy & 3× Ctrl+C** | Background contextual-bandit learner (`/rl status \| train \| best`) improves local model selection & injects distilled failure lessons (does not retrain remote LLM weights). `Ctrl+C` cancels the running task on press 1 and exits cleanly on 3 consecutive presses |
| 🏗️ **Universal CAD / CAE / EDA / 3D** | SolidWorks (auto real Python 3 + `pywin32` setup), Siemens NX (live interactive GUI bridge + lossless Parasolid `.x_t` export), **full ANSYS v241 Workbench & multi-physics** (`/ansys`: APDL static/modal/buckling/harmonic/transient/thermal/contact, Fluent CFD RANS/CHT/VOF, CFX, CFD-Post, **Discovery 2024 R1 GPU Explore `--run-script` + `-o -f DisableHomePage` + `discovery_import_flow`**, Icepak, SystemCoupling FSI, optiSLang, Aqwa, ACP, Additive, Motion, FENSAP-ICE, EnSight, DPF), **SIMULIA Abaqus**, AutoCAD, Fusion 360, Inventor, FreeCAD, Blender, OpenSCAD, KiCad, CATIA, Creo, Rhino, COMSOL, SALOME, Inkscape + pure-Python Mesh/2D (`app="auto"`) |
| 🤖 **Robotics Sims & Edge SBC ready** | **NVIDIA Isaac Sim**, Isaac Lab, **MuJoCo** (MJCF gen/validate), Gazebo, Webots, CoppeliaSim, RViz 2, Foxglove, PlotJuggler, MATLAB/Simulink, ROS 2 scaffolding, URDF/SDF validation, FK/IK/PID/torque math, Raspberry Pi & Jetson |
| 🧰 **94 tools & 18 built-in skills** | Files, atomic edits, full process manager (`/ps`, `/top`, kill tree, priority, launch), background tasks, cron/timers, git, docker, SQL/NoSQL, cloud CLIs, MCP, plugins, subagents, team board, artifacts, browser reader |
| 🌐 **Full-stack web & apps (old + modern)** | **23 built-in scaffolds**: `static-web`, `jquery-bootstrap`, `lamp-php`, `flask`, `django`, `express`, `fastapi`, `react`, `vue`, `sveltekit`, `nextjs`, `fullstack-ts`, `graphql-api`, `websocket-chat`, `pwa`, `react-native-expo`, `flutter`, `electron`, `tauri` (+ `node`, `python`, `rust`, `go`) |
| ⬡ **Self-verifying Swarm Coding** | 7 built-in roles (`architect`, `coder`, `verifier`, `cad`, `writer`, `orchestrator`, `research`) — `/swarm` runs parallel Architect + Risk Analysis → Build → Independent QA Verify → Targeted Fix |
| 📄 **Document & Research Orchestrator** | **16 doc types** (`/patent`, `/paper`, `/article`, `/doc`, `nammy-cli docs`): USPTO/EPO/PCT patent drafts + deterministic claim/abstract/antecedent-basis validator, IEEE/ACM/arXiv/Springer/Nature IMRaD papers + BibTeX/ref validator, pure-JS `.docx`/`.tex`/`.bib`/`.html` export, plus `/orchestrate` parallel search across **arXiv, CrossRef, OpenAlex, PubMed** with live DOI verification |
| 📂 **Reads any file + vision** | Code, PDF, DOCX, PPTX, XLSX, ODT/ODS/ODP, **Jupyter `.ipynb`**, media metadata, hex binaries, and images (base64 auto-forwarded to vision models) |
| 💾 **Local history & snapshots** | Full chat DB with `/history` switcher (`Ctrl+R` rename, resume, fork, search) + git-free `/snapshot` save/restore for **any** folder |
| 🆓 **Free-tier BYOK ready** | Pair it with free API tiers (NVIDIA Build, Groq, OpenRouter `:free`, Gemini) — or go 100% offline with Ollama |
| 🖥️ **Runs everywhere** | Windows 7–11, macOS (Intel & Apple Silicon), Ubuntu, Kali, BlackArch/Arch, WSL, Termux, Raspberry Pi, NVIDIA Jetson |
| 🔒 **Local-first keys** | Keys come from env vars or `nammy login <provider>` (stored locally in `~/.nammy-cli/auth.json` with mode `0600`) — never committed, never logged |

---

## 📦 Install

**One-line user-space install** (zero `sudo`, zero Admin, zero `E404`/`EACCES` — works on Ubuntu, Kali, BlackArch, macOS, Windows, WSL, Termux):

**Ubuntu / Kali / BlackArch / macOS / WSL / Termux:**
```bash
curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash
```

**Windows 7/8/10/11 PowerShell:**
```powershell
irm https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.ps1 | iex
```

**Update anytime (git checkouts & public release installs):**
```bash
nammy-cli update
```

Windows installer automatically sets up Node.js, checks for real Python 3 (skipping Microsoft Store stubs), installs Python 3.12 via `winget` when missing, and installs `pywin32`, `pillow`, and `numpy` for SolidWorks/CAD/Mesh automation.

Prebuilt binaries & checksums are published under [Releases](https://github.com/namanharshwal/nammy-cli-releases/releases/latest) (`nammy-cli-dist.tar.gz`, `nammy-cli-dist.zip`, `SHA256SUMS.txt`).

Verify:

```bash
nammy --version
nammy --help
nammy doctor
```

---

## 🚀 60-Second Start (NVIDIA Build — Free Tier & Live Models)

```bash
# 1. Guided browser login — auto-opens https://build.nvidia.com with step-by-step
#    signup/API-key instructions, saves key (0600), syncs & probes live models!
nammy login nvidia

# 2. Launch the Crystal-Prism Workbench directly (`nammy chat` still works as alias)
nammy-cli --stream
```

*(Pass `--no-browser` or `--skip-probe` to `nammy login nvidia` anytime.)*

Inside chat try `/skydive <task>`, `/voice`, `/preset`, `/canvas <topic>`, `/orchestrate <topic>`, `/patent <title>`, `/paper <title>`, `/deep-research <topic>`, `/model`, `/router on`, `/effort`, `/settings`, `/history`, `/dashboard`, `/verify [fix]`, `/snapshot`, `/doctor --deep`, `/grill-me`, `/goal <task>`, `/swarm <task>`, `/arena <prompt>`, `/cad`, or `!git status`.
Get a free API key at [build.nvidia.com](https://build.nvidia.com) and run `nammy login nvidia`.

> Note: `nammy-cli` maximizes free-tier efficiency (smart routing, trimmed tool payloads, auto-compaction, output continuation across calls, automatic failover across live models). Provider-side rate limits, account availability, and credits are always controlled by NVIDIA Build.

---

## 🤖 Connect a Model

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

### 🆓 Free endpoints

| Provider | Endpoint | Key env | Get a key |
|---|---|---|---|
| **NVIDIA Build** | `https://integrate.api.nvidia.com/v1` | `NVIDIA_API_KEY` | [build.nvidia.com](https://build.nvidia.com) — free credits |
| **Groq** | `https://api.groq.com/openai/v1` | `GROQ_API_KEY` | [console.groq.com](https://console.groq.com) — free tier |
| **OpenRouter** | `https://openrouter.ai/api/v1` | `OPENROUTER_API_KEY` | [openrouter.ai](https://openrouter.ai) — models tagged `:free` |
| **Google AI Studio** | `https://generativelanguage.googleapis.com/v1beta` | `GEMINI_API_KEY` | [aistudio.google.com](https://aistudio.google.com) — free tier |
| **Ollama** 🏠 | `http://localhost:11434/v1` | `OLLAMA_API_KEY` *(set any value)* | [ollama.com](https://ollama.com) — 100% local, offline |
| **LM Studio** 🏠 | `http://localhost:1234/v1` | `LMSTUDIO_API_KEY` *(set any value)* | [lmstudio.ai](https://lmstudio.ai) — 100% local, offline |

> 🏠 **Fully offline:** Ollama and LM Studio run models on your own machine —
> ideal for Jetson, Raspberry Pi, and air-gapped environments. Local servers
> don't issue keys, so set the env var to any placeholder value.

```bash
# Free — NVIDIA Build (live streaming model probe + automatic failover)
nammy model set nvidia openai-compatible https://integrate.api.nvidia.com/v1 nvidia/nemotron-3.5-super-vl-120b-a12b NVIDIA_API_KEY

# Free — Groq (blazing fast)
nammy model set groq openai-compatible https://api.groq.com/openai/v1 llama-3.3-70b-versatile GROQ_API_KEY

# Free — OpenRouter (pick any model tagged ":free")
nammy model set openrouter openai-compatible https://openrouter.ai/api/v1 meta-llama/llama-3.3-70b-instruct:free OPENROUTER_API_KEY

# Free — Google AI Studio
nammy model set gemini gemini https://generativelanguage.googleapis.com/v1beta gemini-2.5-flash GEMINI_API_KEY

# Free & offline — Ollama
nammy model set ollama openai-compatible http://localhost:11434/v1 llama3.2 OLLAMA_API_KEY
```

### 💳 Paid endpoints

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

> 💡 Model names change often — copy the exact model ID from your provider's catalog.
> Manage everything with `nammy model list`, `nammy model use <name>`, `nammy model remove <name>`,
> and override per-run with `nammy --model <name> "task"`.

---

## 🎯 Use Cases

**💻 Write & refactor code**
```bash
nammy "add input validation to src/api/users.js and update the tests"
nammy "convert this project's callbacks to async/await"
```

**🐳 DevOps & infrastructure**
```bash
nammy docker ps
nammy "write a docker-compose.yml for postgres, redis and my app, then verify it"
nammy deploy docker
nammy monitor system
```

**🌿 Git workflows**
```bash
nammy git status
nammy git commit "feat: add streaming chat"
nammy github create-issue --owner me --repo my-repo --title "Bug report"
```

**🗄️ Data & databases**
```bash
nammy db list
nammy db query --query "SELECT * FROM users LIMIT 5" --connect sqlite:///app.db
nammy "design a schema for a multi-tenant billing system and write the migration"
```

**🌐 Research & automation**
```bash
nammy "compare the top 3 JS task runners and write a summary to report.md"
nammy curl https://api.github.com/zen
nammy webhook send deploy '{"status":"success"}'
```

**🤖 Everyday automation**
```bash
nammy task add "nightly-backup" "0 2 * * *" "nammy backup create nightly"
nammy ssh exec --host myserver --user root --command "df -h"
nammy lint src/ --fix && nammy test
```

**💬 Interactive Workbench & Live Steering**
```bash
nammy-cli
# startup menu: start new chat, open previous chat, pick a theme, OR open settings!
# (or pass flags directly: nammy-cli --stream · nammy-cli --resume <id> · nammy chat)
# inside the session (pinned bottom textbox lets you steer live while busy!):
#   /model · /router on · /effort · /verify [fix] · /snapshot · /history (Ctrl+R)
#   /grill-me · /goal · /swarm · /arena · /doctor --deep · /cad · /exit
# hotkeys: Alt+M (model picker) · Shift+Tab (mode) · Ctrl+O (expand) · Esc×2 (stop)
```

**🏗️ Universal CAD / CAE / EDA / 3D**
```bash
nammy cad status                              # discover every installed suite
nammy cad nx live mini_drone.py               # watch Siemens NX build & edit live
nammy cad fusion script bracket.py            # install script + manifest (Shift+S)
nammy cad open part.dwg                       # auto-routes by extension or imports
```

---

## ⌨️ Command Reference

| Area | Commands |
|---|---|
| **Agent** | `nammy "task"` · `nammy chat [--stream]` · `nammy --model <name> "task"` |
| **Models & Routing** | `nammy model list\|set\|use\|remove` · `nammy login nvidia` · `nammy nvidia sync\|test\|status` · `/router [on\|off\|status]` |
| **Quality & Safety** | `/verify [fix]` · `/snapshot [save\|list\|restore]` · `/rewind` · `/undo` · `/doctor [--deep]` · `/diff` · `/review` |
| **Media Studio** | `nammy media\|video\|photo <action>` · `/media` · `/video` · `/photo` (trim, concat, 9:16 Reels, color grade, subtitles, audio, GIF, slideshow, title-card, photo-edit, image/video gen) |
| **Desktop, Process & Voice** | `nammy desktop <action>` · `/skydive <task>` · `/ps`, `/top` (inspect/kill tree/priority/launch) · `nammy voice` · `/voice [listen\|auto\|off]` · `/speak` |
| **Power Modes** | `/preset [list\|use <name>]` · `/canvas <topic>` · `/deep-research <topic>` · `/login [nvidia\|gemini\|groq\|claude]` |
| **CAD / CAE / Robotics Sims** | `nammy cad status\|validate\|live\|script\|open\|export` · `nammy robotics sim-status\|gen-mujoco\|gen-isaac\|launch-sim\|validate` · `/isaac` · `/mujoco` · `nammy hardware [--json]` |
| **History & State** | `nammy history list\|last\|show\|search\|rename\|tag\|fork` · `/history` (`Ctrl+R` rename) · `/resume` · `/pin` · `/memory` |
| **Code** | `nammy lint [--fix]` · `nammy test [--watch]` · `nammy build [--prod]` |
| **Git & GitHub** | `nammy git <subcommand>` · `nammy github <action>` |
| **Ops** | `nammy docker <action>` · `nammy pkg <action>` · `nammy db <action>` · `nammy ssh <action>` · `nammy apps <action>` |
| **Ship** | `nammy deploy <target>` · `nammy monitor <target>` · `nammy ci status` |
| **Setup & Extras** | `nammy init` · `nammy config` · `nammy dotenv` · `nammy secret` · `nammy scaffold` · `nammy webhook` · `nammy task` · `nammy backup` · `nammy health` · `nammy metrics` |

**Extend further with plugins (`nammy plugin`), MCP servers (`nammy mcp`), and native IDE integration (`nammy ide`)** — connect `nammy-cli` into any editor or connect any external tool into `nammy-cli`.

---

## 🔌 Connect to VS Code, Cursor, Windsurf, Claude, Cline, Continue, Zed, JetBrains & Neovim

`nammy-cli` ships a built-in **MCP (Model Context Protocol, 2024-11-05) stdio server** (`nammy mcp serve`). Connect it in **one command** to give VS Code Copilot Agent, Cursor, Windsurf, Claude Desktop, Cline, Continue.dev, Zed, JetBrains, or Neovim full access to `nammy-cli`'s CAD/CAE (`nx`, `solidworks`, `ansys`, `abaqus`), Skydive desktop control (`desktop click-element` / `ui-tree` / screenshots), Robotics (`isaac`, `mujoco`, `ros2`), Media Studio, Process Manager, Hardware, History, and Filesystem tools!

### 1. One-command auto-setup (merges safely, writes `.nammy.bak` backup)

```bash
# Check which IDEs are already linked
nammy ide status

# Auto-configure individual IDEs (or ALL at once!)
nammy ide setup vscode              # VS Code User mcp.json (add --workspace for .vscode/mcp.json)
nammy ide setup cursor              # ~/.cursor/mcp.json
nammy ide setup windsurf            # ~/.codeium/windsurf/mcp_config.json
nammy ide setup claude              # Claude Desktop config
nammy ide setup cline               # VS Code Cline / Roo Code
nammy ide setup continue            # Continue.dev (VS Code / JetBrains)
nammy ide setup zed                 # Zed Editor context_servers
nammy ide setup all                 # Configure all supported IDEs in one shot!

# Expose ALL 94 tools (default exposes the 16 core engineering/OS/CAD/robotics tools):
nammy ide setup vscode --all
```

### 2. Copy-paste configs for any other editor / CLI

```bash
nammy ide config claude-code        # prints: claude mcp add nammy-cli -- nammy mcp serve
nammy ide config codex              # prints TOML snippet for Codex CLI
nammy ide config neovim             # prints Lua table for mcphub.nvim / avante.nvim
nammy ide config vscode --all       # prints JSON snippet with all 94 tools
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

## 🛠️ Complete Feature & Workflow Reference

| Capability | Quick Command / Example |
|---|---|
| **Live `/` command palette** | Type `/`, `/mod`, `/sky`, `/cad`, etc. → `↑`/`↓` move · `Tab` fill + preview · `Enter` run · `Esc` close |
| **Live prompt suggestions & ghost text** | Type `drone`, `cup`, `ansys`, `debug`, `video`, `patent` → `Tab` accept · `Alt+S` cycle · `→` accept ghost · `/suggest` · `/enhance <draft>` |
| **Multi-line paste chips** | Bracketed paste (`\x1b[200~`…`\x1b[201~`) + legacy burst coalescing collapses huge pastes into `[Pasted N lines · size]` until you hit `Enter` |
| **Full chat history + commands** | `/history` (`Ctrl+R` rename, Enter switch) & `/resume` load the **full untruncated timeline** with interleaved slash/shell commands & tool calls |
| **Siemens NX 2007 live + generators** | `cad generate app="nx" template="nx_mini_drone"\|"nx_modern_cup"` → `validate` → `live` (single watertight solid + `.prt`, lossless `.x_t`, `.stl`) |
| **ANSYS Discovery 2024 R1 + v241 suite** | `discovery_drone_airflow` (cavity cut + inlet/outlet + MRF probe/rollback), `discovery_import_flow`, `discovery_cup_flow`, APDL, Fluent, CFX, Workbench |
| **Skydive / Freefall desktop control** | `/skydive live` (`Ctrl+Space` hotkey), sticky window tracking, atomic **`desktop click-element`**, DPI screenshots, vision-model honesty guard, `/skydive resume` |
| **56 themes + 21 display fonts** | `/theme` (full-terminal truecolor, zero exit residue) + `/font` (21 Unicode display styles + 14 OS TTF recommendations) |
| **3× `Ctrl+C` & Adaptive RL** | `Ctrl+C` cancels active task on press 1, exits cleanly on 3 consecutive presses; `/rl status\|train\|best` learns local routing & failure hints |
| **Full-stack web/apps & Swarm** | 23 legacy + modern scaffolds (`static-web` → `nextjs`, `flutter`, `tauri`, `electron`) + `/swarm` 4-phase build/verify/fix |
| **Patents, Papers & Research** | 16 doc types (`/patent`, `/paper`, `/article`, `/doc` → `.docx`/`.tex`/`.bib`/`.html`) + `/orchestrate` (arXiv/CrossRef/OpenAlex/PubMed + live DOI check) |
| **Media Studio & Robotics Sims** | `/media`, `/video`, `/photo` (FFmpeg/Pillow) + `/isaac`, `/mujoco`, ROS 2, URDF/SDF, FK/IK/PID, Raspberry Pi & Jetson |

---

## 🔒 Privacy, Hardening & Reverse-Engineering Protection

- **Two-repo privacy model:** source code lives in a **private** repository; the **public** distribution repository contains only `README.md`, `logo.png`, legal/security files, OS installers, and prebuilt minified release archives + `SHA256SUMS.txt`.
- **Distribution hardening:** releases are built with `scripts/build.js` + `scripts/obfuscate.js` (comment/whitespace stripping, syntax check with automatic rollback, runtime smoke test, and SHA-256 `integrity.sig`).
- **Honest security note:** no client-side JavaScript (even minified or obfuscated) can be made **100% impossible** to inspect by a determined reverse engineer with a debugger. Keep truly confidential IP, license-signing private keys, or paid backend workflows on a **remote server API** (never inside the distributed CLI archive).
- **Commercial licensing & payment flow:** free-tier BYOK use of unmodified official releases is supported today. Paid tiers or QR/UPI checkout gateways should **verify payments server-side** (e.g., Razorpay/Stripe/Lemon Squeezy webhook → signed license key / short-lived download token), never via a hardcoded static QR link inside a public installer script that users could bypass.

---

## 🔐 API Keys & Security

- Keys come from **environment variables** or `nammy login <provider>`, which stores them locally in `~/.nammy-cli/auth.json` (mode `0600`) — never committed and never logged
- Conversations, tool logs, and snapshots stay strictly local under `~/.nammy-cli/`
- Built-in guards block destructive commands; risky operations ask first (skipped only in explicit `/auto` mode)
- `nammy doctor` (or `/doctor --deep` in chat) verifies your whole setup, live model health, CAD suites, robotics stack, and DB in one command
- **Note on npm & commercial use**: `nammy-cli` is distributed as prebuilt release archives via the public one-line installers above (source repository is private). It ships free under a BYOK (Bring Your Own Key) model today — contact the maintainer via GitHub Issues for commercial licensing inquiries. Third-party CAD/CAE names (SolidWorks, Siemens NX, ANSYS, AutoCAD, Fusion 360, Inventor, CATIA, Creo, Rhino, COMSOL, Abaqus) are trademarks of their respective owners; `nammy-cli` automates user-licensed installations.

---

## 🖥️ Verified Platforms

Every push is verified on real machines via CI — not just compiled, but the installed
CLI is executed end-to-end on each platform:

| | x64 | ARM64 |
|---|---|---|
| **Ubuntu** 22.04 / 24.04 / newer | ✅ | ✅ Cloud ARM · Jetson · Raspberry Pi |
| **Raspberry Pi** (Pi 1/Zero/Zero W/CM1, 2, 3, Zero 2 W, 4/400/CM4, 5/500/CM5) | — | ✅ `arm64` · plus `armv6l`/`armv7l` via `install.sh` |
| **NVIDIA Jetson** (Thor, Orin AGX/NX/Nano, Xavier AGX/NX, Nano/TX1/TX2/TK1) | — | ✅ JetPack 5/6/7 native · JetPack 4/TK1 via Docker |
| **Kali Linux** (rolling) | ✅ | ✅ |
| **BlackArch / Arch** (rolling) | ✅ | ✅ |
| **macOS** | ✅* | ✅ Apple Silicon |
| **Windows** | ✅ | ✅ Snapdragon / Surface |

<sub>*Intel Macs: GitHub has retired Intel macOS runners; nammy-cli is pure JavaScript and
installs normally on Intel Macs (`x64` is a supported target).</sub>

**Node.js:** 20 · 22 · 24 (any ≥ 18 works) · **Distro note:** nammy-cli is pure
JavaScript with zero native dependencies — if Node runs, nammy runs. Shell tools
prefer `bash` (default on Kali, BlackArch, Ubuntu) and fall back to `/bin/sh`
elsewhere. Install Node via `apt`/`pacman` or [nodesource](https://github.com/nodesource/distributions).

---

## 📄 Copyright, Ownership & Security

**© 2026 Naman Harshwal, Developer & Manager. All rights reserved.**

- **Author & Owner:** [Naman Harshwal](https://github.com/namanharshwal) — Developer & Manager (`ethicalrobotics@gmail.com`)
- **License:** Proprietary license (free-tier BYOK use of official unmodified releases permitted; no redistribution, modification, resale, or reverse engineering) — see [LICENSE](LICENSE)
- **Trademark & Attribution Notice:** [NOTICE](NOTICE)
- **Security Policy & Checksums:** [SECURITY.md](SECURITY.md) (private vulnerability reporting, SHA-256 verification, `integrity.sig`, `.github/CODEOWNERS`)
- **Citation Metadata:** [CITATION.cff](CITATION.cff)

## 🔗 Links

[Repository](https://github.com/namanharshwal/nammy-cli-releases) ·
[Issues](https://github.com/namanharshwal/nammy-cli-releases/issues) ·
[Releases](https://github.com/namanharshwal/nammy-cli-releases/releases) ·
[Security](SECURITY.md) ·
[Owner (@namanharshwal)](https://github.com/namanharshwal)

<div align="center">

**If nammy-cli saves you time, a ⭐ helps others find it.**

</div>
