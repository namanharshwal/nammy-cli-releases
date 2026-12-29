#!/usr/bin/env bash
# ============================================================================
# nammy-cli universal installer — Ubuntu, Debian, Kali, Arch/BlackArch, macOS,
# Fedora, openSUSE, Alpine, WSL, Termux, Raspberry Pi, and NVIDIA Jetson.
#
# Standard (Full + /nammy Voice):
#   curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash
#
# Lightweight Core Only (~1.1 MB download / ~4 MB disk, ~3 seconds):
#   curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash -s -- --core
#
# Flags: --core / --no-voice | --dry-run | --verbose | --uninstall [--purge] | --help
# Env  : NAMMY_SKIP_VOICE=1 | NAMMY_DRY_RUN=1 | NAMMY_VERBOSE=1 | NAMMY_INSTALL_DIR | NAMMY_BIN_DIR
# ============================================================================
set -euo pipefail

REPO_URL="${NAMMY_REPO_URL:-}"
RELEASE_TARBALL_URL="${NAMMY_RELEASE_TARBALL_URL:-}"
RELEASES_REPO="${NAMMY_RELEASES_REPO:-namanharshwal/nammy-cli-releases}"
INSTALL_DIR="${NAMMY_INSTALL_DIR:-$HOME/.local/share/nammy-cli}"
BIN_DIR="${NAMMY_BIN_DIR:-$HOME/.local/bin}"
NODE_LOCAL_DIR="${NAMMY_NODE_DIR:-$HOME/.local/share/node}"
DATA_DIR="${NAMMY_DATA_DIR:-$HOME/.nammy-cli}"
INSTALL_LOG="$DATA_DIR/install.log"

SKIP_VOICE="${NAMMY_SKIP_VOICE:-0}"
DRY_RUN="${NAMMY_DRY_RUN:-0}"
VERBOSE="${NAMMY_VERBOSE:-0}"
DO_UNINSTALL=0
DO_PURGE=0

for arg in "$@"; do
  case "$arg" in
    --core|--no-voice|--minimal) SKIP_VOICE=1 ;;
    --dry-run)                   DRY_RUN=1 ;;
    --verbose|-v)                VERBOSE=1 ;;
    --uninstall)                 DO_UNINSTALL=1 ;;
    --purge)                     DO_PURGE=1 ;;
    -y|--yes)                    ;; # non-interactive by default
    -h|--help)
      cat <<'EOF'
nammy-cli installer options:
  (default)             Install nammy-cli core + /nammy neural voice engine
  --core, --no-voice    Install nammy-cli core only (~1.1 MB download, ~4 MB disk)
  --dry-run             Show exact storage breakdown & actions without modifying disk
  --verbose             Show full apt/pip output instead of logging to ~/.nammy-cli/install.log
  --uninstall           Remove ~/.local/share/nammy-cli and ~/.local/bin/nammy{,-cli}
  --uninstall --purge   Also delete ~/.nammy-cli (config, chats, voice-env, logs)
EOF
      exit 0
      ;;
  esac
done

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  BLUE='\033[1;34m'; GREEN='\033[1;32m'; YELLOW='\033[1;33m'; RED='\033[1;31m'; DIM='\033[2m'; BOLD='\033[1m'; NC='\033[0m'
else
  BLUE=''; GREEN=''; YELLOW=''; RED=''; DIM=''; BOLD=''; NC=''
fi
info()  { printf "${BLUE}▸${NC} %s\n" "$1"; }
ok()    { printf "${GREEN}✓${NC} %s\n" "$1"; }
warn()  { printf "${YELLOW}!${NC} %s\n" "$1"; }
fail()  { printf "${RED}✗${NC} %s\n" "$1"; exit 1; }

if [ "$DO_UNINSTALL" = "1" ]; then
  info "Uninstalling nammy-cli from user space…"
  rm -f "$BIN_DIR/nammy" "$BIN_DIR/nammy-cli"
  rm -rf "$INSTALL_DIR"
  if [ "$DO_PURGE" = "1" ]; then
    rm -rf "$DATA_DIR"
    ok "Removed nammy-cli, shims, and $DATA_DIR."
  else
    ok "Removed nammy-cli and shims (kept $DATA_DIR — pass --purge to delete data/voice-env)."
  fi
  exit 0
fi

mkdir -p "$DATA_DIR"
: > "$INSTALL_LOG"

run_logged() {
  local label="$1"
  shift
  if [ "$VERBOSE" = "1" ]; then
    "$@"
    return $?
  fi
  if "$@" >> "$INSTALL_LOG" 2>&1; then
    return 0
  else
    local rc=$?
    warn "$label failed (exit $rc). Last log lines ($INSTALL_LOG):"
    tail -n 25 "$INSTALL_LOG" 2>/dev/null || true
    return $rc
  fi
}

echo ""
echo "  ╔════════════════════════════════════════════════════╗"
echo "  ║   nammy-cli — universal cross-OS installer         ║"
echo "  ╚════════════════════════════════════════════════════╝"
echo ""

# ---- detect OS, CPU, SBC (Raspberry Pi / Jetson), glibc & package manager --
OS_NAME="$(uname -s 2>/dev/null || echo unknown)"
ARCH_NAME="$(uname -m 2>/dev/null || echo unknown)"
DISTRO=""
if [ -f /etc/os-release ]; then
  DISTRO="$(. /etc/os-release && echo "${ID:-linux} ${VERSION_ID:-}")"
fi

BOARD_MODEL=""
if [ -r /proc/device-tree/model ]; then
  BOARD_MODEL="$(tr -d '\000' < /proc/device-tree/model 2>/dev/null | sed 's/[[:space:]]\+/ /g; s/^ //; s/ $//' || true)"
elif [ -r /sys/firmware/devicetree/base/model ]; then
  BOARD_MODEL="$(tr -d '\000' < /sys/firmware/devicetree/base/model 2>/dev/null | sed 's/[[:space:]]\+/ /g; s/^ //; s/ $//' || true)"
fi

IS_RPI=0
IS_JETSON=0
L4T_RELEASE=""
if [ -r /etc/nv_tegra_release ]; then
  IS_JETSON=1
  L4T_RELEASE="$(head -n 1 /etc/nv_tegra_release 2>/dev/null | sed -n 's/.*R\([0-9]\+\).*REVISION:[[:space:]]*\([0-9.]\+\).*/R\1.\2/p' || true)"
fi
if [ -n "$BOARD_MODEL" ]; then
  case "$BOARD_MODEL" in
    *Jetson*|*NVIDIA*Orin*|*NVIDIA*Xavier*|*NVIDIA*Thor*|*p3767*|*p3701*|*p3668*|*p2888*|*p3448*) IS_JETSON=1 ;;
    *Raspberry\ Pi*) IS_RPI=1 ;;
  esac
fi
if [ "$IS_JETSON" = "0" ] && [ -r /proc/cpuinfo ]; then
  if grep -qE 'BCM(2708|2709|2710|2711|2712|2835|2836|2837)|Raspberry Pi' /proc/cpuinfo 2>/dev/null; then
    IS_RPI=1
  fi
fi

TOTAL_MEM_MB=0
if [ -r /proc/meminfo ]; then
  TOTAL_MEM_KB="$(awk '/^MemTotal:/ {print $2; exit}' /proc/meminfo 2>/dev/null || echo 0)"
  TOTAL_MEM_MB=$(( ${TOTAL_MEM_KB:-0} / 1024 ))
fi

GLIBC_OK=1
GLIBC_VER=""
if [ "$OS_NAME" = "Linux" ] && command -v ldd >/dev/null 2>&1; then
  LDD_OUT="$(ldd --version 2>&1 | head -n 1 || true)"
  case "$LDD_OUT" in
    *musl*) GLIBC_VER="musl" ;;
    *)
      GLIBC_VER="$(printf '%s' "$LDD_OUT" | grep -oE '[0-9]+\.[0-9]+' | tail -n 1 || true)"
      if [ -n "$GLIBC_VER" ]; then
        GM="${GLIBC_VER%%.*}"
        GN="${GLIBC_VER#*.}"
        if [ "$GM" -lt 2 ] || { [ "$GM" -eq 2 ] && [ "$GN" -lt 28 ]; }; then
          GLIBC_OK=0
        fi
      fi
      ;;
  esac
fi

SUDO=""
if [ "$(id -u 2>/dev/null || echo 1)" != "0" ] && command -v sudo >/dev/null 2>&1; then
  SUDO="sudo"
fi

detect_pm() {
  for pm in pacman apt-get dnf zypper apk brew pkg; do
    if command -v "$pm" >/dev/null 2>&1; then echo "$pm"; return; fi
  done
  echo ""
}

node_ok() {
  command -v node >/dev/null 2>&1 || return 1
  local major
  major="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)"
  [ "$major" -ge 18 ]
}

PM="$(detect_pm)"
info "System : ${OS_NAME} ${ARCH_NAME}${DISTRO:+ ($DISTRO)}${PM:+ · pm: $PM}${GLIBC_VER:+ · libc: $GLIBC_VER}"
if [ "$IS_JETSON" = "1" ]; then
  info "Board  : ${BOARD_MODEL:-NVIDIA Jetson}${L4T_RELEASE:+ (L4T $L4T_RELEASE)}"
elif [ "$IS_RPI" = "1" ]; then
  info "Board  : ${BOARD_MODEL:-Raspberry Pi} (${ARCH_NAME})"
fi

# ---- PREFLIGHT STORAGE BREAKDOWN & FREE-DISK CHECK -------------------------
NEED_NODE=0
node_ok || NEED_NODE=1

LIGHT_VOICE=0
if [ "$ARCH_NAME" = "armv6l" ] || [ "$ARCH_NAME" = "armv7l" ] || [ "$GLIBC_VER" = "musl" ] || [ "$PM" = "pkg" ] || { [ "$TOTAL_MEM_MB" -gt 0 ] && [ "$TOTAL_MEM_MB" -lt 1024 ]; }; then
  LIGHT_VOICE=1
fi

NEED_FFMPEG=0
NEED_ARECORD=0
NEED_VOICE_PY=0
if [ "$SKIP_VOICE" != "1" ]; then
  if ! command -v ffmpeg >/dev/null 2>&1 || ! command -v ffplay >/dev/null 2>&1; then NEED_FFMPEG=1; fi
  if [ "$OS_NAME" = "Linux" ] && ! command -v arecord >/dev/null 2>&1; then NEED_ARECORD=1; fi
  VPY="$DATA_DIR/voice-env/bin/python"
  if [ "$LIGHT_VOICE" = "1" ]; then
    { [ -x "$VPY" ] && "$VPY" -c "import edge_tts" >/dev/null 2>&1; } || NEED_VOICE_PY=1
  else
    { [ -x "$VPY" ] && "$VPY" -c "import faster_whisper, edge_tts" >/dev/null 2>&1; } || NEED_VOICE_PY=1
  fi
fi

EST_DL_MB=1
EST_DISK_MB=4
NODE_NOTE="already installed (0 MB)"
if [ "$NEED_NODE" = "1" ]; then EST_DL_MB=$((EST_DL_MB + 38)); EST_DISK_MB=$((EST_DISK_MB + 236)); NODE_NOTE="~38 MB dl / ~236 MB disk"; fi

FF_NOTE="skipped (--core)"
VP_NOTE="skipped (--core)"
if [ "$SKIP_VOICE" != "1" ]; then
  if [ "$NEED_FFMPEG" = "1" ]; then
    EST_DL_MB=$((EST_DL_MB + 75)); EST_DISK_MB=$((EST_DISK_MB + 200)); FF_NOTE="~75 MB dl / ~200 MB disk"
  else
    FF_NOTE="already installed (0 MB)"
  fi
  if [ "$NEED_VOICE_PY" = "1" ]; then
    if [ "$LIGHT_VOICE" = "1" ]; then
      EST_DL_MB=$((EST_DL_MB + 4)); EST_DISK_MB=$((EST_DISK_MB + 15)); VP_NOTE="~4 MB dl / ~15 MB disk (edge-tts light mode)"
    else
      EST_DL_MB=$((EST_DL_MB + 128)); EST_DISK_MB=$((EST_DISK_MB + 450)); VP_NOTE="~128 MB dl / ~450 MB disk (faster-whisper + edge-tts)"
    fi
  else
    VP_NOTE="already installed (0 MB)"
  fi
fi

AVAIL_MB="$(df -Pm "$HOME" 2>/dev/null | awk 'NR==2 {print $4}' || echo 0)"
echo ""
printf "  ${BOLD}Storage & Installation Plan${NC}\n"
printf "    • nammy-cli core   : ~1.1 MB dl / ~3.6 MB disk  -> %s\n" "$INSTALL_DIR"
printf "    • Node.js 22 LTS   : %s\n" "$NODE_NOTE"
printf "    • ffmpeg / ffplay  : %s\n" "$FF_NOTE"
printf "    • /nammy voice env : %s\n" "$VP_NOTE"
printf "    ${DIM}• On-demand later  : Whisper STT model (~75-150 MB on first /nammy listen)${NC}\n"
printf "    ${DIM}• Optional video   : Local AI video env (~5 GB, NOT installed here)${NC}\n"
printf "    ${BOLD}Estimated total    : ~%d MB download | ~%d MB disk space${NC}" "$EST_DL_MB" "$EST_DISK_MB"
if [ "${AVAIL_MB:-0}" -gt 0 ]; then
  printf " (Free: %d MB)\n" "$AVAIL_MB"
else
  printf "\n"
fi
if [ "$SKIP_VOICE" != "1" ] && [ "$NEED_VOICE_PY" = "1" ]; then
  printf "    ${DIM}Tip for tiny 4 MB core-only install: re-run with \`--core\` (or \`NAMMY_SKIP_VOICE=1\`).${NC}\n"
fi
printf "    ${DIM}Full install log   : %s (pass --verbose to stream live)${NC}\n" "$INSTALL_LOG"
echo ""

if [ "${AVAIL_MB:-0}" -gt 0 ] && [ "$AVAIL_MB" -lt $((EST_DISK_MB + 50)) ]; then
  fail "Insufficient disk space (${AVAIL_MB} MB free, need ~$((EST_DISK_MB + 50)) MB). Free space or re-run with --core."
fi
if [ "$DRY_RUN" = "1" ]; then
  ok "Dry run complete — no changes made."
  exit 0
fi

# ---- helpers ---------------------------------------------------------------
fetch_url() {
  local url="$1"
  local out="${2:-}"
  if command -v curl >/dev/null 2>&1; then
    if [ -n "$out" ]; then curl -fsSL -H "Cache-Control: no-cache" "$url" -o "$out"; else curl -fsSL -H "Cache-Control: no-cache" "$url"; fi
  elif command -v wget >/dev/null 2>&1; then
    if [ -n "$out" ]; then wget -q --no-cache -O "$out" "$url"; else wget -q --no-cache -O- "$url"; fi
  else
    return 1
  fi
}

print_legacy_glibc_help() {
  echo ""
  warn "Your system ships glibc ${GLIBC_VER}, older than glibc 2.28 required by Node.js 18+/20+/22+."
  echo "  Recommended container launch (zero OS breakage):"
  echo "    docker run -it --rm --net=host -e NVIDIA_API_KEY=\"\$NVIDIA_API_KEY\" \\"
  echo "      -v \"\$HOME/.nammy-cli:/root/.nammy-cli\" -v \"\$PWD:/work\" -w /work node:22-bookworm \\"
  echo "      bash -lc 'curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash && nammy'"
  echo ""
}

install_node_tarball() {
  local base_url="$1"
  local arch_tag="$2"
  local index_url="${base_url}/index.json"
  local ver=""
  local tmp_dir=""
  info "Resolving latest Node.js 22 LTS tarball for linux-${arch_tag}…"
  local index_lines=""
  index_lines="$(fetch_url "$index_url" 2>/dev/null | tr -d '\r\n' | sed 's/},{/}\n{/g' || true)"
  ver="$(printf '%s\n' "$index_lines" | grep -E "\"linux-${arch_tag}\"" | grep -oE '"version":[[:space:]]*"v22\.[0-9]+\.[0-9]+"' | head -n 1 | grep -oE 'v22\.[0-9]+\.[0-9]+' || true)"
  [ -z "$ver" ] && ver="$(printf '%s\n' "$index_lines" | grep -E "\"linux-${arch_tag}\"" | grep -oE '"version":[[:space:]]*"v20\.[0-9]+\.[0-9]+"' | head -n 1 | grep -oE 'v20\.[0-9]+\.[0-9]+' || true)"
  [ -z "$ver" ] && { warn "Could not resolve Node.js binary for linux-${arch_tag}"; return 1; }
  local tarball="node-${ver}-linux-${arch_tag}.tar.gz"
  tmp_dir="$(mktemp -d 2>/dev/null || mktemp -d -t nammy-node)"
  info "Downloading ${tarball} into user space…"
  fetch_url "${base_url}/${ver}/${tarball}" "$tmp_dir/$tarball" || { rm -rf "$tmp_dir"; return 1; }
  mkdir -p "$(dirname "$NODE_LOCAL_DIR")" "$BIN_DIR"
  rm -rf "$NODE_LOCAL_DIR" && mkdir -p "$NODE_LOCAL_DIR"
  tar -xzf "$tmp_dir/$tarball" -C "$NODE_LOCAL_DIR" --strip-components=1
  rm -rf "$tmp_dir"
  ln -sf "$NODE_LOCAL_DIR/bin/node" "$BIN_DIR/node"
  [ -x "$NODE_LOCAL_DIR/bin/npm" ] && ln -sf "$NODE_LOCAL_DIR/bin/npm" "$BIN_DIR/npm"
  [ -x "$NODE_LOCAL_DIR/bin/npx" ] && ln -sf "$NODE_LOCAL_DIR/bin/npx" "$BIN_DIR/npx"
  export PATH="$BIN_DIR:$PATH"
}

prime_sudo() {
  [ -z "$SUDO" ] && return 0
  if $SUDO -n true >/dev/null 2>&1; then return 0; fi
  # Keep sudo password prompt visible even when verbose apt output is redirected to install.log
  $SUDO -v || return 1
}

install_node() {
  if [ "$OS_NAME" = "Linux" ] && [ "$ARCH_NAME" = "armv6l" ]; then
    [ "$GLIBC_OK" = "0" ] && { print_legacy_glibc_help; fail "glibc ${GLIBC_VER} too old for prebuilt Node.js."; }
    install_node_tarball "https://unofficial-builds.nodejs.org/download/release" "armv6l" && return 0
    fail "Could not install Node.js for linux-armv6l."
  fi
  if [ "$OS_NAME" = "Linux" ] && [ "$ARCH_NAME" = "armv7l" ]; then
    [ "$GLIBC_OK" = "0" ] && { print_legacy_glibc_help; fail "glibc ${GLIBC_VER} too old for prebuilt Node.js."; }
    install_node_tarball "https://nodejs.org/dist" "armv7l" && return 0
    [ "$PM" = "apt-get" ] && { prime_sudo && run_logged "apt nodejs" $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq nodejs npm || true; return 0; }
    fail "Could not install Node.js for linux-armv7l."
  fi
  if [ "$OS_NAME" = "Linux" ] && [ "$GLIBC_OK" = "0" ] && [ "$PM" != "apk" ]; then
    print_legacy_glibc_help
    fail "Upgrade OS/JetPack or use the Docker command shown above."
  fi

  case "$PM" in
    apt-get)
      info "Installing Node.js 22 LTS (quietly; log -> $INSTALL_LOG)…"
      prime_sudo || warn "sudo unavailable — trying user-space Node.js tarball fallback."
      if [ -z "$SUDO" ] || $SUDO -n true >/dev/null 2>&1; then
        run_logged "NodeSource setup" bash -c "curl -fsSL https://deb.nodesource.com/setup_22.x | $SUDO -E bash -" || true
        run_logged "apt install nodejs" $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq nodejs || true
      fi
      if ! node_ok && [ "$OS_NAME" = "Linux" ] && { [ "$ARCH_NAME" = "aarch64" ] || [ "$ARCH_NAME" = "arm64" ] || [ "$ARCH_NAME" = "x86_64" ]; }; then
        local atag="x64"; [ "$ARCH_NAME" = "aarch64" ] || [ "$ARCH_NAME" = "arm64" ] && atag="arm64"
        warn "Installing official Node.js 22 LTS linux-${atag} tarball in user space…"
        install_node_tarball "https://nodejs.org/dist" "$atag" || true
      fi
      ;;
    pacman)  prime_sudo && run_logged "pacman nodejs" $SUDO pacman -Sy --noconfirm nodejs npm ;;
    dnf)     prime_sudo && run_logged "dnf nodejs" $SUDO dnf install -y -q nodejs ;;
    zypper)  prime_sudo && run_logged "zypper nodejs" $SUDO zypper -q install -y nodejs22 || run_logged "zypper nodejs" $SUDO zypper -q install -y nodejs ;;
    apk)     prime_sudo && run_logged "apk nodejs" $SUDO apk add --no-cache nodejs npm ;;
    brew)
      run_logged "brew node" brew install node@22 || run_logged "brew node" brew install node
      [ -d /opt/homebrew/opt/node@22/bin ] && export PATH="/opt/homebrew/opt/node@22/bin:$PATH"
      [ -d /usr/local/opt/node@22/bin ] && export PATH="/usr/local/opt/node@22/bin:$PATH"
      ;;
    pkg)     run_logged "pkg nodejs" pkg install -y nodejs-lts git ;;
    *)
      if [ "$OS_NAME" = "Linux" ] && { [ "$ARCH_NAME" = "aarch64" ] || [ "$ARCH_NAME" = "arm64" ] || [ "$ARCH_NAME" = "x86_64" ]; }; then
        local atag="x64"; [ "$ARCH_NAME" = "aarch64" ] || [ "$ARCH_NAME" = "arm64" ] && atag="arm64"
        install_node_tarball "https://nodejs.org/dist" "$atag" && return 0
      fi
      fail "No supported package manager found. Install Node.js 18+ from https://nodejs.org and re-run."
      ;;
  esac
}

if node_ok; then
  ok "Node.js $(node --version) ready"
else
  install_node
  node_ok || fail "Node.js 18+ required. Install manually from https://nodejs.org and re-run."
  ok "Node.js $(node --version) installed"
fi

# ---- download & verify prebuilt release tarball ----------------------------
install_from_release_tarball() {
  local tarball_url="$1"
  case "$tarball_url" in https://*) ;; *) warn "Refusing non-HTTPS URL: $tarball_url"; return 1 ;; esac
  local tmp_dir cb_q dl_url archive sums_file stage_dir sums_url sums_dl_url archive_name actual_sha expected_sha
  tmp_dir="$(mktemp -d 2>/dev/null || mktemp -d -t nammy-rel)"
  archive="$tmp_dir/nammy-cli-dist.tar.gz"
  sums_file="$tmp_dir/SHA256SUMS.txt"
  stage_dir="$tmp_dir/stage"
  cb_q="cb=$(date +%s)"
  case "$tarball_url" in *"?"*) dl_url="${tarball_url}&${cb_q}" ;; *) dl_url="${tarball_url}?${cb_q}" ;; esac

  info "Downloading nammy-cli release (~1.1 MB)…"
  if ! fetch_url "$dl_url" "$archive"; then rm -rf "$tmp_dir"; return 1; fi

  actual_sha=""
  if command -v sha256sum >/dev/null 2>&1; then actual_sha="$(sha256sum "$archive" | awk '{print tolower($1)}')"
  elif command -v shasum >/dev/null 2>&1; then actual_sha="$(shasum -a 256 "$archive" | awk '{print tolower($1)}')"
  fi
  sums_url="$(printf '%s' "$tarball_url" | sed -E 's|/[^/?#]+(\?.*)?$|/SHA256SUMS.txt|')"
  case "$sums_url" in *"?"*) sums_dl_url="${sums_url}&${cb_q}" ;; *) sums_dl_url="${sums_url}?${cb_q}" ;; esac
  archive_name="$(basename "${tarball_url%%\?*}")"
  expected_sha=""
  if fetch_url "$sums_dl_url" "$sums_file" 2>/dev/null; then
    expected_sha="$(awk -v a="$archive_name" '$2 == a || $2 == "*"a || $2 == "nammy-cli-dist.tar.gz" || $2 == "*nammy-cli-dist.tar.gz" {print tolower($1); exit}' "$sums_file")"
  fi
  case "$tarball_url" in
    https://github.com/*)
      [ -z "$expected_sha" ] || [ -z "$actual_sha" ] && { rm -rf "$tmp_dir"; warn "Missing SHA256SUMS.txt checksum — aborting."; return 1; }
      ;;
  esac
  if [ -n "$expected_sha" ] && [ -n "$actual_sha" ] && [ "$actual_sha" != "$expected_sha" ]; then
    rm -rf "$tmp_dir"; warn "SHA-256 mismatch (expected $expected_sha, got $actual_sha). Aborting."; return 1
  fi
  [ -n "$expected_sha" ] && ok "Verified SHA-256 (${actual_sha:0:12}…)"

  if tar -tzf "$archive" | grep -qE '(^/|(^|/)\.\.(/|$))'; then
    rm -rf "$tmp_dir"; warn "Unsafe path entry detected in archive — aborting."; return 1
  fi

  mkdir -p "$stage_dir"
  tar -xzf "$archive" -C "$stage_dir" || { rm -rf "$tmp_dir"; return 1; }
  if [ ! -f "$stage_dir/bin/nammy" ] && [ -f "$stage_dir/dist/bin/nammy" ]; then
    mv "$stage_dir/dist/"* "$stage_dir/" && rmdir "$stage_dir/dist" 2>/dev/null || true
  fi
  [ -s "$stage_dir/bin/nammy" ] && [ -s "$stage_dir/package.json" ] || { rm -rf "$tmp_dir"; warn "Archive missing bin/nammy or package.json."; return 1; }
  [ -n "$actual_sha" ] && printf '%s\n' "$actual_sha" > "$stage_dir/.release-sha256" || true
  chmod +x "$stage_dir/bin/nammy"

  if [ -d "$INSTALL_DIR/.git" ]; then
    warn "Migrating legacy git checkout at $INSTALL_DIR to public release build (fixes GitHub login prompts)."
  fi

  mkdir -p "$(dirname "$INSTALL_DIR")" "$BIN_DIR"
  local backup_dir="${INSTALL_DIR}.bak.$$"
  local backed_up=0
  rm -rf "$backup_dir"
  [ -e "$INSTALL_DIR" ] && mv "$INSTALL_DIR" "$backup_dir" && backed_up=1
  if ! mv "$stage_dir" "$INSTALL_DIR" 2>/dev/null; then
    mkdir -p "$INSTALL_DIR"
    if ! cp -R "$stage_dir/." "$INSTALL_DIR/"; then
      [ "$backed_up" = "1" ] && [ -e "$backup_dir" ] && { rm -rf "$INSTALL_DIR"; mv "$backup_dir" "$INSTALL_DIR" || true; }
      rm -rf "$tmp_dir"; return 1
    fi
  fi
  if [ ! -s "$INSTALL_DIR/bin/nammy" ] || [ ! -s "$INSTALL_DIR/package.json" ]; then
    [ "$backed_up" = "1" ] && [ -s "$backup_dir/bin/nammy" ] && { rm -rf "$INSTALL_DIR"; mv "$backup_dir" "$INSTALL_DIR" || true; }
    rm -rf "$tmp_dir"; warn "Post-install verification failed — previous install restored."; return 1
  fi
  [ "$backed_up" = "1" ] && rm -rf "$backup_dir"
  rm -rf "$tmp_dir"
  ln -sf "$INSTALL_DIR/bin/nammy" "$BIN_DIR/nammy"
  ln -sf "$INSTALL_DIR/bin/nammy" "$BIN_DIR/nammy-cli"
  hash -r 2>/dev/null || true
  ok "Installed nammy-cli -> $INSTALL_DIR"
  return 0
}

ensure_path_entry() {
  ORIG_PATH="${ORIG_PATH:-$PATH}"
  GLOBAL_LINKED=0
  PATH_READY_NOW=0
  case ":$ORIG_PATH:" in *":$BIN_DIR:"*) PATH_READY_NOW=1 ;; esac
  export PATH="$BIN_DIR:$PATH"
  local line='export PATH="$HOME/.local/bin:$PATH"'
  local wrote_any=0
  for rc in "$HOME/.bashrc" "$HOME/.bash_profile" "$HOME/.zshrc" "$HOME/.zprofile" "$HOME/.profile"; do
    if [ -f "$rc" ]; then
      if grep -Fq '.local/bin' "$rc"; then
        wrote_any=1
        continue
      fi
      printf '\n# Added by nammy-cli installer\n%s\n' "$line" >> "$rc"
      wrote_any=1
    elif [ "$rc" = "$HOME/.profile" ]; then
      printf '\n# Added by nammy-cli installer\n%s\n' "$line" >> "$rc"
      wrote_any=1
    fi
  done
  # Arch/BlackArch minimal bash setups may lack ~/.bashrc until created
  if [ "$wrote_any" = "0" ] || [ ! -f "$HOME/.bashrc" ]; then
    if [ ! -f "$HOME/.bashrc" ]; then
      printf '\n# Added by nammy-cli installer\n%s\n' "$line" >> "$HOME/.bashrc"
    fi
  fi
  # Fish shell support (popular on BlackArch/Arch/macOS)
  if [ -d "$HOME/.config/fish" ] || command -v fish >/dev/null 2>&1; then
    mkdir -p "$HOME/.config/fish"
    local frc="$HOME/.config/fish/config.fish"
    if [ ! -f "$frc" ] || ! grep -Fq '.local/bin' "$frc"; then
      printf '\n# Added by nammy-cli installer\nfish_add_path "$HOME/.local/bin"\n' >> "$frc"
    fi
  fi
  # If already root or sudo is cached (e.g. pacman/apt just prompted), link into /usr/local/bin
  # so `nammy` & `nammy-cli` work IMMEDIATELY in this exact terminal without reloading PATH!
  if [ -d /usr/local/bin ]; then
    local can_usr_local=0
    local use_sudo=""
    if [ -w /usr/local/bin ]; then
      can_usr_local=1
    elif [ -n "${SUDO:-}" ] && $SUDO -n true >/dev/null 2>&1; then
      can_usr_local=1
      use_sudo="$SUDO"
    fi
    if [ "$can_usr_local" = "1" ]; then
      local ok_links=1
      for bname in nammy nammy-cli; do
        local dest="/usr/local/bin/$bname"
        if [ ! -e "$dest" ] && [ ! -L "$dest" ]; then
          $use_sudo ln -sf "$INSTALL_DIR/bin/nammy" "$dest" 2>/dev/null || ok_links=0
        elif [ -L "$dest" ]; then
          local tgt
          tgt="$(readlink "$dest" 2>/dev/null || true)"
          case "$tgt" in
            "$INSTALL_DIR"/*|*nammy-cli/bin/nammy)
              $use_sudo ln -sf "$INSTALL_DIR/bin/nammy" "$dest" 2>/dev/null || ok_links=0
              ;;
            *) ok_links=0 ;;
          esac
        else
          ok_links=0
        fi
      done
      if [ "$ok_links" = "1" ]; then
        GLOBAL_LINKED=1
        PATH_READY_NOW=1
      fi
    fi
  fi
}

if [ -z "${ORIG_PATH:-}" ]; then ORIG_PATH="$PATH"; fi
if [ -n "$RELEASE_TARBALL_URL" ]; then
  install_from_release_tarball "$RELEASE_TARBALL_URL" || fail "Failed to install from $RELEASE_TARBALL_URL"
else
  install_from_release_tarball "https://github.com/${RELEASES_REPO}/releases/latest/download/nammy-cli-dist.tar.gz" || fail "Failed to download latest release from https://github.com/${RELEASES_REPO}/releases"
fi
ensure_path_entry

# ---- /nammy voice stack (quiet, PEP-668 & ROS-isolated, --no-cache-dir) ----
VOICE_STATUS_LINE="skipped (--core — enable later via \`nammy-cli update\`)"
if [ "$SKIP_VOICE" != "1" ]; then
  need_sys=""
  command -v python3 >/dev/null 2>&1 || need_sys="$need_sys python3"
  [ "$NEED_FFMPEG" = "1" ] && need_sys="$need_sys ffmpeg"
  [ "$NEED_ARECORD" = "1" ] && need_sys="$need_sys alsa-utils"
  need_venv=0
  if command -v python3 >/dev/null 2>&1; then
    python3 -c "import venv, ensurepip" >/dev/null 2>&1 || need_venv=1
  fi
  if [ -n "$need_sys" ] || [ "$need_venv" = "1" ]; then
    info "Installing audio/voice system packages (quietly; log -> $INSTALL_LOG)…"
    if [ -z "$SUDO" ] || prime_sudo >/dev/null 2>&1; then
      case "$PM" in
        apt-get)
          apt_pkgs="$need_sys"
          [ "$need_venv" = "1" ] && apt_pkgs="$apt_pkgs python3-venv python3-pip"
          run_logged "apt voice deps" $SUDO env DEBIAN_FRONTEND=noninteractive apt-get update -qq || true
          run_logged "apt voice deps" $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq $apt_pkgs || warn "Some apt packages failed (see $INSTALL_LOG)."
          ;;
        dnf)     run_logged "dnf voice deps" $SUDO dnf install -y -q $need_sys python3-pip || true ;;
        pacman)  run_logged "pacman voice deps" $SUDO pacman -Sy --noconfirm $need_sys python-pip || true ;;
        zypper)  run_logged "zypper voice deps" $SUDO zypper -q install -y $need_sys python3-pip || true ;;
        apk)     run_logged "apk voice deps" $SUDO apk add --no-cache $need_sys py3-pip || true ;;
        brew)
          command -v python3 >/dev/null 2>&1 || run_logged "brew python" brew install python@3.12 || true
          [ "$NEED_FFMPEG" = "1" ] && run_logged "brew ffmpeg" brew install ffmpeg || true
          ;;
        pkg)     run_logged "pkg voice deps" pkg install -y python ffmpeg || true ;;
      esac
    else
      warn "Non-interactive sudo unavailable for system audio deps ($need_sys python3-venv)."
    fi
  fi

  py_pkgs="faster-whisper edge-tts"
  py_check="import faster_whisper, edge_tts"
  if [ "$LIGHT_VOICE" = "1" ]; then
    py_pkgs="edge-tts"
    py_check="import edge_tts"
  fi
  vdir="$DATA_DIR/voice-env"
  vpy="$vdir/bin/python"
  pybin=""
  for cand in python3.12 python3.11 python3; do
    if command -v "$cand" >/dev/null 2>&1; then pybin="$cand"; break; fi
  done
  if [ -n "$pybin" ]; then
    if [ ! -x "$vpy" ]; then
      info "Creating isolated voice venv ($vdir)…"
      # Strictly isolated (no --system-site-packages) so ROS/system packages never conflict!
      run_logged "create voice-env" "$pybin" -m venv "$vdir" || warn "python3 -m venv failed (see $INSTALL_LOG)."
    fi
    if [ -x "$vpy" ]; then
      if ! "$vpy" -c "$py_check" >/dev/null 2>&1; then
        info "Installing $py_pkgs (--no-cache-dir to save disk; log -> $INSTALL_LOG)…"
        run_logged "pip install $py_pkgs" "$vpy" -m pip install --no-cache-dir --no-input -q --disable-pip-version-check --upgrade $py_pkgs || warn "Voice pip install incomplete (see $INSTALL_LOG)."
      fi
    fi
  fi

  if [ -x "$vpy" ] && "$vpy" -c "$py_check" >/dev/null 2>&1 && command -v ffmpeg >/dev/null 2>&1 && command -v ffplay >/dev/null 2>&1; then
    VOICE_STATUS_LINE="READY ($py_pkgs + ffmpeg/ffplay)"
    ok "/nammy voice engine ready"
  else
    VOICE_STATUS_LINE="incomplete (see $INSTALL_LOG; \`nammy-cli update\` retries)"
    warn "/nammy voice engine incomplete (core nammy-cli works normally)."
  fi
fi

# Re-run ensure_path_entry silently if sudo got cached during apt/pacman voice install (BlackArch fix)
if [ "${PATH_READY_NOW:-0}" = "0" ] && [ -n "${SUDO:-}" ] && $SUDO -n true >/dev/null 2>&1; then
  ensure_path_entry
fi

# ---- Final verification & shadow check -------------------------------------
RESOLVED_BIN="$(command -v nammy-cli 2>/dev/null || true)"
INSTALLED_VER="$("$BIN_DIR/nammy-cli" --version 2>/dev/null | grep -E '^version ' | tail -n 1 || true)"
ACTUAL_CORE_MB="$(du -sm "$INSTALL_DIR" 2>/dev/null | awk '{print $1}' || echo 4)"
ACTUAL_VOICE_MB=0
[ -d "$DATA_DIR/voice-env" ] && ACTUAL_VOICE_MB="$(du -sm "$DATA_DIR/voice-env" 2>/dev/null | awk '{print $1}' || echo 0)"

# ---- PRINT QUICK START AT THE VERY END (never buried above pip/apt logs!) --
echo ""
echo "  ╔════════════════════════════════════════════════════╗"
printf "  ║   ${GREEN}nammy-cli installation complete!${NC}                 ║\n"
echo "  ╚════════════════════════════════════════════════════╝"
echo ""
printf "  Installed : %s (%s)\n" "$INSTALL_DIR" "${INSTALLED_VER:-verified}"
printf "  Disk used : core ~%s MB" "$ACTUAL_CORE_MB"
[ "$ACTUAL_VOICE_MB" -gt 0 ] && printf " + voice-env ~%s MB" "$ACTUAL_VOICE_MB"
printf " (log: %s)\n" "$INSTALL_LOG"
printf "  Voice     : %s\n" "$VOICE_STATUS_LINE"
if [ -n "$RESOLVED_BIN" ] && [ "$RESOLVED_BIN" != "$BIN_DIR/nammy-cli" ]; then
  warn "Another nammy-cli appears earlier on PATH: $RESOLVED_BIN"
  echo "  Run: export PATH=\"$BIN_DIR:\$PATH\" (or remove the older copy)."
fi
if [ "$TOTAL_MEM_MB" -gt 0 ] && [ "$TOTAL_MEM_MB" -le 1280 ]; then
  HEAP_MB=384; [ "$TOTAL_MEM_MB" -le 640 ] && HEAP_MB=256
  warn "Low-RAM SBC (${TOTAL_MEM_MB} MB): export NODE_OPTIONS=\"--max-old-space-size=${HEAP_MB}\""
fi
echo ""
if [ "${PATH_READY_NOW:-0}" = "0" ]; then
  printf "  ${YELLOW}⚠ Run ONCE in this terminal (or open a new terminal) so \`nammy\` is found:${NC}\n"
  echo "    export PATH=\"\$HOME/.local/bin:\$PATH\""
  echo ""
fi
printf "  ${BOLD}Quick Start${NC}\n"
echo "    1. Free NVIDIA key : https://build.nvidia.com"
echo "    2. Save key        : nammy login nvidia"
echo "    3. Sync models     : nammy nvidia sync"
echo "    4. Start chatting  : nammy"
echo ""
printf "  ${DIM}Update: nammy-cli update   |   Diagnostics: nammy doctor   |   Uninstall: nammy-cli uninstall${NC}\n"
echo ""
