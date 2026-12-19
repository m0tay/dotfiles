{pkgs, ...}: {
  programs.git = {
    enable = true;

    signing = {
      key = "C17A78D5551E2126ED7D60EFB51E5F7876988A66";
      # The GPG key lives only on the Mac.
      signByDefault = pkgs.stdenv.hostPlatform.isDarwin;
    };

    ignores = [
      "**/.claude/settings.local.json"
    ];

    settings = {
      user = {
        name = "Douglas Lobo";
        email = "douglascnlobo@icloud.com";
      };

      init.defaultBranch = "main";
      core.autocrlf = "input";
      merge.tool = "nvimdiff";
      diff.tool = "nvimdiff";
      difftool.prompt = false;
      rebase.autostash = true;
    };
  };
}
