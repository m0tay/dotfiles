{
  inputs,
  lib,
  pkgs,
  ...
}: let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
in {
  imports = [
    inputs.nixvim.homeModules.nixvim
    inputs.rex.homeManagerModules.default
    inputs.tangled.homeManagerModules.cli
    ./home/git.nix
    ./home/nvim.nix
    ./home/zsh.nix
  ];

  xdg.enable = true;
  programs.bat.enable = true;

  # Personal Rex server in the VM, reached from Rex for Mac over SSH.
  services.rex.enable = isLinux;
  # Mac only for now: compiling it needs more than the VM's 8 GB (rustc was OOM-killed).
  programs.tangled.enable = isDarwin;
  # Needed for Rex's SSH terminfo fallback; on the Mac ~/.ssh/config stays hand-written.
  programs.ssh = {
    enable = isLinux;
    enableDefaultConfig = false;
    # The Mac's id_github, copied into the VM by hand (not in git): GitHub and the knot.
    matchBlocks."github.com knot.dcnl.dev" = {
      identityFile = "~/.ssh/id_github";
      identitiesOnly = true;
      addKeysToAgent = "yes";
    };
  };
  services.ssh-agent.enable = isLinux;

  # The VM's own SSH key (git push + commit signing). Generated in the VM, never copied;
  # a recreated VM makes a new one, so add its .pub to the forges again.
  home.activation.sshKey = lib.mkIf isLinux (lib.hm.dag.entryAfter ["writeBoundary"] ''
    if [ ! -e "$HOME/.ssh/id_ed25519" ]; then
      run mkdir -p -m 700 "$HOME/.ssh"
      run ${pkgs.openssh}/bin/ssh-keygen -q -t ed25519 -N "" -C "dcnl@mach" -f "$HOME/.ssh/id_ed25519"
    fi
  '');

  # The Mac is the terminal and GUI host; development happens in the VM.
  home.packages = with pkgs;
  # Both: a comfortable shell anywhere
    [
      # uutils over the system's BSD (macOS) or GNU (NixOS) tools
      uutils-coreutils-noprefix
      uutils-findutils
      uutils-diffutils

      btop
      curl
      fastfetch
      fd
      fzf
      gh
      just
      micro
      rename
      ripgrep
      tealdeer
      tree
      wget
      yq-go

      # Nix tooling on both, so the config stays editable without the VM
      alejandra
      nixd

      pi-coding-agent
    ]
    # Mac: AI CLIs, and GPG for the signing key that lives here
    ++ lib.optionals isDarwin [
      claude-code
      codex
      gnupg
    ]
    # VM: development
    ++ lib.optionals isLinux [
      # Copy to the Mac's clipboard from the headless VM through the terminal (OSC 52).
      (writeShellScriptBin "pbcopy" ''
        printf '\033]52;c;%s\a' "$(${coreutils}/bin/base64 -w0)" > /dev/tty
      '')

      gcc # NixOS has no C compiler by default (cargo, cgo, uv builds need one)
      gnumake
      go
      harper
      nodejs
      rustup
      tree-sitter
      uv

      nh

      awscli2
      httpie
      ipcalc
      kubectl
      nmap
      opentofu
      wireguard-tools

      pandoc
      typst
      yazi
    ];

  home.stateVersion = "26.05";
}
