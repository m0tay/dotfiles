# Linux remote builder for the Mac's nix-daemon (aarch64-linux), running as a
# Mach NixOS VM. Build the image with:
#   nix build ~/.dotfiles/nix#nixosConfigurations.mach-builder.config.system.build.image
# then: machctl vm create nixos --name nix-builder --image result/nixos-guest.raw
{ lib, ... }:
{
  networking.hostName = "nix-builder";

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # Members of nixbuilders may use this machine as a builder.
  users.groups.nixbuilders = { };
  users.users.nixremote = {
    isNormalUser = true;
    group = "nixbuilders";
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINIwOad8EYJvG6gPT9hoEwZ937VbKi4sF6VP/QerM5/a nix-daemon@mac -> nixos-builder"
    ];
  };

  # The builder has no host share; builds stay inside the VM.
  services.mach-guest.shareUsers = false;

  nix.settings.trusted-users = [ "@nixbuilders" ];
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 14d";
  };
}
