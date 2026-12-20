{
  description = "Douglas's machines: a MacBook (nix-darwin) and a Mach NixOS VM";

  inputs = {
    # Everything comes from stable; the overlay below picks single packages from unstable.
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nixvim.url = "github:nix-community/nixvim/nixos-26.11";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";
    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";

    # Mach host module (Mac) and guest module (VM), pinned to a release so work on
    # Mach's main branch never changes the Mach you use daily. Bump with `just mach-bump TAG`.
    mach.url = "github:m0tay/mach/v0.40.0";

    # Rex server for the VM. On the Mac, Rex.app ships and updates its own CLI.
    rex.url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
    rex.inputs.nixpkgs.follows = "nixpkgs";

    # Tangled CLI (atproto forge, knot.dcnl.dev).
    tangled.url = "git+https://tangled.org/tangled.org/core";
  };

  outputs = {nixpkgs, ...} @ inputs: let
    overlays = [
      (_final: prev: let
        system = prev.stdenv.hostPlatform.system;
        unstable = inputs.nixpkgs-unstable.legacyPackages.${system};
      in {
        # Use the overlay's own build (pinned to its nixpkgs and libghostty); applying
        # its overlay to our nixpkgs builds nightly against an older libghostty.
        neovim-unwrapped = inputs.neovim-nightly-overlay.packages.${system}.neovim;

        pi-coding-agent = unstable.pi-coding-agent;
      })
    ];

    mkSystem = import ./lib/mksystem.nix {inherit nixpkgs overlays inputs;};
  in {
    darwinConfigurations.mbpro = mkSystem "mbpro" {
      system = "aarch64-darwin";
      user = "douglaslobo";
      darwin = true;
    };

    nixosConfigurations.mach = mkSystem "mach" {
      system = "aarch64-linux";
      user = "dcnl";
    };
  };
}
