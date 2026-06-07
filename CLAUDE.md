# Agent brief — replicate this CachyOS / i3 setup on a fresh laptop

You are running on a **fresh CachyOS install**. This repo is a snapshot of the
owner's other laptop. Your job: bring this machine to the same configured state,
**without inventing values** and **without leaking or fabricating secrets**.

## Context

- Target OS: **CachyOS** (Arch-based, `pacman` + an AUR helper — `paru` ships by default, `yay` may also exist).
- Desktop: **i3** (X11), Gruvbox Dark Hard theme, JetBrainsMono Nerd Font.
- Shell: **fish** (tide prompt, fisher-managed plugins). Terminal: **alacritty**. Multiplexer: **tmux**. Editor: **nvim** (lazy.nvim) + **micro**.
- Everything here is config only — **no credentials are included** (see "Secrets" below).

## Do this

1. **Read `README.md`** in this repo first — it documents the full layout and the
   exact package/dependency lists. Treat the `packages/*.txt` files as authoritative.

2. **Run the installer** from the repo root:
   ```bash
   ./install.sh
   ```
   It is idempotent and backs up anything it overwrites to
   `~/.config-backups/dotfiles-<timestamp>/`. Env toggles: `SKIP_PACKAGES=1`,
   `SKIP_PLUGINS=1`, `INSTALL_CLAUDE=1`.

3. **If `install.sh` is unavailable or you must do it manually**, in order:
   - `sudo pacman -Syu --needed - < packages/pacman-explicit.txt`
   - `paru -S --needed - < packages/aur.txt`  (or `yay`)
   - Copy `home/*` → `$HOME`, `config/*` → `~/.config/`,
     `local-bin/lock` → `~/.local/bin/lock`, `screenlayout/dual.sh` → `~/.screenlayout/`
     (back up existing files first). `chmod +x` the two scripts.
   - Bootstrap fisher (reads `config/fish/fish_plugins`) and clone tpm to
     `~/.config/tmux/plugins/tpm`.

4. **Verify** (do not claim success without evidence):
   - Run the "i3 stack" command-presence loop from `README.md` and report MISSING items.
   - `i3 -C -c ~/.config/i3/config` to validate the i3 config parses.
   - If a desktop session is reachable, confirm the bar + wallpaper render after
     `Mod+Shift+r`; otherwise report that GUI verification needs a logged-in i3 session.

## Hardware differences to watch (ask, don't guess)

- **Monitors**: `screenlayout/dual.sh` hard-codes `eDP-1` (1920x1200) + `HDMI-1`
  (3840x2160). Run `xrandr --query` on this laptop; if the output names or modes
  differ, edit the script to match. **Do not invent output names.**
- **`intel-npu-driver`** is in the AUR list — only relevant on Intel hardware; skip if this laptop isn't Intel.
- Brightness/audio keybinds assume standard `XF86` keys + `brightnessctl`/`pamixer` — fine on most laptops.

## Secrets — NEVER fabricate, NEVER commit

These are intentionally absent. Set them up interactively with the owner; do not
guess keys, tokens, emails, or paths:

- SSH keys (`~/.ssh`), GitHub auth (`gh auth login` — `.gitconfig` already points its
  credential helper at `gh`), atuin sync (`atuin login`).
- **Pilot Shell** is a separately-licensed tool: install it per its own docs and have
  the owner run `pilot activate <key>`. The `claude/` dir here is only a backup of
  hand-written rules; on a Pilot-managed machine, Pilot owns `~/.claude/rules`.

## Guardrails

- Don't run `git` write commands (commit/push) without the owner's say-so.
- If a package name fails to resolve, report it — don't substitute a plausible
  alternative. A single bad name aborts the whole `pacman` batch.
- Report what you actually ran and what you observed; flag anything you skipped.
