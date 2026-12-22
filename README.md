# Modular Flake-Based Home Manager Configuration

A fully reproducible, standalone **Home Manager** configuration structured around **Nix Flakes**. Completely decoupled from any host NixOS repository, it supports both **NixOS** (`capybara`, `aarch64-linux` Raspberry Pi 5) and **non-NixOS `aarch64-linux` distributions** (`pop-os`, `meerkat`), as well as `x86_64-linux` targets. It declaratively manages shell environments, GPU-accelerated terminal styling, writable editor configurations, version control tooling, and syntax-highlighted pagers.

______________________________________________________________________

## 📁 System Architecture & Directory Layout

The user profile environment is decomposed into separate files grouped by functional domain:

```text
~/.config/home-manager/
├── flake.nix          # Multi-arch inputs, treefmt-nix & NixOS / genericLinux targets
├── flake.lock         # Standalone pinned flake dependencies
├── treefmt.nix        # Repo-wide formatting & linting (deadnix -> statix -> nixfmt, stylua, mdformat)
├── home.nix           # User identity, targets.genericLinux toggle, fonts, session variables & imports
├── git.nix            # Git, GitHub CLI credentials, Nix cacert SSL bundle, git-lfs & Delta
├── cli.nix            # Fish, Bash (blesh), Starship, Kitty, fzf & bat setups
├── editors.nix        # Writable mkOutOfStoreSymlink bindings & LSP/formatter tools
├── zed/
│   └── settings.json  # Standalone writable Zed editor configuration (nixd, nix fmt, shfmt)
└── nvim/
    └── init.lua       # Standalone writable Neovim 0.12 config (vim.pack, Telescope, hostname-aware nixd)
```

### Module Descriptions

- **`flake.nix`**: Pins `nixpkgs` (`nixos-26.05`), `home-manager` (`release-26.05`), and `treefmt-nix`. Exposes `homeConfigurations` for NixOS (`etheisen@aarch64-linux`, `etheisen@x86_64-linux`, and default `etheisen`) alongside non-NixOS `aarch64-linux` targets (`etheisen@pop-os` and `etheisen@meerkat`) via `isNixOS`.
- **`treefmt.nix`**: Configures ordered repository formatting (`deadnix` → `statix` → `nixfmt`) plus `stylua` for Lua and `mdformat` for Markdown.
- **`home.nix`**: Defines user metadata (`etheisen`), session variables (`NH_HOME_FLAKE`, `EDITOR`, `VISUAL`, `BAT_THEME`, `GOPATH`), baseline CLI utilities (`nh`, `fd`, `ripgrep`), Nerd Fonts, and `targets.genericLinux.enable = !isNixOS`.
- **`git.nix`**: Configures `git`, `git-lfs`, `gh` credential helpers, self-contained `${pkgs.cacert}` SSL certificates, and `delta` (`tokyonight_night` theme from `pkgs.delta`, side-by-side diffs, hyperlinks).
- **`cli.nix`**: Configures **Fish** (default login shell with `fishPlugins.done`), **Bash** (fallback shell with `blesh` line editing), **Starship** prompt, **Kitty** (`tokyo_night_night` theme, `JetBrainsMono Nerd Font`, Wayland settings, Tokyo Night `diff.conf`, and `package = null` on non-NixOS to use native GPU drivers), `fd`-backed **fzf**, and **bat** (pinned `tokyonight_night` theme + `bat-extras`).
- **`editors.nix`, `zed/settings.json` & `nvim/init.lua`**: Links `zed/settings.json` and `nvim/init.lua` via `mkOutOfStoreSymlink` so Zed and Neovim can modify their own configs live without read-only Nix store errors. Installs `zed-editor` via Nix on NixOS (`isNixOS = true`) while deferring to native Zed on Pop!\_OS/Ubuntu.

______________________________________________________________________

## 🛠️ Usage & Operations Lifecycle

### 1. Format & Stage Changes

Run `nix fmt` to lint and format `.nix`, `.lua`, and `.md` files, and stage any newly created files (`git add`) before building:

```fish
cd ~/.config/home-manager
nix fmt
git add .
```

### 2. Apply Configuration Changes

Run `hm-switch` (defined as an alias in both Fish and Bash) to build and activate from `~/.config/home-manager`'s own `flake.lock`. `nh home switch` automatically matches `etheisen@<arch>-linux` on NixOS and `etheisen@<hostname>` on `pop-os` or `meerkat`:

```fish
hm-switch
```

_Equivalent underlying command:_

```fish
nh home switch
```

### 3. Update Flake Inputs

To update `nixpkgs`, `home-manager`, and `treefmt-nix` independently and activate in one step:

```fish
hm-update
```

_Equivalent underlying command:_

```fish
nix flake update --flake ~/.config/home-manager; and nh home switch
```

______________________________________________________________________

## 🖥️ Non-NixOS Host Bootstrap (`pop-os` / `meerkat`)

On non-NixOS `aarch64-linux` distributions (Pop!\_OS / Ubuntu):

1. **Install Nix** with Flakes enabled and clone this repository into `~/.config/home-manager`.
1. **Activate the host profile** (`nh` auto-detects `etheisen@pop-os` or `etheisen@meerkat`):
   ```bash
   nix run nixpkgs#nh -- home switch ~/.config/home-manager
   ```
1. **Install GUI apps natively** (`kitty`, `zed`) so they link cleanly against host Mesa/GPU drivers while using Home Manager's generated configs in `~/.config/kitty/` and `~/.config/zed/`.
1. **Register Nix's `fish` as your login shell** (optional):
   ```bash
   echo "\$HOME/.nix-profile/bin/fish" | sudo tee -a /etc/shells
   chsh -s "\$HOME/.nix-profile/bin/fish"
   ```

______________________________________________________________________

## 🗂️ Core Infrastructure Implementations

### 1. Shells, Prompt & Terminal (`cli.nix`)

- **Fish & Starship:** Fish serves as the primary interactive shell (`fish_greeting = ""`), paired with `fishPlugins.done` for command completion notifications and `starship` across both Fish and Bash.
- **Kitty & Kittens:** Configured with `tokyo_night_night`, `JetBrainsMono Nerd Font` (10pt), Wayland window integration, powerline slanted tabs, custom Tokyo Night `diff.conf`, and convenience aliases (`icat`, `kdiff`, `kssh`).
- **Pagers & Fuzzy Search:** `bat` uses a commit-pinned `tokyonight_night` theme with `batdiff`, `batman`, `batgrep`, and `batwatch`; `fzf` uses `fd` for hidden-aware file/directory search in Bash and Fish.

### 2. Editors (`editors.nix`, `zed/settings.json` & `nvim/init.lua`)

- **Zed Editor:** Writable `settings.json` with 1000ms autosave, self-referencing `nixd` LSP (`!nil`), external `nix fmt` and `shfmt` format-on-save pipelines, and `clangd` C/C++ support.
- **Neovim 0.12:** Writable `init.lua` using built-in `vim.pack.add` (`telescope.nvim`, `plenary.nvim`, `nvim-web-devicons`) and native `vim.lsp.config` / `vim.lsp.enable` for hostname-aware `nixd`, `basedpyright`, `ruff`, and `clangd`, plus format-on-save and an undo-on-error guard for `shfmt`.

### 3. Git & Credential Helpers (`git.nix`)

Uses the GitHub CLI (`gh`) as the native Git credential helper for `github.com` and `github.com`, `pkgs.cacert` for portable TLS verification, `git-lfs`, and `delta` (`tokyonight_night`, side-by-side diffs, line numbers) as the interactive diff pager.

______________________________________________________________________

## ☁️ Backup & Remote Tracking

```fish
cd ~/.config/home-manager
nix fmt
git add .
git commit -m "docs: update README for multi-arch decoupled Home Manager setup"
git push origin main
```
