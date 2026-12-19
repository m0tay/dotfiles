{
  pkgs,
  currentSystemUser,
  ...
}: {
  users.users.${currentSystemUser}.home = "/Users/${currentSystemUser}";
  system.primaryUser = currentSystemUser;

  environment.systemPackages = [pkgs.ollama];

  environment.variables = {
    HOMEBREW_NO_ANALYTICS = "1";
    HOMEBREW_NO_ENV_HINTS = "1";
    # Nix-built claude-code can't find a CA bundle on its own (SSL verification fails).
    NODE_EXTRA_CA_CERTS = "/etc/ssl/certs/ca-certificates.crt";
  };

  launchd.user.agents.ollama = {
    command = "${pkgs.ollama}/bin/ollama serve";
    environment.OLLAMA_CONTEXT_LENGTH = "65536";
    serviceConfig = {
      RunAtLoad = true;
      KeepAlive = true;
    };
  };

  homebrew = {
    enable = true;
    enableZshIntegration = true; # brew shellenv

    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "uninstall"; # remove anything not listed below
    };

    # Casks from third-party taps need their tap listed, or cleanup untaps it.
    taps = [
      "docker/tap"
      "driceroland/tap"
      "qeude/tap"
    ];

    brews = [
      "iproute2mac"
      "pinentry-mac" # Homebrew, not Nix: stable binary keeps the keychain ACL valid
    ];

    casks = [
      "anki"
      "bruno"
      "chatgpt"
      "claude"
      "codex-app"
      "defi"
      "discord"
      "docker/tap/sbx"
      "driceroland/tap/search" # qualified: a different "search" cask exists
      "ghostty"
      "handy"
      "helium-browser"
      "jetbrains-toolbox"
      "kiwix"
      "ladybird"
      "localsend"
      "macusb"
      "modrinth"
      "mongodb-compass"
      "notunes"
      "obsidian"
      "pgadmin4"
      "racket"
      "snapzy"
      "transmission"
      "vorssaint"
      "whatsapp"
      "zed"

      "font-0xproto-nerd-font"
      "font-annotationmono-nerd-font" # TALVEZ: uma Nerd Font chega
    ];
  };
}
