Open Genspark - Arch Linux Production Setup

Requirements
- Arch Linux with GUI
- Node.js 18+ (recommended: nvm with LTS)
- Internet access

One-time setup
1) Optional: Install nvm (recommended)
   pacman -Qi git >/dev/null 2>&1 || sudo pacman -S --needed git
   curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
   source "$HOME/.nvm/nvm.sh" && nvm install --lts && nvm use --lts

2) Configure environment
   cd open-genspark
   cp .env.example .env.local
   # Edit .env.local and set:
   #   GOOGLE_GENERATIVE_AI_API_KEY=...  (required)
   #   COMPOSIO_API_KEY=...             (optional, unlocks Google Sheets/Docs agent)

3) Build and run in production
   ./run_open_genspark.sh
   # App will be available at http://localhost:3000

Desktop launcher (no autostart)
- To add a menu entry, copy the desktop file:
  mkdir -p ~/.local/share/applications
  cp OpenGenspark.desktop ~/.local/share/applications/

Troubleshooting
- Node not found or version < 18
  Install with nvm (recommended), then re-run run_open_genspark.sh
- Port 3000 already in use
  Edit run_open_genspark.sh and change PORT=3000 to another free port
- Google Sheets/Docs agent error: Missing COMPOSIO_API_KEY
  Obtain an API key from Composio dashboard and set it in .env.local
- Browser-use/Playwright/Puppeteer permissions
  The app depends on these libs but not all features require them. If a build step fails due to missing system deps, install required system packages on Arch or skip optional features.

Security notes
- Keep .env.local private. Do not commit it to git.
- The provided launcher runs the app in a terminal for logs visibility.
