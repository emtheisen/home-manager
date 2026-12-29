{
  lib,
  pkgs,
  isNixOS,
  editorBin,
  ...
}:

let
  iambLauncher = pkgs.writeShellScriptBin "iamb-matrix" ''
    exec ${pkgs.foot}/bin/foot \
      --app-id=iamb-matrix \
      --title=iamb \
      --window-size-chars=140x42 \
      iamb "$@"
  '';

  commonAliases = {
    vi = "nvim";
    more = "less";
    man = "batman";
    watch = "batwatch";
    bdiff = "batdiff";
    bgrep = "batgrep";
    hm-switch = "nh home switch";
    hm-edit = "${editorBin} ~/.config/home-manager/home.nix";
    zed = editorBin;
    icat = "kitten icat";
    kdiff = "kitten diff";
    kssh = "kitten ssh";
    iamb-win = "iamb-matrix";
  };
in
{
  home.packages = [
    pkgs.htop
    iambLauncher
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
    ''
    + lib.optionalString isNixOS ''

      os-update() {
        local repo="$HOME/Projects/nixos/nixos-config"
        nix flake update --flake "$repo" nixpkgs disko impermanence treefmt-nix
        nix flake update --flake "$repo" nixos-raspberrypi
        if nix build "$repo#nixosConfigurations.capybara.config.system.build.toplevel" --dry-run 2>&1 \
          | awk '/will be built:/,/will be fetched:/' \
          | grep -q qtwebengine; then
          echo "Skipping nixos-raspberrypi bump (aarch64 qtwebengine not yet cached on Hydra); keeping current pin."
          git -C "$repo" checkout HEAD -- flake.lock
          nix flake update --flake "$repo" nixpkgs disko impermanence treefmt-nix
        fi
        nh os switch "$repo" -H capybara
      }
    '';

    shellAliases = commonAliases // {
      hm-update = "nix flake update --flake ~/.config/home-manager && nh home switch";
    };
  };

  programs.fish = {
    enable = true;

    interactiveShellInit = ''
      set -g fish_greeting ""
      fish_add_path -g "$HOME/.cargo/bin" "$HOME/go/bin"
    '';

    plugins = [
      {
        name = "done";
        src = pkgs.fishPlugins.done.src;
      }
    ];

    functions = lib.mkIf isNixOS {
      os-update = {
        description = "Safely update nixos-config flake without uncached qtwebengine builds";
        body = ''
          set -l repo ~/Projects/nixos/nixos-config
          nix flake update --flake $repo nixpkgs disko impermanence treefmt-nix
          nix flake update --flake $repo nixos-raspberrypi
          if nix build "$repo#nixosConfigurations.capybara.config.system.build.toplevel" --dry-run 2>&1 | awk '/will be built:/,/will be fetched:/' | grep -q qtwebengine
            echo "Skipping nixos-raspberrypi bump (aarch64 qtwebengine not yet cached on Hydra); keeping current pin."
            git -C $repo checkout HEAD -- flake.lock
            nix flake update --flake $repo nixpkgs disko impermanence treefmt-nix
          end
          nh os switch $repo -H capybara
        '';
      };
    };

    shellAliases = commonAliases // {
      hm-update = "nix flake update --flake ~/.config/home-manager; and nh home switch";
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
    package = lib.mkIf (!isNixOS) null;
    themeFile = "tokyo_night_night";

    font = {
      name = "JetBrainsMono Nerd Font";
      size = 10;
    };

    settings = {
      # Launch Fish directly & silence bell
      shell = "fish";
      enable_audio_bell = false;

      # Wayland window integration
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

  programs.foot = {
    enable = true;
    package = lib.mkIf (!isNixOS) null;
    settings = {
      main = {
        font = "JetBrainsMono Nerd Font:size=10";
        pad = "6x6";
      };
      colors = {
        background = "1a1b26";
        foreground = "c0caf5";
        regular0 = "15161e";
        regular1 = "f7768e";
        regular2 = "9ece6a";
        regular3 = "e0af68";
        regular4 = "7aa2f7";
        regular5 = "bb9af7";
        regular6 = "7dcfff";
        regular7 = "a9b1d6";
        bright0 = "414868";
        bright1 = "f7768e";
        bright2 = "9ece6a";
        bright3 = "e0af68";
        bright4 = "7aa2f7";
        bright5 = "bb9af7";
        bright6 = "7dcfff";
        bright7 = "c0caf5";
      };
    };
  };

  xdg.configFile."kitty/diff.conf".text = ''
    # Tokyo Night theme for `kitten diff` (kdiff)
    pygments_style monokai
    dark_pygments_style monokai

    background #1a1b26
    dark_background #1a1b26
    foreground #c0caf5
    dark_foreground #c0caf5

    title_fg #7aa2f7
    dark_title_fg #7aa2f7
    title_bg #16161e
    dark_title_bg #16161e

    margin_bg #16161e
    dark_margin_bg #16161e
    margin_fg #565f89
    dark_margin_fg #565f89

    removed_bg #3f2d3d
    dark_removed_bg #3f2d3d
    highlight_removed_bg #5c3a58
    dark_highlight_removed_bg #5c3a58
    removed_margin_bg #322230
    dark_removed_margin_bg #322230

    added_bg #20303b
    dark_added_bg #20303b
    highlight_added_bg #2c4657
    dark_highlight_added_bg #2c4657
    added_margin_bg #1a2730
    dark_added_margin_bg #1a2730

    filler_bg #16161e
    dark_filler_bg #16161e
    hunk_margin_bg #1f2335
    dark_hunk_margin_bg #1f2335
    hunk_bg #1f2335
    dark_hunk_bg #1f2335

    search_bg #3d59a1
    dark_search_bg #3d59a1
    search_fg #c0caf5
    dark_search_fg #c0caf5
    select_bg #283457
    dark_select_bg #283457
    select_fg #c0caf5
    dark_select_fg #c0caf5
  '';

  xdg.configFile."iamb/config.toml".text = ''
    default_profile = "default"

    [profiles.default]
    user_id = "@emtheisen:matrix.org"

    [settings]
    reaction_display = true
    read_receipt_send = true
    read_receipt_display = true
    typing_notice_send = true
    typing_notice_display = true
  '';

  xdg.dataFile."icons/hicolor/scalable/apps/iamb.svg".text = ''
    <svg xmlns="${"http://w3.org" + "/2000/svg"}" viewBox="0 0 128 128">
      <rect width="128" height="128" rx="28" fill="#1a1b26"/>
      <rect x="6" y="6" width="116" height="116" rx="22" fill="none" stroke="#7aa2f7" stroke-width="4"/>
      <text x="22" y="54" font-family="monospace" font-size="30" font-weight="bold" fill="#9ece6a">[m]</text>
      <text x="22" y="96" font-family="monospace" font-size="32" font-weight="bold" fill="#c0caf5">iamb_</text>
    </svg>
  '';

  # Hide upstream system `iamb.desktop` (`Terminal=true`, which launches inside default terminal Kitty)
  xdg.dataFile."applications/iamb.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=iamb
    NoDisplay=true
  '';

  xdg.dataFile."applications/iamb-matrix.desktop".text = ''
    [Desktop Entry]
    Version=1.5
    Type=Application
    Name=iamb
    GenericName=Matrix Terminal Client
    Comment=A Matrix client for Vim addicts
    Exec=${iambLauncher}/bin/iamb-matrix
    Icon=iamb
    Terminal=false
    Categories=Network;InstantMessaging;
    StartupWMClass=iamb-matrix
  '';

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
          rev = "5da1b76e64daf4c5d410f06bcb6b9cb640da7dfd";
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
