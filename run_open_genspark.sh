#!/usr/bin/env bash
set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PORT="3000"

# Colors
info() { echo -e "\033[1;34m[INFO]\033[0m $*"; }
success() { echo -e "\033[1;32m[SUCCESS]\033[0m $*"; }
warn() { echo -e "\033[1;33m[WARN]\033[0m $*"; }
err() { echo -e "\033[1;31m[ERROR]\033[0m $*"; }

cd "$APP_DIR"

# 1) Ensure Node.js 18+ using nvm if available
NEED_NODE=0
if command -v node >/dev/null 2>&1; then
  NODE_VER=$(node -v | sed 's/v//')
  MAJOR=${NODE_VER%%.*}
  if [ "$MAJOR" -lt 18 ]; then NEED_NODE=1; fi
else
  NEED_NODE=1
fi

if [ "$NEED_NODE" -eq 1 ]; then
  if [ -s "$HOME/.nvm/nvm.sh" ]; then
    info "Loading NVM and installing Node 20 LTS..."
    . "$HOME/.nvm/nvm.sh"
    nvm install --lts || nvm install 20
    nvm use --lts || nvm use 20
  else
    err "Node.js >=18 is required. Install nvm (recommended) or Node from pacman, then re-run."
    echo "Arch quick install (nvm):"
    echo "  pacman -Qi git >/dev/null 2>&1 || sudo pacman -S --needed git"
    echo "  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash"
    echo "  source \"$HOME/.nvm/nvm.sh\" && nvm install --lts && nvm use --lts"
    exit 1
  fi
fi

info "Using Node: $(node -v)"

# 2) Install dependencies with deterministic ci if lockfile exists
if [ -f package-lock.json ]; then
  info "Installing dependencies with npm ci (lockfile present)..."
  npm ci --legacy-peer-deps
else
  info "Installing dependencies with npm install..."
  npm install --legacy-peer-deps
fi

# 3) Verify unified env and link to .env.local
CONFIG_DIR="$HOME/.config/open-genspark"
ENV_FILE="$CONFIG_DIR/.env"
mkdir -p "$CONFIG_DIR"
chmod 700 "$CONFIG_DIR"
if [ ! -f "$ENV_FILE" ]; then
  if [ -f .env.example ]; then
    cp .env.example "$ENV_FILE"
    chmod 600 "$ENV_FILE"
    warn "Created $ENV_FILE from example. Edit it to add GOOGLE_GENERATIVE_AI_API_KEY (and optional COMPOSIO_API_KEY)."
    exit 1
  else
    err "Missing $ENV_FILE and no .env.example to copy from."
    exit 1
  fi
fi
ln -sf "$ENV_FILE" .env.local

if ! grep -q "^GOOGLE_GENERATIVE_AI_API_KEY=" "$ENV_FILE" || \
   [ -z "$(grep -E '^GOOGLE_GENERATIVE_AI_API_KEY=' "$ENV_FILE" | cut -d= -f2-)" ]; then
  err "GOOGLE_GENERATIVE_AI_API_KEY is not set in $ENV_FILE"
  exit 1
fi

# 4) Build production
info "Building Next.js app (production)..."
npm run build

# 5) Start production server
info "Starting server on port ${PORT}..."
info "Open http://localhost:${PORT}"

# Use exec to hand over to next start
exec npm run start -- -p "$PORT"
