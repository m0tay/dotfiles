{
  description = "trying out nix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nixvim.url = "github:nix-community/nixvim/nixos-26.05";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";
    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";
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
        ./modules/packages.nix
        ./modules/homebrew.nix
        mach.darwinModules.default
        ./modules/mach.nix
        home-manager.darwinModules.home-manager
        ./modules/home.nix
      ];
    };
  };
}
