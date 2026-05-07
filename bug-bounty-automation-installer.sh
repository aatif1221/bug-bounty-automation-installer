#!/usr/bin/env bash
# Author: ATIF ALAM
# Project: Bug Bounty Automation Installer
# Date: 2026-05-07
# Description: Install bug bounty automation tools on a fresh Debian/Ubuntu host.

set -euo pipefail
IFS=$'\n\t'

ROOT_DIR="$HOME"
TOOL_DIR="$ROOT_DIR/tools"
GOPATH="$ROOT_DIR/go"
GO_VERSION="1.26.2"
GO_TARBALL="go${GO_VERSION}.linux-amd64.tar.gz"
GO_URL="https://go.dev/dl/${GO_TARBALL}"

COLOR_RESET="\e[0m"
COLOR_INFO="\e[96m"
COLOR_SUCCESS="\e[92m"
COLOR_WARN="\e[93m"
COLOR_ERROR="\e[91m"

function info() { echo -e "${COLOR_INFO}[INFO]${COLOR_RESET} $*"; }
function success() { echo -e "${COLOR_SUCCESS}[OK]${COLOR_RESET} $*"; }
function warn() { echo -e "${COLOR_WARN}[WARN]${COLOR_RESET} $*"; }
function error() { echo -e "${COLOR_ERROR}[ERROR]${COLOR_RESET} $*"; }
function die() { error "$*"; exit 1; }

function require_root() {
  if [[ "$EUID" -ne 0 ]]; then
    die "This script must be run as root. Use sudo or login as root."
  fi
}

function command_exists() {
  command -v "$1" >/dev/null 2>&1
}

function ensure_directory() {
  mkdir -p "$1"
}

function append_path_if_missing() {
  local profile="$1"
  local entry="$2"
  if [[ -f "$profile" ]] && ! grep -Fxq "$entry" "$profile"; then
    echo -e "\n# Added by Bug Bounty Automations Installer" >> "$profile"
    echo "$entry" >> "$profile"
  fi
}

function install_base_packages() {
  info "Installing base packages"
  apt-get update -y
  apt-get upgrade -y

  apt-get install -y \
    git curl wget gnupg lsb-release build-essential \
    python3 python3-pip python3-venv python3-setuptools python3-dnspython \
    unzip make gcc libpcap-dev libcurl4-openssl-dev libldns-dev libssl-dev \
    libffi-dev libxml2 libxml2-dev libxslt1-dev zlib1g-dev ruby-full ruby-dev \
    libgmp-dev jq dnsutils

  success "Base packages installed"
}

function install_go() {
  if command_exists go; then
    success "Go is already installed"
    return
  fi

  info "Installing Go ${GO_VERSION}"
  wget -q "${GO_URL}" -O "/tmp/${GO_TARBALL}"
  rm -rf /usr/local/go
  tar -C /usr/local -xzf "/tmp/${GO_TARBALL}"
  rm -f "/tmp/${GO_TARBALL}"

  local go_path_entry='export PATH=$PATH:/usr/local/go/bin'
  append_path_if_missing "/etc/profile" "$go_path_entry"
  append_path_if_missing "$HOME/.profile" "$go_path_entry"
  append_path_if_missing "$HOME/.bashrc" "$go_path_entry"
  if [[ -f "$HOME/.zshrc" ]]; then
    append_path_if_missing "$HOME/.zshrc" "$go_path_entry"
  fi

  export PATH=$PATH:/usr/local/go/bin
  success "Go ${GO_VERSION} installed"
}

function install_python_tools() {
  info "Installing Python tools"
  pip3 install --upgrade requests validators dnsgen droopescan uro
  success "Python tools installed"
}

function install_go_tool() {
  local package="$1"
  local binary="$2"
  if command_exists "$binary"; then
    success "$binary already installed"
    return
  fi

  info "Installing $binary"
  ensure_directory "$GOPATH/bin"
  GOBIN="$GOPATH/bin" go install "${package}@latest"
  ln -sf "$GOPATH/bin/$binary" "/usr/local/bin/$binary"
  success "$binary installed"
}

function clone_repo() {
  local repo_url="$1"
  local dest="$2"
  if [[ -d "$dest" ]]; then
    success "$dest already exists"
    return
  fi

  info "Cloning $repo_url"
  git clone "$repo_url" "$dest"
  success "Repository cloned: $dest"
}

function install_tools() {
  info "Creating tool directory: $TOOL_DIR"
  ensure_directory "$TOOL_DIR"
  ensure_directory "$GOPATH/bin"

  install_go_tool github.com/projectdiscovery/naabu/v2/cmd/naabu naabu
  install_go_tool github.com/projectdiscovery/subfinder/v2/cmd/subfinder subfinder
  install_go_tool github.com/gwen001/github-subdomains github-subdomains
  install_go_tool github.com/tomnomnom/assetfinder assetfinder
  install_go_tool github.com/projectdiscovery/dnsx/cmd/dnsx dnsx
  install_go_tool github.com/projectdiscovery/httprobe httprobe
  install_go_tool github.com/projectdiscovery/httpx/cmd/httpx httpx
  install_go_tool github.com/lc/gau/v2/cmd/gau gau
  install_go_tool github.com/bp0lr/gauplus gauplus
  install_go_tool github.com/projectdiscovery/katana/cmd/katana katana
  install_go_tool github.com/hahwul/dalfox/v2/cmd/dalfox dalfox

  clone_repo https://github.com/robertdavidgraham/masscan.git "$TOOL_DIR/masscan"
  clone_repo https://github.com/blechschmidt/massdns.git "$TOOL_DIR/massdns"
  clone_repo https://github.com/nahamsec/lazyrecon.git "$TOOL_DIR/lazyrecon"
  clone_repo https://github.com/nahamsec/crtndstry.git "$TOOL_DIR/crtndstry"
  clone_repo https://github.com/aboul3la/Sublist3r.git "$TOOL_DIR/Sublist3r"
  clone_repo https://github.com/guelfoweb/knock.git "$TOOL_DIR/knock"
  clone_repo https://github.com/maurosoria/dirsearch.git "$TOOL_DIR/dirsearch"
  clone_repo https://github.com/GerbenJavado/LinkFinder.git "$TOOL_DIR/LinkFinder"
  clone_repo https://github.com/m4ll0k/SecretFinder.git "$TOOL_DIR/SecretFinder"
  clone_repo https://github.com/s0md3v/XSStrike.git "$TOOL_DIR/XSStrike"
  clone_repo https://github.com/capture0x/XSS-LOADER.git "$TOOL_DIR/XSS-LOADER"
  clone_repo https://github.com/swisskyrepo/SSRFmap.git "$TOOL_DIR/SSRFmap"
  clone_repo https://github.com/tarunkant/Gopherus.git "$TOOL_DIR/Gopherus"
  clone_repo https://github.com/jobertabma/virtual-host-discovery.git "$TOOL_DIR/virtual-host-discovery"
  clone_repo https://github.com/danielmiessler/SecLists.git "$TOOL_DIR/SecLists"

  success "Tool installation steps created"
}

function main() {
  warn "This script is intended for a fresh Debian/Ubuntu VM. Do not run on a production machine."
  require_root

  install_base_packages
  install_go
  install_python_tools
  install_tools

  success "Bootstrap completed successfully"
  echo
  echo "Next steps:"
  echo "  1. Source your shell profile or open a new terminal session." 
  echo "  2. Review the cloned repositories under ${TOOL_DIR}."
  echo "  3. Build or install individual tools as needed."
}

main "$@"
