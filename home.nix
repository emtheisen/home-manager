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

    packages = with pkgs; [
      nh
      fd
      ripgrep
      nerd-fonts.jetbrains-mono
      nerd-fonts.fira-code
      nerd-fonts.symbols-only
    ];

    sessionPath = [
      "$HOME/.cargo/bin"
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

  # Swap Caps Lock and Ctrl keys for user convenience
  xdg.configFile."kxkbrc".text = ''
    [Layout]
    DisplayNames=
    LayoutList=us
    LayoutLoopCount=-1
    Model=pc105
    Options=ctrl:swapcaps
    ResetOldOptions=true
    Use=true
    VariantList=
  '';

  fonts.fontconfig.enable = !isNixOS;

  nixpkgs.config.allowUnfree = true;

  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      fish_add_path -g "$HOME/.cargo/bin"
    '';
  };

  programs.home-manager.enable = true;
}
