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
      icat = "kitten icat";
      kdiff = "kitten diff";
      kssh = "kitten ssh";
    };
  };

  programs.fish = {
    enable = true;

    interactiveShellInit = ''
      set -g fish_greeting ""
    '';

    plugins = [
      {
        name = "done";
        src = pkgs.fishPlugins.done.src;
      }
    ];

    shellAliases = {
      more = "less";
      hm-edit = "${pkgs.zed-editor}/bin/zeditor ~/.config/home-manager/home.nix";
      zed = "${pkgs.zed-editor}/bin/zeditor";
      icat = "kitten icat";
      kdiff = "kitten diff";
      kssh = "kitten ssh";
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

  programs.starship = {
    enable = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
    settings = {
      add_newline = false;
      command_timeout = 1000;
      character = {
        success_symbol = "[❯](bold green)";
        error_symbol = "[❯](bold red)";
      };
      nix_shell = {
        symbol = " ";
        format = "via [$symbol$state( \\($name\\))]($style) ";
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

  programs.kitty = {
    enable = true;
    package = pkgs.kitty;
    themeFile = "tokyo_night_night";

    font = {
      name = "JetBrainsMono Nerd Font";
      size = 11.5;
    };

    settings = {
      # Launch Fish directly & silence bell
      shell = "fish";
      enable_audio_bell = false;

      # KDE Plasma 6 Wayland window integration
      linux_display_server = "wayland";
      wayland_titlebar_color = "background";
      window_padding_width = 6;
      confirm_os_window_close = 0;

      # Cursor & scrollback
      cursor_shape = "block";
      cursor_blink_interval = 0;
      scrollback_lines = 10000;
      copy_on_select = "clipboard";

      # Clean powerline tab bar
      tab_bar_edge = "top";
      tab_bar_style = "powerline";
      tab_powerline_style = "slanted";
    };

    keybindings = {
      "ctrl+shift+t" = "new_tab_with_cwd";
      "ctrl+shift+enter" = "new_window_with_cwd";
    };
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
