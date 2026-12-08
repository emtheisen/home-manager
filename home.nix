{ config, pkgs, ... }:

{
  imports = [
    ./cli.nix
    ./git.nix
  ];

  home.username = "etheisen";
  home.homeDirectory = "/home/etheisen";
  home.stateVersion = "26.05";

  home.sessionVariables = {
    DBUS_SESSION_BUS_ADDRESS = "unix:path=$XDG_RUNTIME_DIR/bus";
    EDITOR = "${pkgs.zed-editor}/bin/zeditor";
    VISUAL = "${pkgs.zed-editor}/bin/zeditor";
    PAGER = "less";
    GOPATH = "$HOME/go";
    MY_CUSTOM_ENV = "production";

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
