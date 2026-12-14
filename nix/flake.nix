{
  description = "trying out nix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nixvim.url = "github:nix-community/nixvim/nixos-26.11";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";
    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";
    # Pinned: neovim c6486be (2026-12-12) does not build against the bundled
    # libghostty API. Drop this line once nightly builds again.
    neovim-nightly-overlay.inputs.neovim-src.url = "github:neovim/neovim/4fe31d8fbb06f3c085ede7cab8d0490978f35d2a";
    pi.url = "github:earendil-works/pi/stable";
    mach.url = "git+file:///Users/douglaslobo/Developer/mach?ref=main";
  };

  outputs = {
    self,
    nix-darwin,
    home-manager,
    nixvim,
    neovim-nightly-overlay,
    pi,
    mach,
    ...
  }: {
    darwinConfigurations."Douglass-MacBook-Pro" = nix-darwin.lib.darwinSystem {
      specialArgs = {inherit self nixvim neovim-nightly-overlay pi;};
      modules = [
        ./modules/system.nix
        mach.darwinModules.default
        home-manager.darwinModules.home-manager
        ./modules/home.nix
      ];
    };

    # Linux builder VM managed by Mach (see hosts/mach-builder.nix).
    nixosConfigurations.mach-builder = mach.nixosConfigurations.nixos-guest-example.extendModules {
      modules = [ ./hosts/mach-builder.nix ];
    };
  };
}
