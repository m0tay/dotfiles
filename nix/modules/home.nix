{
  lib,
  pkgs,
  nixvim,
  neovim-nightly-overlay,
  pi,
  ...
}: {
  # Use the overlay's own build (pinned to its nixpkgs and libghostty); applying
  # its overlay to our nixpkgs builds nightly against an older libghostty.
  nixpkgs.overlays = [
    (final: prev: {
      neovim-unwrapped = neovim-nightly-overlay.packages.${prev.stdenv.hostPlatform.system}.neovim;
    })
  ];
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

  homebrew = {
    enable = true;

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
      "y3owk1n/tap"
    ];

    brews = [
      "iproute2mac"
      "pinentry-mac" # Homebrew, not Nix: stable binary keeps the keychain ACL valid
      "tailscale"
      "uutils-diffutils"
      "uutils-findutils"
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
      "dotnet-sdk"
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
      "neru"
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


  # Mach (Go, v0.16+) from ~/Developer/mach. Replaces the Rust Homebrew cask.
  # The module registers the socket-activated controller; the menu bar item is off.
  programs.mach = {
    enable = true;
    menu.enable = false;
    # Root mach-networkd helper: named vmnet networks for `machctl vm create --network dev`.
    networking = {
      enable = true;
      uid = 501;
      networks.dev = {
        mode = "shared";
        cidr = "192.168.106.0/24";
        gateway = "192.168.106.1";
        dhcp.start = "192.168.106.2";
        dhcp.end = "192.168.106.99";
        pool.start = "192.168.106.100";
        pool.end = "192.168.106.254";
      };
      # Bridged onto Wi-Fi: VMs take an address from the LAN's DHCP server.
      networks.lan = {
        mode = "bridged";
        interface = "en0";
      };
    };
  };

  users.users.douglaslobo.home = "/Users/douglaslobo";

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "bak";
    users.douglaslobo = {
      xdg.enable = true;
      imports =
        [
          nixvim.homeModules.nixvim
        ]
        ++ lib.fileset.toList (
          lib.fileset.fileFilter (file: file.hasExt "nix") ./home
        );
      home.stateVersion = "26.05";
    };
  };
}
