{
  lib,
  pkgs,
  isNixOS,
  ...
}:

let
  commonAliases = {
    vi = "nvim";
    more = "less";
    man = "batman";
    watch = "batwatch";
    bdiff = "batdiff";
    bgrep = "batgrep";
    hm-switch = "nix flake lock --update-input local-accounts --flake ~/.config/home-manager && nh home switch";
    hm-edit = "nvim ~/.config/home-manager/home.nix";
  };
in
{
  home.packages = with pkgs; [
    htop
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
