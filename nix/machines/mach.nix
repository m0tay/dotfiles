# NixOS guest in a Mach VM. Disks, boot, network and the Mach agent come from
# Mach's guest module. The VM sees only the host folders it was created with
# (`just vm-new`: ~/Downloads, read-only), mounted at the same path. It keeps its
# own clone of this repo in ~/code/dotfiles; changes travel through git.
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

  programs.git.enable = true;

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
