# personal_config

My personal development environment configs for Fedora.

**Theme: cyberdream** across Neovim, WezTerm, and OpenCode.

## What's Included

| Tool | Config | Details |
|------|--------|---------|
| Neovim | `nvim/` | NvChad v2.5 + cyberdream, LSP, conform, venv-selector |
| WezTerm | `wezterm/` | cyberdream colors, JetBrainsMono Nerd Font, custom tabs |
| OpenCode | `opencode/` | cyberdream theme, Context7 MCP |

## Quick Install (Fedora)

```bash
git clone https://github.com/gappihz/personal_config.git
cd personal_config
chmod +x install.sh
./install.sh
```

The installer will:
1. Backup existing configs to `~/.config/backups/`
2. Install neovim, wezterm, opencode, and dependencies
3. Install JetBrainsMono Nerd Font
4. Deploy all configs
5. Prompt for your Context7 API key

## Manual Install

```bash
# Copy configs
cp -r nvim ~/.config/nvim
cp -r wezterm ~/.config/wezterm
cp -r opencode ~/.config/opencode

# Open neovim to bootstrap plugins
nvim
```

## Backup Location

Existing configs are backed up to:
```
~/.config/backups/YYYYMMDD_HHMMSS/
```
