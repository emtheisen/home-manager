{
  lib,
  pkgs,
  isNixOS,
  ...
}:

let
  editorBin = if isNixOS then "${pkgs.zed-editor}/bin/zeditor" else "zed";
in
{
  _module.args = {
    inherit editorBin;
  };

  imports = [
    ./cli.nix
    ./desktop.nix
    ./git.nix
    ./editors.nix
  ];

  targets.genericLinux.enable = !isNixOS;

  home = {
    username = "etheisen";
    homeDirectory = "/home/etheisen";
    stateVersion = "26.05";

    packages =
      with pkgs;
      [
        fd
        ripgrep
      ]
      ++ lib.optionals (!isNixOS) [
        nh
      ];

    sessionPath = [
      "$HOME/.cargo/bin"
      "$HOME/go/bin"
    ];

    sessionVariables = {
      NH_HOME_FLAKE = "/home/etheisen/.config/home-manager";
      EDITOR = "nvim";
      VISUAL = "nvim";
      PAGER = "less";
      GOPATH = "$HOME/go";
      BAT_THEME = "tokyonight_night";
    };
  };

  nixpkgs.config.allowUnfree = true;

  programs.home-manager.enable = true;
}
