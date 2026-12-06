{ config, pkgs, ... }:

{
  # Centralized Package Registrations for version control
  home.packages = with pkgs; [
    git
    git-lfs
    gh # GitHub CLI
    delta
  ];

  programs.delta = {
    enable = true;
    enableGitIntegration = true;

    options = {
      features = "tokyonight_night";
      dark = true;
      line-numbers = true;

      # Crisp layout styles for standard diff visualization
      minus-style = "syntax #330011";
      minus-emph-style = "syntax bold #80002a";
      plus-style = "syntax #001a00";
      plus-emph-style = "syntax bold #003300";
      zero-style = "syntax";
    };
  };

  programs.git = {
    enable = true;

    # Injects a bundle of dozens of delta themes cleanly as a path type
    includes = [
      {
        path = pkgs.fetchFromGitHub {
          owner = "dandavison";
          repo = "delta";
          rev = "main";
          sha256 = "sha256-EJ2UraZ4uDBviMgbah+0szgyNcHqVb5yMa6avVcLd+4=";
        } + "/themes.gitconfig";
      }
    ];

    settings = {
      user.name = "Erik Theisen";
      user.email = "88679314+emtheisen@users.noreply.github.com";
      init.defaultBranch = "main";

      core = {
        editor = "${pkgs.zed-editor}/bin/zeditor";
        pager = "${pkgs.delta}/bin/delta";
        excludesfile = "${config.home.homeDirectory}/.gitignore_global";
      };

      interactive = {
        diffFilter = "${pkgs.delta}/bin/delta --color-only";
      };

      delta = {
        navigate = true;
        hyperlinks = true;
        side-by-side = true;
        hyperlinks-file-link-format = "${pkgs.zed-editor}/bin/zeditor {path}:{line}:{column}";
        line-numbers = true;
        true-color = "always";
      };

      merge.conflictStyle = "zdiff3";

      credential.helper = "store";
      "credential \"https://github.com\"".helper = "!${pkgs.gh}/bin/gh auth git-credential";
      "credential \"https://gist.github.com\"".helper = "!${pkgs.gh}/bin/gh auth git-credential";

      http = {
        postBuffer = 2048576000;
        sslCAinfo = "/etc/ssl/certs/ca-certificates.crt";
      };
      https = {
        postBuffer = 2048576000;
        sslCAinfo = "/etc/ssl/certs/ca-certificates.crt";
      };

      filter.lfs = {
        clean = "${pkgs.git-lfs}/git-lfs/bin/git-lfs clean -- %f";
        smudge = "${pkgs.git-lfs}/git-lfs/bin/git-lfs smudge -- %f";
        process = "${pkgs.git-lfs}/git-lfs/bin/git-lfs filter-process";
        required = true;
      };

      safe.directory = "";
    };
  };
}
