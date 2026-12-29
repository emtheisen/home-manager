{
  config,
  lib,
  pkgs,
  editorBin,
  localAccounts,
  ...
}:

let
  caBundle = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
in
{
  home.packages = with pkgs; [
    git-lfs
    gh
  ];

  programs.delta = {
    enable = true;
    enableGitIntegration = true;

    options = {
      features = "tokyonight_night";
      dark = true;
      navigate = true;
      hyperlinks = true;
      side-by-side = true;
      hyperlinks-file-link-format = "${editorBin} {path}:{line}:{column}";
      line-numbers = true;
      true-color = "always";

      minus-style = "syntax #330011";
      minus-emph-style = "syntax bold #80002a";
      plus-style = "syntax #001a00";
      plus-emph-style = "syntax bold #003300";
      zero-style = "syntax";
    };
  };

  programs.git = {
    enable = true;

    includes = [
      {
        path = "${pkgs.delta}/share/delta/themes.gitconfig";
      }
    ];

    settings = {
      user = {
        name = localAccounts.github.realName;
        email = localAccounts.github.email;
      };
      init.defaultBranch = "main";

      core = {
        editor = "nvim";
        excludesfile = "${config.home.homeDirectory}/.gitignore_global";
      };

      merge.conflictStyle = "zdiff3";

      credential.helper = "store";
      "credential \"https://github.com\"".helper = "!${pkgs.gh}/bin/gh auth git-credential";
      "credential \"https://gist.github.com\"".helper = "!${pkgs.gh}/bin/gh auth git-credential";

      http = {
        postBuffer = 2048576000;
        sslCAinfo = caBundle;
      };
      https = {
        postBuffer = 2048576000;
        sslCAinfo = caBundle;
      };

      filter.lfs = {
        clean = "${pkgs.git-lfs}/bin/git-lfs clean -- %f";
        smudge = "${pkgs.git-lfs}/bin/git-lfs smudge -- %f";
        process = "${pkgs.git-lfs}/bin/git-lfs filter-process";
        required = true;
      };

      safe.directory = "*";
    };
  };

  # Strip auto-generated `[sendemail.*]` sections injected by `accounts.email.accounts`
  # while preserving `programs.git` and `programs.delta` settings
  xdg.configFile."git/config".source = lib.mkForce (
    pkgs.writeText "git-config" (
      (lib.generators.toGitINI (
        lib.filterAttrs (k: _: !(lib.hasPrefix "sendemail." k)) config.programs.git.iniContent
      ))
      + ''

        [include]
        	path = "${pkgs.delta}/share/delta/themes.gitconfig"
      ''
    )
  );
}
