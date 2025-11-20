#!/usr/bin/env bash
set -euo pipefail

APP_DIR="$HOME/open-genspark"
CONF_DIR="$HOME/.config/open-genspark"
CONF_ENV="$CONF_DIR/.env"
APP_ENV_LOCAL="$APP_DIR/.env.local"
APPS_DIR="$HOME/.local/share/applications"
ICONS_DIR="$HOME/.local/share/icons"
AUTOSTART_DIR="$HOME/.config/autostart"

log() { echo -e "[Open-Genspark] $*"; }

ensure_dirs() {
  mkdir -p "$CONF_DIR" "$APPS_DIR" "$ICONS_DIR" "$AUTOSTART_DIR"
}

ensure_env() {
  if [[ ! -f "$CONF_ENV" ]]; then
    log "Creating $CONF_ENV with placeholders..."
    cat > "$CONF_ENV" <<'ENVEOF'
GOOGLE_GENERATIVE_AI_API_KEY=
COMPOSIO_API_KEY=
OPENROUTER_API_KEY=
GROQ_API_KEY=
JINA_API_KEY=
E2B_API_KEY=
CEREBRAS_API_KEY=

NEXT_TELEMETRY_DISABLED=1
NODE_OPTIONS=--max-old-space-size=2048
NEXT_DISABLE_SOURCEMAPS=1
NEXT_PRIVATE_MAX_WORKERS=2
NEXT_FORCE_COLOR=1
ENVEOF
    chmod 600 "$CONF_ENV"
  else
    log "Found existing $CONF_ENV"
  fi

  if [[ ! -L "$APP_ENV_LOCAL" && ! -f "$APP_ENV_LOCAL" ]]; then
    log "Linking $CONF_ENV -> $APP_ENV_LOCAL"
    ln -s "$CONF_ENV" "$APP_ENV_LOCAL"
  else
    log "$APP_ENV_LOCAL already linked or present"
  fi
}

install_icon_and_shortcuts() {
  ICON_SVG="$ICONS_DIR/open-genspark.svg"
  if [[ ! -f "$ICON_SVG" ]]; then
    log "Installing icon to $ICON_SVG"
    cat > "$ICON_SVG" <<'SVGEOF'
<?xml version="1.0" encoding="UTF-8"?>
<svg width="256" height="256" viewBox="0 0 256 256" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="g" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#00D4FF"/>
      <stop offset="100%" stop-color="#1793D1"/>
    </linearGradient>
  </defs>
  <rect x="0" y="0" width="256" height="256" rx="36" fill="url(#g)"/>
  <g fill="#ffffff" transform="translate(32,32)">
    <path d="M64 20h96a12 12 0 0 1 12 12v112a12 12 0 0 1-12 12H64a12 12 0 0 1-12-12V32a12 12 0 0 1 12-12zm12 24v88h72V44H76z"/>
    <circle cx="40" cy="160" r="16" fill="#ffffff"/>
    <rect x="28" y="140" width="24" height="8" rx="4" fill="#ffffff"/>
    <text x="8" y="190" font-family="sans-serif" font-size="28" fill="#ffffff">AI</text>
  </g>
</svg>
SVGEOF
  else
    log "Icon already present at $ICON_SVG"
  fi

  DESKTOP_FILE="$APPS_DIR/Open-Genspark.desktop"
  if [[ ! -f "$DESKTOP_FILE" ]]; then
    log "Creating desktop launcher at $DESKTOP_FILE"
    cat > "$DESKTOP_FILE" <<EOF2
[Desktop Entry]
Name=Open Genspark
Comment=Run the AI Browser (Open Genspark)
Exec=/bin/bash -lc "$APP_DIR/run_open_genspark.sh"
Icon=open-genspark
Terminal=false
Type=Application
Categories=Development;AI;
Keywords=AI;Browser;Agent;Genspark;Gemini;
StartupNotify=true
StartupWMClass=OpenGenspark
EOF2
  else
    log "Desktop launcher already exists at $DESKTOP_FILE"
  fi

  AUTOSTART_FILE="$AUTOSTART_DIR/Open-Genspark.desktop"
  if [[ ! -f "$AUTOSTART_FILE" ]]; then
    log "Creating optional autostart entry at $AUTOSTART_FILE"
    cat > "$AUTOSTART_FILE" <<EOF3
[Desktop Entry]
Name=Open Genspark (Auto)
Comment=Auto-start AI Browser at login
Exec=/bin/bash -lc "$APP_DIR/run_open_genspark.sh"
Icon=open-genspark
Terminal=false
Type=Application
X-GNOME-Autostart-enabled=true
EOF3
  else
    log "Autostart entry already exists at $AUTOSTART_FILE"
  fi
}

build_app() {
  log "Installing dependencies with npm ci (reproducible)"
  cd "$APP_DIR"
  if ! command -v npm >/dev/null 2>&1; then
    log "ERROR: npm not found. Install Node.js (v18+)."; exit 1
  fi
  npm ci
  log "Building Next.js app"
  npm run build
  log "Build complete"
}

main() {
  log "Finalizing Open Genspark setup..."
  ensure_dirs
  ensure_env
  install_icon_and_shortcuts
  build_app
  log "Done. Launch via menu (Open Genspark) or:"
  log "$APP_DIR/run_open_genspark.sh"
}

main "$@"
