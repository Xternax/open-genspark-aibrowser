# Open Genspark - Secrets Handling and Security

This setup uses a unified configuration file at `~/.config/open-genspark/.env` with mode 600.

- Do not commit secrets to version control.
- The runtime symlinks `.env.local` in the project to the secure config file.
- Rotate keys by editing `~/.config/open-genspark/.env` and restarting.
- The desktop launcher does not expose secrets and does not autostart.
- Avoid echoing environment variables in scripts; logs should not contain secret values.

Future hardening options (optional):
- Use `pass` or `gnome-keyring` and generate `.env.local` on-the-fly.
- Encrypt team-shared configs using `sops`/`age`.
