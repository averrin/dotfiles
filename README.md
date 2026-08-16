# Averrin portable dotfiles (chezmoi)

Cross-machine sync for **tmux**, **zsh**, **nvim** overlays, **mise**, **Ghostty**, and an Omarchy **carbonfox** theme. Agent Manager’s vim-nav patch lives in a separate repo at `~/Projects/agent-manager`.

## Daily sync

```bash
# This machine after editing managed files via chezmoi edit / source dir:
chezmoi apply
chezmoi git add --all
chezmoi git commit -- -m "…"
chezmoi git push

# Other machine:
chezmoi update
```

Source directory: `~/.local/share/chezmoi`

## Bootstrap (new machine)

1. Install chezmoi: https://www.chezmoi.io/install/
2. `chezmoi init <git-remote-url>` then `chezmoi apply`
3. Install mise, then `mise install`
4. Clone / pull the agent-manager fork to `~/Projects/agent-manager` and run `am-build-nav`
5. **macOS:** Homebrew packages — `tmux`, `zsh-autosuggestions`, `zsh-syntax-highlighting`, `zsh-history-substring-search`, `fzf`, `zoxide`, `starship`, `neovim`, `ghostty`, Oh My Zsh; LazyVim (or copy nvim base once)
6. **Linux (Omarchy):** `omarchy theme set carbonfox` and `omarchy-default-terminal ghostty`

## Agent Manager fork

Local tree: `~/Projects/agent-manager` (branch `nav`, tag `v0.29.1-nav`).

Patches: `ctrl+h/j/k/l` list navigation + focused-pane handoff to outer tmux.

```bash
# After gh auth login:
cd ~/Projects/agent-manager
gh repo create averrin/agent-manager --private --source=. --remote=origin --push
git push origin nav
git push origin v0.29.1-nav
# Optional: cut a GitHub release, then point mise at github:averrin/agent-manager
```

Until the fork is on GitHub, `am-build-nav` installs the patched binary into mise’s `0.29.1` slot.

## What is managed

| Path | Notes |
|------|--------|
| `~/.tmux.conf.local` | Carbonfox bar, dual prefix, seamless nav (no Television) |
| `~/.config/tmux/tmux.conf` | Oh My Tmux XDG bridge |
| `~/.zshrc` / `~/.zprofile` | OS-templated |
| `~/.config/nvim/lua/plugins/vim-tmux-navigator.lua` | Personal plugin |
| `~/.config/nvim/lua/config/options.lua` | Portable options |
| `~/.config/mise/config.toml` | Shared tools (no television) |
| `~/.config/ghostty/config` | Shared + OS-specific |
| `~/.config/omarchy/themes/carbonfox/` | Omarchy user theme |
| `~/.config/starship.toml` | Prompt |
| `~/.local/bin/am-build-nav` | Rebuild patched AM |

## Not synced

Agent Manager `state.db*`, hooks, shell history, nvim plugin cache, Oh My Tmux clone (installed by run-once script).
