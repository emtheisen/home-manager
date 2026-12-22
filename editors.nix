{
  config,
  lib,
  pkgs,
  isNixOS,
  ...
}:

let
  hmDir = "${config.home.homeDirectory}/.config/home-manager";
in
{
  home.packages =
    with pkgs;
    [
      nixd
      nixfmt
      shfmt
    ]
    ++ lib.optionals isNixOS [
      zed-editor
    ];

  # Writable live symlinks into ~/.config/home-manager
  xdg.configFile = {
    "zed/settings.json".source = config.lib.file.mkOutOfStoreSymlink "${hmDir}/zed/settings.json";
    "nvim/init.lua".source = config.lib.file.mkOutOfStoreSymlink "${hmDir}/nvim/init.lua";
  };
}
