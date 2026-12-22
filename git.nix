{
  config,
  pkgs,
  isNixOS,
  ...
}:

let
  editorBin = if isNixOS then "${pkgs.zed-editor}/bin/zeditor" else "zeditor";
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
        name = "Erik Theisen";
        email = "88679314+emtheisen@users.noreply.github.com";
      };
      init.defaultBranch = "main";

      core = {
        editor = editorBin;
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

      safe.directory = "";
    };
  };
}
