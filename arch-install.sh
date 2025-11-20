#!/usr/bin/env bash
set -Eeuo pipefail
APP_ID="open-genspark"
CONFIG_DIR="$HOME/.config/$APP_ID"
ENV_FILE="$CONFIG_DIR/.env"
LAUNCHER_DIR="$HOME/.local/share/applications"
LAUNCHER_FILE="$LAUNCHER_DIR/Open-Genspark.desktop"
RUNTIME_SCRIPT="$HOME/bin/${APP_ID}.sh"
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PORT_DEFAULT="3000"

log(){ printf "[${APP_ID}] %s\n" "$*"; }
err(){ printf "[${APP_ID}] ERROR: %s\n" "$*" >&2; }

log "Preparing config directory..."
mkdir -p "$CONFIG_DIR" && chmod 700 "$CONFIG_DIR"
if [ ! -f "$ENV_FILE" ]; then
  if [ -f "$PROJECT_DIR/.env.example" ]; then
    cp "$PROJECT_DIR/.env.example" "$ENV_FILE"
  else
    cat > "$ENV_FILE" <<'ENV'
# Open Genspark - Provider API keys (keep private)
GOOGLE_GENERATIVE_AI_API_KEY=
COMPOSIO_API_KEY=
# Optional providers (not all used by current code)
# OPENROUTER_API_KEY=
# GROQ_API_KEY=
# JINA_API_KEY=
# E2B_API_KEY=
# CEREBRAS_API_KEY=
# Defaults
# DEFAULT_PROVIDER=openrouter
# PORT=3000
ENV
  fi
  chmod 600 "$ENV_FILE"
  log "Created secure env file at $ENV_FILE (0600). Fill with your keys."
fi

log "Linking project .env.local to unified config..."
ln -sf "$ENV_FILE" "$PROJECT_DIR/.env.local"

log "Checking Node.js..."
if ! command -v node >/dev/null 2>&1; then
  err "Node.js not found. Please install Node.js >= 18 (nvm recommended) then re-run."
  echo "Quick setup (Arch, nvm):"
  echo "  pacman -Qi git >/dev/null 2>&1 || sudo pacman -S --needed git"
  echo "  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash"
  echo "  source \"$HOME/.nvm/nvm.sh\" && nvm install --lts && nvm use --lts"
  exit 1
fi

log "Installing dependencies..."
if [ -f "$PROJECT_DIR/package-lock.json" ]; then
  npm --prefix "$PROJECT_DIR" ci --legacy-peer-deps
else
  npm --prefix "$PROJECT_DIR" install --legacy-peer-deps
fi

log "Building Next.js app (production)..."
npm --prefix "$PROJECT_DIR" run build

log "Creating runtime script..."
mkdir -p "$HOME/bin"
cat > "$RUNTIME_SCRIPT" <<R
#!/usr/bin/env bash
set -Eeuo pipefail
APP_ID="$APP_ID"
CONFIG_DIR="$CONFIG_DIR"
ENV_FILE="$ENV_FILE"
PROJECT_DIR="$PROJECT_DIR"
PORT="${PORT:-$PORT_DEFAULT}"

# Ensure unified config is linked
ln -sf "$ENV_FILE" "$PROJECT_DIR/.env.local"

# Start Next.js in production
exec npm --prefix "$PROJECT_DIR" run start -- -p "$PORT"
R
chmod +x "$RUNTIME_SCRIPT"

log "Installing desktop launcher (no autostart)..."
mkdir -p "$LAUNCHER_DIR"
ICON_CANDIDATE="$PROJECT_DIR/public/next.svg"
[ -f "$PROJECT_DIR/icon.png" ] && ICON_CANDIDATE="$PROJECT_DIR/icon.png"
cat > "$LAUNCHER_FILE" <<DESK
[Desktop Entry]
Type=Application
Name=Open Genspark
Comment=Open Genspark AI Browser (Local)
Exec=$RUNTIME_SCRIPT
Icon=$ICON_CANDIDATE
Terminal=false
Categories=Development;Network;AI;
Keywords=AI;Browser;LLM;Genspark;
StartupNotify=false
DESK

log "Launcher installed: $LAUNCHER_FILE"
log "Run via app menu (Open Genspark) or: $RUNTIME_SCRIPT"
log "Edit secrets: $ENV_FILE (chmod 600)"
