{
  pkgs,
  isNixOS,
  ...
}:

let
  editorBin = if isNixOS then "${pkgs.zed-editor}/bin/zeditor" else "zeditor";
in
{
  imports = [
    ./cli.nix
    ./git.nix
    ./editors.nix
  ];

  targets.genericLinux.enable = !isNixOS;

  home = {
    username = "etheisen";
    homeDirectory = "/home/etheisen";
    stateVersion = "26.05";

    # Swap Caps Lock and Ctrl keys for user convenience
    keyboard = {
      layout = "us";
      options = [ "ctrl:swapcaps" ];
    };

    packages = with pkgs; [
      nh
      fd
      ripgrep
      nerd-fonts.jetbrains-mono
      nerd-fonts.fira-code
      nerd-fonts.symbols-only
    ];

    sessionVariables = {
      NH_HOME_FLAKE = "/home/etheisen/.config/home-manager";
      EDITOR = editorBin;
      VISUAL = editorBin;
      PAGER = "less";
      GOPATH = "$HOME/go";
      BAT_THEME = "tokyonight_night";
    };
  };

  fonts.fontconfig.enable = !isNixOS;

  nixpkgs.config.allowUnfree = true;

  programs.home-manager.enable = true;
}
