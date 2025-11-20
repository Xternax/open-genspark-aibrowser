# Open Genspark - Arch Linux Production Setup (Unified Config)

## Requirements
- Arch Linux with GUI
- Node.js 18+ (recommend: nvm with LTS)

## One-time Setup
```bash
cd open-genspark
chmod +x arch-install.sh
./arch-install.sh
```

This will:
- Create `~/.config/open-genspark/.env` (0600) if missing
- Symlink project `.env.local` to the unified config
- Install dependencies and build production
- Install a desktop launcher (no autostart)

## Configure Secrets
Edit `~/.config/open-genspark/.env` and set keys:
- `GOOGLE_GENERATIVE_AI_API_KEY` (required by current code)
- `COMPOSIO_API_KEY` (optional: Google Sheets/Docs agent)
- Additional provider keys for future expansion: `OPENROUTER_API_KEY`, `GROQ_API_KEY`, `JINA_API_KEY`, `E2B_API_KEY`, `CEREBRAS_API_KEY`

Ensure permissions:
```bash
chmod 600 ~/.config/open-genspark/.env
```

## Run
- From Apps Menu: search for "Open Genspark"
- Or CLI: `~/bin/open-genspark.sh`

## Change Port
Set `PORT` in `~/.config/open-genspark/.env` (default 3000), then relaunch.

## Troubleshooting
- Node not found or < 18: install via nvm (recommended) and rerun installer
- Port in use: set a different `PORT` in `~/.config/open-genspark/.env`
- Missing COMPOSIO key: obtain from Composio and set in env

## Security Notes
- Secrets are stored outside the repo at `~/.config/open-genspark/.env`
- The launcher is non-autostart by design
- See SECURITY.md for details and future hardening options
