#!/usr/bin/env bash
# ============================================================================
# nammy-cli universal installer — Ubuntu (all), Kali (all), BlackArch/Arch (all),
# macOS (Intel & Apple Silicon, all), Fedora, openSUSE, Alpine, WSL, Termux,
# Raspberry Pi (Pi 1/Zero/Zero W/CM1 armv6l, Pi 2/3/4 armv7l, Pi 3/4/5/CM4/CM5 arm64),
# and NVIDIA Jetson (TK1, Nano, TX1/TX2, Xavier, Orin, Thor across JetPack 4/5/6/7).
#
#   curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash
#
# Fixes both npm E404 (not yet published on npmjs.org) and npm link EACCES
# (/usr/lib/node_modules permission denied): installs cleanly into user space
# (~/.local/share/nammy-cli + ~/.local/bin/nammy) with zero sudo required.
# ============================================================================
set -euo pipefail

REPO_URL="${NAMMY_REPO_URL:-}"
RELEASE_TARBALL_URL="${NAMMY_RELEASE_TARBALL_URL:-}"
RELEASES_REPO="${NAMMY_RELEASES_REPO:-namanharshwal/nammy-cli-releases}"
INSTALL_DIR="${NAMMY_INSTALL_DIR:-$HOME/.local/share/nammy-cli}"
BIN_DIR="${NAMMY_BIN_DIR:-$HOME/.local/bin}"
NODE_LOCAL_DIR="${NAMMY_NODE_DIR:-$HOME/.local/share/node}"

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  BLUE='\033[1;34m'; GREEN='\033[1;32m'; YELLOW='\033[1;33m'; RED='\033[1;31m'; NC='\033[0m'
else
  BLUE=''; GREEN=''; YELLOW=''; RED=''; NC=''
fi
info()  { printf "${BLUE}▸${NC} %s\n" "$1"; }
ok()    { printf "${GREEN}✓${NC} %s\n" "$1"; }
warn()  { printf "${YELLOW}!${NC} %s\n" "$1"; }
fail()  { printf "${RED}✗ %s${NC}\n" "$1"; exit 1; }

echo ""
echo "  ╔════════════════════════════════════════════════╗"
echo "  ║   nammy-cli — universal cross-OS installer     ║"
echo "  ╚════════════════════════════════════════════════╝"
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

PM="$(detect_pm)"
info "System: ${OS_NAME} ${ARCH_NAME}${DISTRO:+ ($DISTRO)}${PM:+ · pm: $PM}${GLIBC_VER:+ · libc: $GLIBC_VER}"
if [ "$IS_JETSON" = "1" ]; then
  info "Board : ${BOARD_MODEL:-NVIDIA Jetson}${L4T_RELEASE:+ (L4T $L4T_RELEASE)}"
elif [ "$IS_RPI" = "1" ]; then
  info "Board : ${BOARD_MODEL:-Raspberry Pi} (${ARCH_NAME})"
fi

# ---- helpers ---------------------------------------------------------------
fetch_url() {
  local url="$1"
  local out="${2:-}"
  if command -v curl >/dev/null 2>&1; then
    if [ -n "$out" ]; then curl -fsSL "$url" -o "$out"; else curl -fsSL "$url"; fi
  elif command -v wget >/dev/null 2>&1; then
    if [ -n "$out" ]; then wget -qO "$out" "$url"; else wget -qO- "$url"; fi
  else
    return 1
  fi
}

print_legacy_glibc_help() {
  echo ""
  warn "Your system ships glibc ${GLIBC_VER}, which is older than glibc 2.28 required by official Node.js 18+/20+/22+ binaries."
  if [ "$IS_JETSON" = "1" ]; then
    warn "This is expected on NVIDIA Jetson JetPack 4.x (L4T R32 / Ubuntu 18.04: Nano, TX1, TX2, Xavier on JP4) or TK1 (Ubuntu 14.04)."
  elif [ "$IS_RPI" = "1" ]; then
    warn "This is expected on legacy Raspberry Pi OS Stretch/Jessie (upgrade to Bookworm/Bullseye if possible)."
  fi
  echo ""
  echo "  Recommended way to run nammy-cli on this device (zero OS breakage):"
  echo "    docker run -it --rm --net=host \\"
  echo "      -e NVIDIA_API_KEY=\"\$NVIDIA_API_KEY\" \\"
  echo "      -v \"\$HOME/.nammy-cli:/root/.nammy-cli\" \\"
  echo "      -v \"\$PWD:/work\" -w /work node:22-bookworm \\"
  echo "      bash -lc 'curl -fsSL https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.sh | bash && nammy chat --stream'"
  echo ""
  echo "  Alternatives:"
  echo "    • Upgrade OS (Jetson Xavier/Orin -> JetPack 5/6/7; Raspberry Pi -> Raspberry Pi OS Bookworm 64-bit)"
  echo "    • Or build Node.js 20/22 from source against local glibc"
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
  if [ -z "$ver" ]; then
    ver="$(printf '%s\n' "$index_lines" | grep -E "\"linux-${arch_tag}\"" | grep -oE '"version":[[:space:]]*"v20\.[0-9]+\.[0-9]+"' | head -n 1 | grep -oE 'v20\.[0-9]+\.[0-9]+' || true)"
  fi
  if [ -z "$ver" ]; then
    warn "Could not resolve Node.js binary for linux-${arch_tag} from ${index_url}"
    return 1
  fi

  local tarball="node-${ver}-linux-${arch_tag}.tar.gz"
  local dl_url="${base_url}/${ver}/${tarball}"
  tmp_dir="$(mktemp -d 2>/dev/null || mktemp -d -t nammy-node)"

  info "Downloading ${tarball} into user space (${NODE_LOCAL_DIR})…"
  if ! fetch_url "$dl_url" "$tmp_dir/$tarball"; then
    rm -rf "$tmp_dir"
    warn "Download failed: $dl_url"
    return 1
  fi

  mkdir -p "$(dirname "$NODE_LOCAL_DIR")" "$BIN_DIR"
  rm -rf "$NODE_LOCAL_DIR"
  mkdir -p "$NODE_LOCAL_DIR"
  tar -xzf "$tmp_dir/$tarball" -C "$NODE_LOCAL_DIR" --strip-components=1
  rm -rf "$tmp_dir"
  ln -sf "$NODE_LOCAL_DIR/bin/node" "$BIN_DIR/node"
  [ -x "$NODE_LOCAL_DIR/bin/npm" ] && ln -sf "$NODE_LOCAL_DIR/bin/npm" "$BIN_DIR/npm"
  [ -x "$NODE_LOCAL_DIR/bin/npx" ] && ln -sf "$NODE_LOCAL_DIR/bin/npx" "$BIN_DIR/npx"
  export PATH="$BIN_DIR:$PATH"
  return 0
}

# ---- ensure git (needed for GitHub source install fallback) ----------------
ensure_git() {
  command -v git >/dev/null 2>&1 && return 0
  info "Installing git…"
  case "$PM" in
    apt-get) $SUDO apt-get update -qq && $SUDO apt-get install -y git ;;
    pacman)  $SUDO pacman -Sy --noconfirm git ;;
    dnf)     $SUDO dnf install -y git ;;
    zypper)  $SUDO zypper install -y git ;;
    apk)     $SUDO apk add --no-cache git ;;
    brew)    brew install git ;;
    pkg)     pkg install -y git ;;
    *)       return 1 ;;
  esac
}

# ---- ensure Node.js >= 18 --------------------------------------------------
node_ok() {
  command -v node >/dev/null 2>&1 || return 1
  local major
  major="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)"
  [ "$major" -ge 18 ]
}

install_node() {
  # Handle Raspberry Pi ARMv6 (Pi 1, Zero, Zero W, CM1) — NodeSource does not ship armv6l
  if [ "$OS_NAME" = "Linux" ] && [ "$ARCH_NAME" = "armv6l" ]; then
    if [ "$GLIBC_OK" = "0" ]; then
      print_legacy_glibc_help
      fail "Node.js 18+ cannot use prebuilt armv6l binaries with glibc ${GLIBC_VER}."
    fi
    info "Detected ARMv6 (${BOARD_MODEL:-Raspberry Pi 1/Zero}) — using unofficial-builds linux-armv6l…"
    install_node_tarball "https://unofficial-builds.nodejs.org/download/release" "armv6l" && return 0
    fail "Could not install Node.js 22/20 for linux-armv6l. Download manually from https://unofficial-builds.nodejs.org/download/release/"
  fi

  # Handle 32-bit ARMv7 (Pi 2/3/4 32-bit OS, Jetson TK1) — NodeSource setup_22.x skips armhf
  if [ "$OS_NAME" = "Linux" ] && [ "$ARCH_NAME" = "armv7l" ]; then
    if [ "$GLIBC_OK" = "0" ]; then
      print_legacy_glibc_help
      fail "Node.js 18+ cannot use prebuilt armv7l binaries with glibc ${GLIBC_VER}."
    fi
    info "Detected ARMv7 (${BOARD_MODEL:-SBC}) — installing official linux-armv7l tarball in user space…"
    if install_node_tarball "https://nodejs.org/dist" "armv7l"; then
      return 0
    fi
    if [ "$PM" = "apt-get" ]; then
      warn "Falling back to distro apt-get nodejs…"
      $SUDO apt-get update -qq && $SUDO apt-get install -y nodejs npm || true
      return 0
    fi
    fail "Could not install Node.js for linux-armv7l. Install Node 18+ from https://nodejs.org and re-run."
  fi

  # Guard ARM64 legacy glibc (Jetson JetPack 4.x / Ubuntu 18.04 = glibc 2.27, etc.)
  if [ "$OS_NAME" = "Linux" ] && [ "$GLIBC_OK" = "0" ] && [ "$PM" != "apk" ]; then
    print_legacy_glibc_help
    fail "Upgrade OS/JetPack or run nammy-cli using the Docker command shown above."
  fi

  case "$PM" in
    apt-get)
      info "Installing Node.js 22 LTS (Ubuntu/Debian/Raspberry Pi OS/Jetson/Kali)…"
      if command -v curl >/dev/null 2>&1; then
        curl -fsSL https://deb.nodesource.com/setup_22.x | $SUDO -E bash - || true
      elif command -v wget >/dev/null 2>&1; then
        wget -qO- https://deb.nodesource.com/setup_22.x | $SUDO -E bash - || true
      fi
      $SUDO apt-get install -y nodejs || ($SUDO apt-get update -qq && $SUDO apt-get install -y nodejs npm) || true
      if ! node_ok && [ "$OS_NAME" = "Linux" ] && { [ "$ARCH_NAME" = "aarch64" ] || [ "$ARCH_NAME" = "arm64" ]; }; then
        warn "apt-get did not provide Node.js 18+ — installing official linux-arm64 tarball into user space…"
        install_node_tarball "https://nodejs.org/dist" "arm64" || true
      fi
      ;;
    pacman)
      info "Installing Node.js via pacman (Arch/BlackArch/Arch Linux ARM)…"
      $SUDO pacman -Sy --noconfirm nodejs npm
      ;;
    dnf)
      info "Installing Node.js 22 via dnf…"
      $SUDO dnf install -y nodejs || (curl -fsSL https://rpm.nodesource.com/setup_22.x | $SUDO bash - && $SUDO dnf install -y nodejs)
      ;;
    zypper)
      info "Installing Node.js via zypper…"
      $SUDO zypper install -y nodejs22 || $SUDO zypper install -y nodejs
      ;;
    apk)
      info "Installing Node.js via apk…"
      $SUDO apk add --no-cache nodejs npm
      ;;
    brew)
      info "Installing Node.js via Homebrew (macOS Intel/Apple Silicon)…"
      brew install node@22 || brew install node
      if [ -d /opt/homebrew/opt/node@22/bin ]; then
        export PATH="/opt/homebrew/opt/node@22/bin:$PATH"
      elif [ -d /usr/local/opt/node@22/bin ]; then
        export PATH="/usr/local/opt/node@22/bin:$PATH"
      fi
      ;;
    pkg)
      info "Installing Node.js via pkg (Termux)…"
      pkg install -y nodejs-lts git
      ;;
    *)
      if [ "$OS_NAME" = "Linux" ] && { [ "$ARCH_NAME" = "aarch64" ] || [ "$ARCH_NAME" = "arm64" ]; }; then
        install_node_tarball "https://nodejs.org/dist" "arm64" && return 0
      fi
      fail "No supported package manager found. Install Node.js 18+ from https://nodejs.org and re-run."
      ;;
  esac
}

if node_ok; then
  ok "Node.js $(node --version) — OK"
else
  warn "Node.js 18+ not found — installing…"
  install_node
  node_ok || fail "Node.js 18+ required. Install manually from https://nodejs.org and re-run."
  ok "Node.js $(node --version) installed"
fi

install_from_release_tarball() {
  local tarball_url="$1"
  case "$tarball_url" in
    https://*) ;;
    *) warn "Refusing insecure (non-HTTPS) release URL: $tarball_url"; return 1 ;;
  esac
  local tmp_dir=""
  tmp_dir="$(mktemp -d 2>/dev/null || mktemp -d -t nammy-rel)"
  local archive="$tmp_dir/nammy-cli-dist.tar.gz"
  local sums_file="$tmp_dir/SHA256SUMS.txt"
  local stage_dir="$tmp_dir/stage"
  local cb_q="cb=$(date +%s)"
  local dl_url="$tarball_url"
  case "$dl_url" in *"?"*) dl_url="${dl_url}&${cb_q}" ;; *) dl_url="${dl_url}?${cb_q}" ;; esac
  info "Downloading prebuilt release tarball ($tarball_url)…"
  if ! fetch_url "$dl_url" "$archive"; then
    rm -rf "$tmp_dir"
    return 1
  fi

  # Strict SHA-256 verification BEFORE extraction (never wipe existing install first!)
  local actual_sha=""
  if command -v sha256sum >/dev/null 2>&1; then
    actual_sha="$(sha256sum "$archive" | awk '{print tolower($1)}')"
  elif command -v shasum >/dev/null 2>&1; then
    actual_sha="$(shasum -a 256 "$archive" | awk '{print tolower($1)}')"
  fi
  local sums_url=""
  sums_url="$(printf '%s' "$tarball_url" | sed -E 's|/[^/?#]+(\?.*)?$|/SHA256SUMS.txt|')"
  local sums_dl_url="$sums_url"
  case "$sums_dl_url" in *"?"*) sums_dl_url="${sums_dl_url}&${cb_q}" ;; *) sums_dl_url="${sums_dl_url}?${cb_q}" ;; esac
  local archive_name=""
  archive_name="$(basename "${tarball_url%%\?*}")"
  local expected_sha=""
  if fetch_url "$sums_dl_url" "$sums_file" 2>/dev/null; then
    expected_sha="$(awk -v a="$archive_name" '$2 == a || $2 == "*"a || $2 == "nammy-cli-dist.tar.gz" || $2 == "*nammy-cli-dist.tar.gz" {print tolower($1); exit}' "$sums_file")"
  fi
  case "$tarball_url" in
    https://github.com/*)
      if [ -z "$expected_sha" ] || [ -z "$actual_sha" ]; then
        rm -rf "$tmp_dir"
        warn "Missing SHA256SUMS.txt checksum or sha256 utility — refusing unverified installation."
        return 1
      fi
      ;;
  esac
  if [ -n "$expected_sha" ] && [ -n "$actual_sha" ]; then
    if [ "$actual_sha" != "$expected_sha" ]; then
      rm -rf "$tmp_dir"
      warn "SHA-256 mismatch for $archive_name (expected $expected_sha, got $actual_sha). Aborting."
      return 1
    fi
    ok "Verified SHA-256 (${actual_sha:0:12}…)"
  fi

  # Pre-extraction path-traversal check
  if tar -tzf "$archive" | grep -qE '(^/|(^|/)\.\.(/|$))'; then
    rm -rf "$tmp_dir"
    warn "Refusing archive containing unsafe path traversal entry."
    return 1
  fi

  mkdir -p "$stage_dir"
  if ! tar -xzf "$archive" -C "$stage_dir"; then
    rm -rf "$tmp_dir"
    return 1
  fi
  if [ ! -f "$stage_dir/bin/nammy" ] && [ -f "$stage_dir/dist/bin/nammy" ]; then
    mv "$stage_dir/dist/"* "$stage_dir/"
    rmdir "$stage_dir/dist" 2>/dev/null || true
  fi
  if [ ! -f "$stage_dir/bin/nammy" ]; then
    rm -rf "$tmp_dir"
    warn "Archive extracted cleanly but bin/nammy is missing."
    return 1
  fi
  if [ -n "$actual_sha" ]; then
    printf '%s\n' "$actual_sha" > "$stage_dir/.release-sha256" || true
  fi
  chmod +x "$stage_dir/bin/nammy"

  # Safe backup + swap into INSTALL_DIR (preserves existing install on failure)
  mkdir -p "$(dirname "$INSTALL_DIR")" "$BIN_DIR"
  local backup_dir="${INSTALL_DIR}.bak.$$"
  local backed_up=0
  rm -rf "$backup_dir"
  if [ -e "$INSTALL_DIR" ]; then
    mv "$INSTALL_DIR" "$backup_dir" && backed_up=1
  fi
  if ! mv "$stage_dir" "$INSTALL_DIR" 2>/dev/null; then
    mkdir -p "$INSTALL_DIR"
    if ! cp -R "$stage_dir/." "$INSTALL_DIR/"; then
      if [ "$backed_up" = "1" ] && [ -e "$backup_dir" ]; then
        rm -rf "$INSTALL_DIR"
        mv "$backup_dir" "$INSTALL_DIR" || true
      fi
      rm -rf "$tmp_dir"
      return 1
    fi
  fi
  if [ ! -s "$INSTALL_DIR/bin/nammy" ] || [ ! -s "$INSTALL_DIR/package.json" ]; then
    if [ "$backed_up" = "1" ] && [ -s "$backup_dir/bin/nammy" ]; then
      rm -rf "$INSTALL_DIR"
      mv "$backup_dir" "$INSTALL_DIR" || true
    fi
    rm -rf "$tmp_dir"
    warn "Post-install verification failed: bin/nammy missing in $INSTALL_DIR (existing install restored)."
    return 1
  fi
  [ "$backed_up" = "1" ] && rm -rf "$backup_dir"
  rm -rf "$tmp_dir"
  ln -sf "$INSTALL_DIR/bin/nammy" "$BIN_DIR/nammy"
  ln -sf "$INSTALL_DIR/bin/nammy" "$BIN_DIR/nammy-cli"
  hash -r 2>/dev/null || true
  local resolved=""
  resolved="$(command -v nammy-cli 2>/dev/null || true)"
  if [ -n "$resolved" ] && [ "$resolved" != "$BIN_DIR/nammy-cli" ]; then
    warn "Another nammy-cli exists earlier on PATH: $resolved"
    warn "Run: export PATH=\"$BIN_DIR:\$PATH\" (or remove $resolved) so the updated binary runs."
  fi
  ok "Installed prebuilt nammy-cli into $INSTALL_DIR (zero source repo access)"
  return 0
}

# ---- install nammy-cli (user-space, zero E404, zero EACCES) ----------------
install_from_github() {
  ensure_git || fail "git is required to install from GitHub. Install git and re-run."
  mkdir -p "$(dirname "$INSTALL_DIR")" "$BIN_DIR"
  if [ -d "$INSTALL_DIR/.git" ]; then
    info "Updating existing install in $INSTALL_DIR…"
    git -C "$INSTALL_DIR" pull --ff-only || warn "Could not fast-forward; keeping current checkout."
  else
    info "Cloning nammy-cli into $INSTALL_DIR…"
    rm -rf "$INSTALL_DIR"
    git clone --depth 1 "$REPO_URL" "$INSTALL_DIR"
  fi
  chmod +x "$INSTALL_DIR/bin/nammy"
  ln -sf "$INSTALL_DIR/bin/nammy" "$BIN_DIR/nammy"
  ln -sf "$INSTALL_DIR/bin/nammy" "$BIN_DIR/nammy-cli"
  ok "Linked $BIN_DIR/nammy -> $INSTALL_DIR/bin/nammy (zero sudo, zero EACCES)"
}

ensure_path_entry() {
  case ":$PATH:" in
    *":$BIN_DIR:"*) return 0 ;;
  esac
  export PATH="$BIN_DIR:$PATH"
  local line='export PATH="$HOME/.local/bin:$PATH"'
  for rc in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.profile"; do
    if [ -f "$rc" ] && grep -Fq '.local/bin' "$rc"; then
      continue
    fi
    if [ -f "$rc" ] || [ "$rc" = "$HOME/.profile" ]; then
      printf '\n# Added by nammy-cli installer\n%s\n' "$line" >> "$rc"
    fi
  done
  warn "Added $BIN_DIR to PATH in your shell profile. Open a new shell or run: export PATH=\"\$HOME/.local/bin:\$PATH\""
}

# Prefer npm registry ONLY if the package is actually published there;
# otherwise install straight from GitHub into user space (~/.local).
NPM_PUBLISHED=0
if [ "${NAMMY_FORCE_GITHUB:-0}" != "1" ] && command -v npm >/dev/null 2>&1; then
  if npm view nammy-cli version >/dev/null 2>&1; then
    NPM_PUBLISHED=1
  fi
fi

if [ -n "$RELEASE_TARBALL_URL" ]; then
  install_from_release_tarball "$RELEASE_TARBALL_URL" || fail "Failed to download release tarball from $RELEASE_TARBALL_URL"
elif [ -n "$RELEASES_REPO" ]; then
  install_from_release_tarball "https://github.com/${RELEASES_REPO}/releases/latest/download/nammy-cli-dist.tar.gz" || fail "Failed to download latest release from https://github.com/${RELEASES_REPO}/releases"
elif [ "$NPM_PUBLISHED" = "1" ]; then
  info "Installing published nammy-cli from npm into user prefix…"
  mkdir -p "$HOME/.local"
  npm install -g --prefix "$HOME/.local" nammy-cli --no-fund --no-audit || install_from_github
else
  info "Installing directly from GitHub ($REPO_URL)…"
  install_from_github
fi

ensure_path_entry

# ---- verify ----------------------------------------------------------------
if command -v nammy >/dev/null 2>&1; then
  ok "nammy-cli ready: $(command -v nammy)"
  nammy --version >/dev/null 2>&1 || true
else
  fail "nammy binary not found on PATH. Run: export PATH=\"$BIN_DIR:\$PATH\""
fi

echo ""
printf "  ${GREEN}Installation complete!${NC}\n"
if [ "$TOTAL_MEM_MB" -gt 0 ] && [ "$TOTAL_MEM_MB" -le 1280 ]; then
  HEAP_MB=384
  [ "$TOTAL_MEM_MB" -le 640 ] && HEAP_MB=256
  echo ""
  warn "Low-RAM SBC detected (${TOTAL_MEM_MB} MB). Recommended shell setting:"
  echo "    export NODE_OPTIONS=\"--max-old-space-size=${HEAP_MB}\""
fi
echo ""
echo "  Quick start (NVIDIA Build — free tier & full live model catalog):"
echo "    1. Get your free API key at https://build.nvidia.com"
echo "    2. Save it securely (zero shell editing needed):"
echo "         nammy login nvidia"
echo "    3. Sync all live NVIDIA Build models from your account:"
echo "         nammy nvidia sync"
echo "    4. Inspect board hardware / buses / thermals:"
echo "         nammy hardware"
echo "    5. Launch the Crystal-Prism Workbench:"
echo "         nammy chat --stream"
if [ "$IS_JETSON" = "1" ]; then
  echo ""
  echo "  Jetson tip: for local offline models (Ollama / jetson-containers), run:"
  echo "    nammy model set ollama openai-compatible http://localhost:11434/v1 llama3.2 OLLAMA_API_KEY"
elif [ "$IS_RPI" = "1" ]; then
  echo ""
  echo "  Raspberry Pi tip: NVIDIA Build cloud uses almost zero RAM/CPU — great on Pi Zero/1/2/3/4/5."
  echo "    Check throttling & voltage anytime with: nammy doctor"
fi
# Mandatory /nammy hands-free voice engine setup (set NAMMY_SKIP_VOICE=1 to skip in CI/Docker)
install_voice_stack() {
  if [ "${NAMMY_SKIP_VOICE:-0}" = "1" ]; then
    return 0
  fi
  echo ""
  info "Setting up /nammy voice engine (faster-whisper + edge-tts + ffmpeg/ffplay)…"

  # 1. Ensure system Python + venv + ffmpeg (incl. ffplay) + alsa-utils (Linux)
  local need_sys=""
  command -v python3 >/dev/null 2>&1 || need_sys="$need_sys python3"
  command -v ffmpeg >/dev/null 2>&1 || need_sys="$need_sys ffmpeg"
  command -v ffplay >/dev/null 2>&1 || { case " $need_sys " in *" ffmpeg "*) ;; *) need_sys="$need_sys ffmpeg" ;; esac; }
  if [ "$OS_NAME" = "Linux" ]; then
    command -v arecord >/dev/null 2>&1 || need_sys="$need_sys alsa-utils"
  fi

  local need_venv=0
  if command -v python3 >/dev/null 2>&1; then
    python3 -c "import venv, ensurepip" >/dev/null 2>&1 || need_venv=1
  fi

  local can_sudo=0
  if [ -z "$SUDO" ]; then
    can_sudo=1
  elif $SUDO -n true >/dev/null 2>&1; then
    can_sudo=1
  elif [ -t 0 ]; then
    can_sudo=1
  fi

  if [ -n "$need_sys" ] || [ "$need_venv" = "1" ]; then
    if [ "$can_sudo" = "1" ] || [ "$PM" = "brew" ] || [ "$PM" = "pkg" ]; then
      case "$PM" in
        apt-get)
          local apt_pkgs=""
          for p in $need_sys; do apt_pkgs="$apt_pkgs $p"; done
          if [ "$need_venv" = "1" ]; then apt_pkgs="$apt_pkgs python3-venv python3-pip"; fi
          if [ -n "$apt_pkgs" ]; then
            info "Installing required audio/voice system packages:$apt_pkgs"
            $SUDO apt-get update -qq && $SUDO apt-get install -y $apt_pkgs || warn "Some apt packages failed — voice may be incomplete."
          fi
          ;;
        dnf)
          $SUDO dnf install -y $need_sys python3-pip || warn "Some dnf packages failed."
          ;;
        pacman)
          $SUDO pacman -Sy --noconfirm $need_sys python-pip || warn "Some pacman packages failed."
          ;;
        zypper)
          $SUDO zypper install -y $need_sys python3-pip || warn "Some zypper packages failed."
          ;;
        apk)
          $SUDO apk add --no-cache $need_sys py3-pip || warn "Some apk packages failed."
          ;;
        brew)
          command -v python3 >/dev/null 2>&1 || brew install python@3.12 || true
          command -v ffmpeg >/dev/null 2>&1 || brew install ffmpeg || true
          ;;
        pkg)
          pkg install -y python ffmpeg || true
          ;;
      esac
    else
      local hint_cmd="sudo apt install -y ffmpeg alsa-utils python3-venv python3-pip"
      case "$PM" in
        pacman) hint_cmd="sudo pacman -Sy --noconfirm ffmpeg alsa-utils python-pip" ;;
        dnf)    hint_cmd="sudo dnf install -y ffmpeg alsa-utils python3-pip" ;;
        zypper) hint_cmd="sudo zypper install -y ffmpeg alsa-utils python3-pip" ;;
        apk)    hint_cmd="sudo apk add ffmpeg alsa-utils py3-pip" ;;
        brew)   hint_cmd="brew install python@3.12 ffmpeg" ;;
        pkg)    hint_cmd="pkg install -y python ffmpeg" ;;
      esac
      warn "Non-interactive sudo unavailable for system packages ($need_sys python3-venv)."
      warn "Run once: $hint_cmd"
    fi
  fi

  # 2. Install faster-whisper + edge-tts in isolated PEP-668-safe ~/.nammy-cli/voice-env
  #    On armv6l/armv7l/musl/Termux/<1GB RAM, skip compiling faster-whisper (no prebuilt wheels) & install edge-tts cleanly.
  local py_pkgs="faster-whisper edge-tts"
  local py_check="import faster_whisper, edge_tts"
  if [ "$ARCH_NAME" = "armv6l" ] || [ "$ARCH_NAME" = "armv7l" ] || [ "$GLIBC_VER" = "musl" ] || [ "$PM" = "pkg" ] || { [ "$TOTAL_MEM_MB" -gt 0 ] && [ "$TOTAL_MEM_MB" -lt 1024 ]; }; then
    py_pkgs="edge-tts"
    py_check="import edge_tts"
    warn "Lightweight voice mode for ${ARCH_NAME}/${GLIBC_VER:-libc} (${TOTAL_MEM_MB} MB RAM): installing edge-tts only (set GROQ_API_KEY or OPENAI_API_KEY for Whisper STT)."
  fi
  local vdir="$HOME/.nammy-cli/voice-env"
  local vpy="$vdir/bin/python"
  local pybin=""
  for cand in python3.12 python3.11 python3; do
    if command -v "$cand" >/dev/null 2>&1; then pybin="$cand"; break; fi
  done
  if [ -n "$pybin" ]; then
    if [ ! -x "$vpy" ]; then
      mkdir -p "$HOME/.nammy-cli"
      "$pybin" -m venv "$vdir" >/dev/null 2>&1 || warn "python3 -m venv failed — using --user --break-system-packages fallback."
    fi
    if [ -x "$vpy" ]; then
      if ! "$vpy" -c "$py_check" >/dev/null 2>&1; then
        info "Installing $py_pkgs into $vdir (PEP-668 safe)…"
        "$vpy" -m pip install --upgrade --disable-pip-version-check $py_pkgs || warn "pip install in voice-env failed — run /nammy to retry."
      fi
    else
      "$pybin" -m pip install --user --break-system-packages --upgrade --disable-pip-version-check $py_pkgs >/dev/null 2>&1 \
        || "$pybin" -m pip install --user --upgrade --disable-pip-version-check $py_pkgs >/dev/null 2>&1 \
        || warn "Could not install $py_pkgs automatically — run /nammy after installing python3-venv."
    fi
  else
    warn "python3 not found — /nammy voice engine requires Python 3.10+."
  fi

  # 3. Verify complete voice stack
  local st_ok=1
  if [ -x "$vpy" ] && "$vpy" -c "$py_check" >/dev/null 2>&1; then
    true
  elif [ -n "$pybin" ] && "$pybin" -c "$py_check" >/dev/null 2>&1; then
    true
  else
    st_ok=0
  fi
  command -v ffmpeg >/dev/null 2>&1 || st_ok=0
  command -v ffplay >/dev/null 2>&1 || st_ok=0
  if [ "$st_ok" = "1" ]; then
    ok "/nammy voice engine READY ($py_pkgs · en-US-AndrewMultilingualNeural + ffmpeg/ffplay)"
  else
    warn "/nammy voice engine is incomplete — running /nammy or nammy-cli update will retry automatically."
  fi
}

install_voice_stack
echo ""
