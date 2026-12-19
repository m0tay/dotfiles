# NixOS guest in a Mach VM. Disks, boot, network and the Mach agent come from
# Mach's guest module; the Mac's /Users is mounted at the same path.
{
  inputs,
  currentSystemUser,
  ...
}: {
  imports = [inputs.mach.nixosModules.mach-guest];

  services.mach-guest = {
    enable = true;
    user = currentSystemUser;
  };

  networking.hostName = "mach";
  time.timeZone = "Europe/Lisbon";

  virtualisation.docker.enable = true;

  # Its own tailnet device: the Mac's Tailscale doesn't route traffic from VMs.
  # Log in once with `sudo tailscale up`; the state survives rebuilds.
  services.tailscale.enable = true;

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # The shared repos show up owned by root, so Git (and Nix's flake fetcher) refuse them.
  programs.git = {
    enable = true;
    config.safe.directory = [
      "/Users/douglaslobo/.dotfiles"
      "/Users/douglaslobo/Developer/mach"
    ];
  };

  nix.settings = {
    experimental-features = ["nix-command" "flakes"];
    trusted-users = ["@wheel"];
  };
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 14d";
  };

  system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;
  system.stateVersion = "26.11";
}
