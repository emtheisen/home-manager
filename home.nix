{ pkgs, ... }:

{
  imports = [
    ./cli.nix
    ./git.nix
    ./editors.nix
  ];

  home.username = "etheisen";
  home.homeDirectory = "/home/etheisen";
  home.stateVersion = "26.05";

  home.sessionVariables = {
    NH_HOME_FLAKE = "/home/etheisen/.config/home-manager";
    EDITOR = "${pkgs.zed-editor}/bin/zeditor";
    VISUAL = "${pkgs.zed-editor}/bin/zeditor";
    PAGER = "less";
    GOPATH = "$HOME/go";
    BAT_THEME = "tokyonight_night";
  };

  # Managed SSH Authorized Keys
  home.file.".ssh/authorized_keys".text = ''
    
    
  '';

  nixpkgs.config = {
    allowUnfree = true;
  };

  programs.home-manager.enable = true;
}
