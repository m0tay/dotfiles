{
  lib,
  pkgs,
  neovim-nightly-overlay,
  pi,
  ...
}: {
  nixpkgs.overlays = [neovim-nightly-overlay.overlays.default];
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) ["claude-code"];

  launchd.user.agents.ollama = {
    command = "${pkgs.ollama}/bin/ollama serve";
    environment.OLLAMA_CONTEXT_LENGTH = "65536";
    serviceConfig = {
      RunAtLoad = true;
      KeepAlive = true;
    };
  };

  environment.systemPackages = with pkgs; [
    kubectl
    bat
    fastfetch
    direnv
    nh
    tree

    uutils-coreutils-noprefix
    fzf
    fd
    ripgrep
    tmux
    htop
    curl
    wget
    rename
    stow
    yq-go
    just
    tealdeer
    yazi
    micro
    gh
    gnupg
    pinentry_mac
    pandoc
    typst
    newsraft
    nixd
    alejandra
    codex
    claude-code
    ollama
    pi.packages.${pkgs.stdenv.hostPlatform.system}.default
    btop

    nmap
    ipcalc
    wireguard-tools
    httpie
    opentofu
    awscli2

    go
    nodejs
    rustup
    uv
    gnumake
    tree-sitter
    harper
  ];
}
