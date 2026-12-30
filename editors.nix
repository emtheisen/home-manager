{
  config,
  lib,
  pkgs,
  isNixOS,
  ...
}:

let
  hmDir = "${config.home.homeDirectory}/.config/home-manager";
in
{
  home.packages =
    with pkgs;
    [
      # Nix, Shell & Markdown tools
      nixd
      nixfmt
      shfmt
      mdformat

      # Lua runtimes (`lua` + `luajit`), package manager, LSP, linter & formatter (all hosts)
      luajit
      luarocks
      lua-language-server
      selene
      stylua
    ]
    ++ lib.optionals isNixOS [
      zed-editor
    ];

  programs.vscode = {
    enable = true;
    # On NixOS, use vscode.fhs so Copilot's agent host finds OpenSSL 3 in standard /lib paths;
    # on non-NixOS (Pop!_OS / Ubuntu), defer to native VS Code
    package = if isNixOS then pkgs.vscode.fhs else (pkgs.runCommand "vscode-dummy" { } "mkdir -p $out");

    profiles.default.extensions = with pkgs.vscode-extensions; [
      # Themes & icons
      jdinhlife.gruvbox
      catppuccin.catppuccin-vsc-icons

      # Languages, LSPs & formatters
      jnoortheen.nix-ide
      mkhl.shfmt
      ms-python.python
      charliermarsh.ruff
      detachhead.basedpyright
      llvm-vs-code-extensions.vscode-clangd
      elixir-lsp.vscode-elixir-ls
      haskell.haskell
      golang.go
      sumneko.lua
      tamasfe.even-better-toml
    ];
  };

  # Writable live symlinks into ~/.config/home-manager
  xdg.configFile = {
    "zed/settings.json".source = config.lib.file.mkOutOfStoreSymlink "${hmDir}/zed/settings.json";
    "nvim/init.lua".source = config.lib.file.mkOutOfStoreSymlink "${hmDir}/nvim/init.lua";
    "nvim/nvim-pack-lock.json".source =
      config.lib.file.mkOutOfStoreSymlink "${hmDir}/nvim/nvim-pack-lock.json";
    "Code/User/settings.json".source =
      config.lib.file.mkOutOfStoreSymlink "${hmDir}/vscode/settings.json";
    "Code/User/keybindings.json".source =
      config.lib.file.mkOutOfStoreSymlink "${hmDir}/vscode/keybindings.json";
    "Code/User/extensions.json".source =
      config.lib.file.mkOutOfStoreSymlink "${hmDir}/vscode/extensions.json";
  };
}
