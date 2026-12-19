# Builds one machine: nix-darwin or NixOS, plus Home Manager for its user.
# Adapted from github.com/mitchellh/nixos-config.
{
  nixpkgs,
  overlays,
  inputs,
}: name: {
  system,
  user,
  darwin ? false,
}: let
  # One person, so one config dir; the login name can differ per machine.
  userDir = ../users/dcnl;

  systemFunc =
    if darwin
    then inputs.nix-darwin.lib.darwinSystem
    else nixpkgs.lib.nixosSystem;
  home-manager =
    if darwin
    then inputs.home-manager.darwinModules
    else inputs.home-manager.nixosModules;

  # Available to every NixOS/nix-darwin and Home Manager module.
  args = {
    inherit inputs;
    currentSystemName = name;
    currentSystemUser = user;
  };
in
  systemFunc {
    specialArgs = args;
    modules = [
      {
        nixpkgs.hostPlatform = system;
        nixpkgs.overlays = overlays;
        nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (nixpkgs.lib.getName pkg) ["claude-code"];
      }

      ../machines/${name}.nix
      "${userDir}/${
        if darwin
        then "darwin"
        else "nixos"
      }.nix"

      home-manager.home-manager
      {
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.backupFileExtension = "bak";
        home-manager.extraSpecialArgs = args;
        home-manager.users.${user} = import "${userDir}/home-manager.nix";
      }
    ];
  }
