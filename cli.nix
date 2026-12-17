{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Core CLI Tools
    htop
    hyfetch
    ripgrep
    tmux
    unzip
    bat

    # Language Infrastructure Support
    nil

    # Build Frameworks
    gnumake
    meson
    ninja

    # Lexers / Parsers
    flex
    bison

    # GNU Automation Tools
    autoconf
    automake
    m4
  ];

  programs.bash = {
    enable = true;
    shellAliases = {
      vi = "nvim";
      more = "less";
      hm-switch = ''nh home switch -- --override-input nixpkgs "$(nix eval --raw ~/nixos-config#nixosConfigurations.capybara._module.specialArgs.nixpkgs.outPath)"'';
      hm-edit = "${pkgs.zed-editor}/bin/zeditor ~/.config/home-manager/home.nix";
      zed = "${pkgs.zed-editor}/bin/zeditor";
    };
  };

  programs.fzf = {
    enable = true;
    enableBashIntegration = true;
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
