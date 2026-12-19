{pkgs, ...}: let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
in {
  programs.git = {
    enable = true;

    # Mac: the GPG key that lives only there. VM: its own SSH key (made on first
    # activation, see home-manager.nix); add its .pub to Codeberg/GitHub as a signing key.
    signing =
      if isDarwin
      then {
        format = "openpgp";
        key = "C17A78D5551E2126ED7D60EFB51E5F7876988A66";
        signByDefault = true;
      }
      else {
        format = "ssh";
        key = "~/.ssh/id_ed25519.pub";
        signByDefault = true;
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
