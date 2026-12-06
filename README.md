# Modular Flake-Based Home Manager Configuration

A fully reproducible, modular **Home Manager** standalone configuration structured around **Nix Flakes**. Tailored specifically for `aarch64-linux` architecture environments, it handles complete CLI package registries, text-editor tooling definitions, version control setups, and custom pagination styles natively.

## 📁 System Architecture & Directory Layout

The user profile environment has been decomposed into separate files grouped by functional domains:

```text
~/.config/home-manager/
├── flake.nix      # Package channel inputs mapping & user profile entry point
├── home.nix       # Global central router, user identity, & system paths
├── git.nix        # Git configuration, credential helpers, & Delta layout properties
└── cli.nix        # Core CLI utility sets, shell aliases, & application setups
```

### Module Descriptions
*   **`flake.nix`**: Pinning mechanism mapping to `nixpkgs` and `home-manager` stable release branches (`26.05`). Evaluates architectural layout blocks explicitly for `aarch64-linux`.
*   **`home.nix`**: Defines user configurations (`etheisen`), absolute directory tracking layouts, session runtime variables, and mounts nested sub-modules.
*   **`git.nix`**: Encapsulates `git` engine definitions. Includes secure escaping parameters for GitHub CLI (`gh`) credential helpers and hooks into the `delta` theme ecosystem.
*   **`cli.nix`**: Declares user-space utilities (like `bat`, `fzf`, `ripgrep`, `tmux`), shell aliases, and editor structures for `zed-editor`.

---

## 🛠️ Usage & Operations Lifecycle

### Applying Changes
Whenever you modify parameters or code logic inside any of your functional `.nix` configuration layers, use your custom shell alias shortcut to rebuild and activate the generation:
```bash
hm-switch
```
*Manual fallback equivalent:*
```bash
home-manager switch --flake ~/.config/home-manager/#etheisen
```

> [!IMPORTANT]
> **Flake Git Constraint:** Nix Flakes strictly isolate the runtime evaluation scope to files monitored by Git. If you create a brand new file (e.g., `desktop.nix`), you **MUST** track it via `git add` before running a switch, or Nix will behave as if it does not exist:
> ```bash
> git add desktop.nix
> hm-switch
> ```

### Updating System Packages
To pull the latest upstream package commits and dependency bump changes down from the active release branch channels:
```bash
cd ~/.config/home-manager/
nix flake update
hm-switch
```

---

## 🗂️ Core Infrastructure Implementations

### 1. Terminal Pagers & Themes (`bat` & `delta`)
*   **Syntax Theme Engine**: Uses `tokyonight_night` mapped locally from upstream sources. Custom styling attributes are evaluated dynamically into `bat`'s local binary runtime asset caches.
*   **Diff Paging Engine**: Integrates Dandavison's `delta` engine as your primary `git` interactive pager view. Configured with native syntax parsing flags, code line numbers, and dark-viewport balance optimization variables (`dark = true`).

### 2. Git Engine & Credential Configuration
The system leverages the GitHub CLI (`gh`) utility tool to act as a secure credential resolution helper natively. String-escaping array logic safely parses the target routing boundaries inside your global config state layout file:
```nix
"credential \"https://github.com\"".helper = "!\${pkgs.gh}/bin/gh auth git-credential";
"credential \"https://gist.github.com\"".helper = "!\${pkgs.gh}/bin/gh auth git-credential";
```

---

## ☁️ Backup & Remote Cloud Tracking
This configuration tracking repository is synced into a private cloud repository using the GitHub CLI interface framework:
```bash
# Push subsequent incremental changes to GitHub
git add .
git commit -m "feat: updated system profile utilities"
git push origin main
```
