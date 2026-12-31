# Modular Flake-Based Home Manager Configuration

A fully reproducible, standalone **Home Manager** configuration structured around **Nix Flakes**. Completely decoupled from any host NixOS repository, it supports both **NixOS** (`capybara`, `capybara-usb`, `aarch64-linux` Raspberry Pi 5) and **non-NixOS `aarch64-linux` distributions** (`pop-os`, `meerkat`), as well as `x86_64-linux` targets. It declaratively manages shell environments, GPU-accelerated terminal emulators, desktop launchers, Thunderbird accounts, writable editor configurations and extensions, language servers/formatters (including a complete Lua toolchain), and version control tooling—while keeping all personal identities and account endpoints outside Git.

______________________________________________________________________

## 📁 System Architecture & Directory Layout

The user profile environment is decomposed into separate files grouped by functional domain:

```text
~/.config/home-manager/
├── flake.nix                  # Multi-arch inputs, local-accounts input, treefmt-nix & NixOS / genericLinux targets
├── flake.lock                 # Standalone pinned flake dependencies
├── treefmt.nix                # Repo-wide formatting & linting (deadnix -> statix -> nixfmt, stylua, mdformat)
├── home.nix                   # User identity, targets.genericLinux toggle, baseline CLI tools, session variables & imports
├── cli.nix                    # Pure CLI/TUI environment: Fish, Bash (blesh), Starship, fzf, bat, htop & iamb config
├── desktop.nix                # GUI terminals (Kitty & Foot), Nerd Fonts, kxkbrc, iamb-matrix launcher & SVG icon
├── thunderbird.nix            # Declarative Thunderbird profile, IMAP/SMTP accounts, CalDAV/CardDAV & Matrix chat
├── git.nix                    # Git, GitHub noreply identity, gh credentials, Nix cacert SSL bundle, git-lfs & Delta
├── editors.nix                # Writable mkOutOfStoreSymlink bindings, VS Code extensions & multi-language LSP/formatter tools
├── vscode/
│   ├── settings.json          # Standalone writable VS Code settings (Gruvbox Dark, Catppuccin icons, nixd, lua-language-server, ruff, shfmt)
│   ├── keybindings.json       # Standalone writable VS Code custom keybindings
│   └── extensions.json        # Marketplace-only VS Code extension recommendations (e.g., stylua)
├── zed/
│   └── settings.json          # Standalone writable Zed editor configuration (nixd, lua-language-server, nix fmt, stylua, shfmt)
└── nvim/
    ├── init.lua               # Standalone writable Neovim 0.12 config (vim.pack, Telescope, hostname-aware nixd, lua_ls, stylua)
    └── nvim-pack-lock.json    # Pinned Neovim 0.12 vim.pack plugin lockfile
```

### Module Descriptions

- **`flake.nix`**: Pins `nixpkgs` (`nixos-26.05`), `home-manager` (`release-26.05`), `treefmt-nix`, and a local `path:/persist/home-manager` input (`local-accounts`) for private user metadata. Exposes `homeConfigurations` for NixOS (`username@aarch64-linux`, `username@x86_64-linux`, and default `username`) alongside non-NixOS `aarch64-linux` targets (`username@pop-os` and `username@meerkat`) via `isNixOS`.
- **`treefmt.nix`**: Configures ordered repository formatting (`deadnix` → `statix` → `nixfmt`) plus `stylua` for Lua and `mdformat` for Markdown.
- **`home.nix`**: Defines user metadata (`username`), CLI-safe `EDITOR = "nvim"` / `VISUAL = "nvim"`, session variables (`NH_HOME_FLAKE`, `BAT_THEME`, `GOPATH`), baseline CLI utilities (`nh`, `fd`, `ripgrep`), `targets.genericLinux.enable = !isNixOS`, and `editorBin` (`zeditor` on NixOS, `zed` on non-NixOS Linux).
- **`cli.nix`**: Pure CLI/TUI configuration for **Fish** (default login shell with `fishPlugins.done` and `os-update` guard on NixOS), **Bash** (fallback shell with `blesh` line editing), **Starship** prompt, `fd`-backed **fzf**, **bat** (pinned `tokyonight_night` theme + `bat-extras` aliases), `htop`, and `iamb/config.toml`.
- **`desktop.nix`**: GUI terminals, fonts, and desktop integrations: **Kitty** (`tokyo_night_night` theme, Wayland settings, Tokyo Night `diff.conf`, and `package = null` on non-NixOS for native GPU drivers), **Foot** (Tokyo Night theme), Nerd Fonts (`jetbrains-mono`, `fira-code`, `symbols-only`), Plasma Caps Lock/Ctrl swap (`kxkbrc`), desktop aliases (`zed`, `hm-edit` opening the project folder in Zed, `icat`, `kdiff`, `kssh`, `iamb-win`), and a custom `iamb-matrix` desktop launcher + SVG icon (with `NoDisplay=true` hiding the upstream `Terminal=true` entry).
- **`thunderbird.nix`**: Declaratively manages `~/.config/thunderbird/profiles.ini` and `~/.config/thunderbird/default/user.js` (while removing legacy `~/.thunderbird`), configuring IMAP/SMTP mail accounts, CalDAV calendars, CardDAV contacts, external GnuPG support, and Matrix chat (`prpl-matrix`) from `localAccounts` without storing passwords or tokens in Git.
- **`git.nix`**: Configures `git` using `localAccounts.github` (`users.noreply` email) and `core.editor = "nvim"`, strips auto-generated `[sendemail.*]` blocks from `git/config`, and sets up `git-lfs`, `gh` credential helpers, self-contained `${pkgs.cacert}` SSL certificates, and `delta` (`tokyonight_night` theme, side-by-side diffs, Zed hyperlinks).
- **`editors.nix`, `vscode/`, `zed/settings.json` & `nvim/`**: Links `vscode/{settings,keybindings,extensions}.json`, `zed/settings.json`, and `nvim/{init.lua,nvim-pack-lock.json}` via `mkOutOfStoreSymlink` so VS Code, Zed, and Neovim can modify their own configs and plugin lockfiles live without read-only Nix store errors. Provisions a cross-host **Lua toolchain** (`luajit`, `luarocks`, `lua-language-server`, `selene`, `stylua`) alongside `nixd`, `nixfmt`, and `shfmt` on all hosts, while installing `zed-editor`, `vscode.fhs` (for OpenSSL 3 compatibility with Copilot's agent host), and declarative VS Code extensions (`sumneko.lua`, `ms-python.python`, etc.) on NixOS (`isNixOS = true`).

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

Run `hm-switch` (defined in both Fish and Bash) to automatically relock `local-accounts` and build/activate from `~/.config/home-manager`'s `flake.lock`. `nh home switch` automatically matches `username@<arch>-linux` on NixOS and `username@<hostname>` on `pop-os` or `meerkat`:

```fish
hm-switch
```

_Equivalent underlying command:_

```fish
nix flake update local-accounts --flake ~/.config/home-manager && nh home switch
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

## 🔐 Private Local Accounts (`/persist/home-manager/local-accounts.nix`)

Personal email addresses and Matrix user IDs live outside Git in `/persist/home-manager/local-accounts.nix` (consumed as a pure `path:/persist/home-manager` flake input):

```nix
{
  email_provider_name = {
    realName = "Your Name";
    address = "you@your_domainname.com";
    imapUserName = "your_imap_username";
    smtpUserName = "your_smtp_username";
    caldavUserName = "you@your_domainname.com";
    caldavBaseUri = "caldav_uri (URL)";
    carddavUrl = "carddav_uri (URL)";
  };

  matrix = {
    userName = "@you:matrix.org";
  };

  github = {
    realName = "Your Name";
    email = "<id>+<username>@github.com";
  };
}
```

______________________________________________________________________

## 🖥️ Non-NixOS Host Bootstrap (`pop-os` / `meerkat`)

On non-NixOS `aarch64-linux` distributions (Pop!\_OS / Ubuntu):

1. **Install Nix** with Flakes enabled and clone this repository into `~/.config/home-manager`.
1. **Create `/persist/home-manager/local-accounts.nix`** using the schema above (`chmod 600`):
   ```bash
   sudo mkdir -p /persist/home-manager
   sudo chown "USER:USER" /persist/home-manager
   ```
1. **Activate the host profile** (`nh` auto-detects `username@pop-os` or `username@meerkat`):
   ```bash
   nix flake update local-accounts --flake ~/.config/home-manager
   nix run nixpkgs#nh -- home switch ~/.config/home-manager
   ```
1. **Install GUI apps natively** (`kitty`, `foot`, `zed`, `code`, `thunderbird`) so they link cleanly against host Mesa/GPU drivers while using Home Manager's generated configs and VS Code extensions in `~/.config/` and `~/.vscode/`.
1. **Register Nix's `fish` as your login shell** (optional):
   ```bash
   echo "\$HOME/.nix-profile/bin/fish" | sudo tee -a /etc/shells
   chsh -s "\$HOME/.nix-profile/bin/fish"
   ```

______________________________________________________________________

## 🗂️ Core Infrastructure Implementations

### 1. Shells & CLI Tooling (`cli.nix`)

- **Fish & Starship:** Fish serves as the primary interactive shell (`fish_greeting = ""`), paired with `fishPlugins.done` for command completion notifications, `os-update` (which guards against uncached `qtwebengine` builds on NixOS), and `starship` across both Fish and Bash.
- **Pagers & Fuzzy Search:** `bat` uses a commit-pinned `tokyonight_night` theme with `batdiff`, `batman`, `batgrep`, and `batwatch`; `fzf` uses `fd` for hidden-aware file/directory search in Bash and Fish.

### 2. Desktop Terminals & Launchers (`desktop.nix` & `thunderbird.nix`)

- **Kitty & Foot:** Both terminals share a cohesive Tokyo Night palette and 10pt `JetBrainsMono Nerd Font`. Kitty runs `fish` directly with slanted powerline tabs and custom `diff.conf`; Foot powers the standalone `iamb-matrix` desktop launcher (`--app-id=iamb-matrix`, `140x42` window) with its own custom `[m] iamb_` SVG icon.
- **Thunderbird:** Keeps all profile files in XDG `~/.config/thunderbird/default/` via `profiles.ini` and `user.js`, syncing IMAP/SMTP mail, CalDAV calendars, CardDAV contacts, and Matrix chat while keeping passwords and access tokens in local profile storage.

### 3. Editors & Language Tooling (`editors.nix`, `vscode/`, `zed/settings.json` & `nvim/`)

- **Cross-Host Lua & Nix Toolchains:** Provisions `luajit`, `luarocks`, `lua-language-server` (`lua_ls`), `selene`, `stylua`, `nixd`, `nixfmt`, and `shfmt` in user-space across every NixOS and non-NixOS target.
- **VS Code:** Writable `settings.json`, `keybindings.json`, and `extensions.json` (`Gruvbox Dark Medium`, `Catppuccin Frappé` icons, `JetBrainsMono Nerd Font`, 1000ms autosave, `nixd` + `nixfmt`, `sumneko.lua` + `stylua`, `shfmt`, `ruff` + `basedpyright`, `clangd`, `elixir-ls`, `hls`, `gopls`), paired with declarative Nixpkgs extensions and `vscode.fhs` on NixOS.
- **Zed Editor:** Writable `settings.json` with 1000ms autosave, self-referencing `nixd` LSP (`!nil`), `lua-language-server` + `stylua`, external `nix fmt` and `shfmt` format-on-save pipelines, and `clangd` C/C++ support.
- **Neovim 0.12:** Writable `init.lua` and pinned `nvim-pack-lock.json` using built-in `vim.pack.add` (`telescope.nvim`, `plenary.nvim`, `nvim-web-devicons`) and native `vim.lsp.config` / `vim.lsp.enable` for hostname-aware `nixd`, `lua_ls` (`LuaJIT` + Neovim runtime globals), `basedpyright`, `ruff`, `clangd`, `elixirls`, `elp`, `hls`, and `gopls`, plus format-on-save and undo-on-error guards for `stylua` and `shfmt`.

### 4. Git & Credential Helpers (`git.nix`)

Uses `localAccounts.github` (`users.noreply` email), `nvim` as `core.editor`, `gh` as the native Git credential helper for `github.com` and `github.com`, `pkgs.cacert` for portable TLS verification, `git-lfs`, and `delta` (`tokyonight_night`, side-by-side diffs, line numbers, Zed hyperlinks) as the interactive diff pager.

______________________________________________________________________

## ☁️ Backup & Remote Tracking

```fish
cd ~/.config/home-manager
nix fmt
git add .
git commit -m "docs: update README with Lua toolchain, VS Code, and /persist bootstrap"
git push origin main
```
