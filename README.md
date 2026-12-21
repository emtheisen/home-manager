# Modular Flake-Based Home Manager Configuration

A fully reproducible, modular **Home Manager** standalone configuration structured around **Nix Flakes**. Tailored for `aarch64-linux` (`capybara`, Raspberry Pi 5), it manages shell environments, GPU-accelerated terminal styling, modern text editors, version control tooling, and syntax-highlighted pagers declaratively.

## 📁 System Architecture & Directory Layout

The user profile environment is decomposed into separate files grouped by functional domain:

```text
~/.config/home-manager/
├── flake.nix          # Channel inputs mapping & user profile entry point
├── home.nix           # Central router, user identity, session variables, & imports
├── git.nix            # Git configuration, GitHub CLI credential helpers, & Delta
├── cli.nix            # Fish, Bash (blesh), Starship, Kitty, fzf, & bat setups
├── editors.nix        # Zed editor configuration, extensions, & language formatters
└── nvim/
    └── init.lua       # Neovim 0.12 config (vim.pack, Telescope, native LSPs)
```

### Module Descriptions

- **`flake.nix`**: Pins `nixpkgs` and `home-manager` (`nixos-26.05` / `release-26.05`) and evaluates `homeConfigurations.etheisen` for `aarch64-linux`.
- **`home.nix`**: Defines user metadata (`etheisen`), directory paths, session variables (`NH_HOME_FLAKE`, `EDITOR`, `VISUAL`, `BAT_THEME`, `GOPATH`), and imports `git.nix`, `cli.nix`, and `editors.nix`.
- **`git.nix`**: Configures `git`, `gh` credential helpers, and `delta` with `tokyonight_night` syntax highlighting and side-by-side diff support.
- **`cli.nix`**: Configures **Fish** (default login shell with `fishPlugins.done`), **Bash** (fallback shell with `blesh` line editing), **Starship** prompt, **Kitty** (`tokyo_night_night` theme, `JetBrainsMono Nerd Font`, Wayland settings, and Tokyo Night `diff.conf`), `fd`-backed **fzf**, and **bat** (`tokyonight_night` + `bat-extras`).
- **`editors.nix` & `nvim/init.lua`**: Configures **Zed** (1s autosave, `nixd` LSP, external `nixfmt`/`shfmt` formatters, `clangd`) and **Neovim 0.12** (native `vim.pack.add` with `telescope.nvim` and `nvim-web-devicons`, native `vim.lsp.config` for `nixd`, `basedpyright`, `ruff`, and `clangd`, plus format-on-save).

---

## 🛠️ Usage & Operations Lifecycle

### Applying Changes

Whenever you modify any `.nix` or `.lua` configuration file, run `hm-switch` (defined as a Fish function and Bash alias) to build and activate using `~/nixos-config`'s pinned `nixpkgs` without rewriting `flake.lock`:

```fish
hm-switch
```

_Equivalent underlying command:_

```fish
nh home switch -- --no-write-lock-file --override-input nixpkgs (nix eval --raw ~/nixos-config#nixosConfigurations.capybara._module.specialArgs.nixpkgs.outPath)
```

> [!IMPORTANT]
> **Flake Git Constraint:** Nix Flakes only evaluate files tracked by Git. Whenever you create a new file (e.g., `desktop.nix`), stage it with `git add` before running `hm-switch`:
>
> ```fish
> git add desktop.nix
> hm-switch
> ```

### Updating Flake Inputs

To update `flake.lock` inputs independently when needed:

```fish
cd ~/.config/home-manager
nix flake update
hm-switch
```

---

## 🗂️ Core Infrastructure Implementations

### 1. Shells, Prompt & Terminal (`cli.nix`)

- **Fish & Starship:** Fish serves as the primary login shell (`fish_greeting = ""`), paired with `fishPlugins.done` for desktop completion notifications and `starship` for prompt rendering across both Fish and Bash.
- **Kitty & Kittens:** Configured with `tokyo_night_night`, `JetBrainsMono Nerd Font` (10pt), Wayland titlebar integration, powerline slanted tabs, custom Tokyo Night `diff.conf`, and convenience aliases (`icat`, `kdiff`, `kssh`).
- **Pagers & Fuzzy Search:** `bat` uses the `tokyonight_night` theme with `batdiff`, `batman`, `batgrep`, and `batwatch`; `fzf` uses `fd` for hidden-aware file/directory search in Bash and Fish.

### 2. Editors (`editors.nix` & `nvim/init.lua`)

- **Zed Editor:** Configured with 1000ms autosave, `nixd` language server (`!nil`), safe external `nixfmt` and `shfmt` format-on-save pipelines, and `clangd` C/C++ support.
- **Neovim 0.12:** Uses built-in `vim.pack.add` and native `vim.lsp.config` / `vim.lsp.enable` for `nixd`, `basedpyright`, `ruff`, and `clangd`, with automatic formatting on save and an undo-on-error guard for `shfmt`.

### 3. Git & Credential Helpers (`git.nix`)

Uses the GitHub CLI (`gh`) as the native Git credential helper for `github.com` and `github.com`, paired with `delta` (`dark = true`, line numbers, syntax highlighting) as the interactive diff pager.

---

## ☁️ Backup & Remote Tracking

```fish
cd ~/.config/home-manager
git add .
git commit -m "docs: update README to match current Home Manager setup"
git push origin main
```
