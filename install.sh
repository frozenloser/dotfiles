#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# install.sh — replicate this laptop's config on a fresh CachyOS install.
#
# Idempotent: safe to re-run. Anything it would overwrite is backed up first to
#   ~/.config-backups/dotfiles-<timestamp>/
#
# Usage:
#   ./install.sh                 # full run (packages + dotfiles + plugins)
#   SKIP_PACKAGES=1 ./install.sh # only dotfiles + plugin managers
#   SKIP_PLUGINS=1  ./install.sh # skip fisher/tpm bootstrap
# ─────────────────────────────────────────────────────────────────────────────
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.config-backups/dotfiles-$(date +%Y%m%d-%H%M%S)"
say() { printf '\033[1;33m==>\033[0m %s\n' "$*"; }

# ── 1. Packages ──────────────────────────────────────────────────────────────
if [[ "${SKIP_PACKAGES:-0}" != 1 ]]; then
  say "Installing native (pacman) packages — this also pulls the i3 stack & fonts…"
  mapfile -t PKGS < <(grep -vE '^\s*#|^\s*$' "$DOTFILES/packages/pacman-explicit.txt")
  sudo pacman -Syu --needed --noconfirm "${PKGS[@]}" \
    || say "Some native packages failed (a stale/renamed pkg aborts the whole batch — see README)."

  AUR=""
  command -v paru >/dev/null 2>&1 && AUR=paru
  [[ -z "$AUR" ]] && command -v yay >/dev/null 2>&1 && AUR=yay
  if [[ -n "$AUR" ]]; then
    say "Installing AUR packages with $AUR…"
    mapfile -t AURPKGS < <(grep -vE '^\s*#|^\s*$' "$DOTFILES/packages/aur.txt")
    [[ ${#AURPKGS[@]} -gt 0 ]] && { "$AUR" -S --needed --noconfirm "${AURPKGS[@]}" || say "Some AUR packages failed (continuing)."; }
  else
    say "No AUR helper found. Install paru or yay, then: <helper> -S --needed - < packages/aur.txt"
  fi
fi

# ── 2. Dotfiles (backup-then-copy) ──────────────────────────────────────────
backup_then_copy() {  # $1=src  $2=dest
  local src="$1" dest="$2" rel
  if [[ -e "$dest" || -L "$dest" ]]; then
    rel="${dest#"$HOME"/}"
    mkdir -p "$BACKUP/$(dirname "$rel")"
    cp -a "$dest" "$BACKUP/$rel"
    rm -rf "$dest"
  fi
  mkdir -p "$(dirname "$dest")"
  cp -a "$src" "$dest"
}

say "Installing home dotfiles…"
shopt -s dotglob nullglob
for f in "$DOTFILES"/home/*; do
  backup_then_copy "$f" "$HOME/$(basename "$f")"
done
shopt -u dotglob

say "Installing ~/.config…"
mkdir -p "$HOME/.config"
for d in "$DOTFILES"/config/*; do
  backup_then_copy "$d" "$HOME/.config/$(basename "$d")"
done

say "Installing scripts…"
mkdir -p "$HOME/.local/bin" "$HOME/.screenlayout"
backup_then_copy "$DOTFILES/local-bin/lock"       "$HOME/.local/bin/lock"
backup_then_copy "$DOTFILES/screenlayout/dual.sh" "$HOME/.screenlayout/dual.sh"
chmod +x "$HOME/.local/bin/lock" "$HOME/.screenlayout/dual.sh"

# Optional: Claude Code rules + settings (Pilot Shell normally manages these).
if [[ "${INSTALL_CLAUDE:-0}" == 1 && -d "$DOTFILES/claude" ]]; then
  say "Installing Claude Code rules + settings…"
  mkdir -p "$HOME/.claude"
  [[ -f "$DOTFILES/claude/settings.json" ]] && backup_then_copy "$DOTFILES/claude/settings.json" "$HOME/.claude/settings.json"
  [[ -d "$DOTFILES/claude/rules"         ]] && backup_then_copy "$DOTFILES/claude/rules"         "$HOME/.claude/rules"
fi

# ── 3. Shell / editor plugin managers ───────────────────────────────────────
if [[ "${SKIP_PLUGINS:-0}" != 1 ]]; then
  if command -v fish >/dev/null 2>&1; then
    say "Bootstrapping fish plugins (fisher → reads config/fish/fish_plugins)…"
    fish -c 'type -q fisher; or begin; curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source; and fisher install jorgebucaran/fisher; end' || true
    fish -c 'fisher update' || true
  fi

  TPM="$HOME/.config/tmux/plugins/tpm"
  if [[ ! -d "$TPM" ]]; then
    say "Installing tmux plugin manager (tpm)…"
    git clone --depth 1 https://github.com/tmux-plugins/tpm "$TPM" || say "tpm clone failed (continuing)."
  fi
fi

# ── 4. Make fish the default shell (optional) ───────────────────────────────
if command -v fish >/dev/null 2>&1 && [[ "${SHELL:-}" != *fish ]]; then
  say "Tip: set fish as your login shell with:  chsh -s \$(command -v fish)"
fi

cat <<'EOF'

──────────────────────────────────────────────────────────────────────────────
 Done. Manual follow-ups:
   • Log into i3 from your display manager (or `startx` if using xinit).
   • Inside tmux, press  prefix + I  to fetch tmux plugins (prefix per tmux.conf).
   • First `nvim` launch auto-installs plugins via lazy.nvim (lazy-lock.json pins versions).
   • Reload i3 once logged in:  Mod+Shift+r   (wallpaper + bar should appear).
   • Backups of anything overwritten are in ~/.config-backups/dotfiles-<timestamp>/
   • SECRETS ARE NOT INCLUDED — see README "What is NOT in this repo" and set up
     SSH keys, gh auth, atuin sync, Pilot Shell license, etc. yourself.
──────────────────────────────────────────────────────────────────────────────
EOF
