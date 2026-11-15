{
  pkgs,
  neovim-nightly-overlay,
  ...
}: {
  nixpkgs.overlays = [neovim-nightly-overlay.overlays.default];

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
    btop

    nmap
    ipcalc
    wireguard-tools
    httpie
    opentofu
    awscli2

    go
    rustup
    uv
    gnumake
    tree-sitter
    harper
  ];
}
