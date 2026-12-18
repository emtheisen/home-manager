{ pkgs, ... }:

{
  home.packages = with pkgs; [
    htop
    tmux
  ];

  programs.bash = {
    enable = true;
    enableCompletion = true;

    initExtra = ''
      # Interactive line editor with completion menus, autosuggestions & syntax highlighting
      source ${pkgs.blesh}/share/blesh/ble.sh --noattach
      if [[ ''${BLE_VERSION-} ]]; then
        ble-bind -m emacs -f 'RET' 'accept-line syntax'
        ble-bind -m emacs -f 'C-m' 'accept-line syntax'
        ble-bind -m vi_imap -f 'RET' 'accept-line syntax'
        ble-bind -m vi_imap -f 'C-m' 'accept-line syntax'
        ble-attach
      fi
    '';

    shellAliases = {
      more = "less";
      hm-switch = ''nh home switch -- --no-write-lock-file --override-input nixpkgs "$(nix eval --raw ~/nixos-config#nixosConfigurations.capybara._module.specialArgs.nixpkgs.outPath)"'';
      hm-edit = "${pkgs.zed-editor}/bin/zeditor ~/.config/home-manager/home.nix";
      zed = "${pkgs.zed-editor}/bin/zeditor";
    };
  };

  programs.fish = {
    enable = true;

    interactiveShellInit = ''
      set -g fish_greeting ""
    '';

    shellAliases = {
      more = "less";
      hm-edit = "${pkgs.zed-editor}/bin/zeditor ~/.config/home-manager/home.nix";
      zed = "${pkgs.zed-editor}/bin/zeditor";
    };

    functions = {
      hm-switch = {
        description = "Switch Home Manager using nixos-config's pinned nixpkgs";
        body = ''
          set -l nixpkgs_path (nix eval --raw ~/nixos-config#nixosConfigurations.capybara._module.specialArgs.nixpkgs.outPath)
          nh home switch -- --no-write-lock-file --override-input nixpkgs $nixpkgs_path $argv
        '';
      };
    };
  };

  programs.fzf = {
    enable = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
    defaultCommand = "fd --type f --hidden --follow --exclude .git";
    fileWidgetCommand = "fd --type f --hidden --follow --exclude .git";
    changeDirWidgetCommand = "fd --type d --hidden --follow --exclude .git";
    defaultOptions = [
      "--height=40%"
      "--layout=reverse"
      "--border"
    ];
  };

  programs.bat = {
    enable = true;
    config = {
      theme = "tokyonight_night";
      italic-text = "always";
      pager = "less -FR";
      style = "numbers,changes,grid";
      map-syntax = [
        "*.jenkinsfile:Groovy"
        "*.props:Java Properties"
      ];
    };
    themes = {
      tokyonight_night = {
        src = pkgs.fetchFromGitHub {
          owner = "folke";
          repo = "tokyonight.nvim";
          rev = "main";
          sha256 = "sha256-St4visVKXjDxXBapCa8c+TomBbQps4EtkO3mDTyBUK0=";
        };
        file = "extras/sublime/tokyonight_night.tmTheme";
      };
    };
    extraPackages = with pkgs.bat-extras; [
      batdiff
      batman
      batgrep
      batwatch
    ];
  };
}
