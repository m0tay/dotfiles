{inputs, ...}: {
  imports = [inputs.mach.darwinModules.default];

  services.tailscale.enable = true;

  security.pam.services.sudo_local.touchIdAuth = true;
  security.pam.services.sudo_local.reattach = true;

  system.defaults = {
    dock = {
      autohide = true;
      show-recents = false;
      mru-spaces = false;
    };

    finder = {
      AppleShowAllExtensions = true;
      FXPreferredViewStyle = "Nlsv";
      ShowPathbar = true;
    };
  };

  # Mach from its pinned release (flake input `mach`).
  # The module registers the socket-activated controller; the menu bar item is off.
  programs.mach = {
    enable = true;
    menu.enable = false;
    # Mach-managed Linux VM that Nix on the Mac uses as a remote builder (aarch64-linux).
    linuxBuilder.enable = true;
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

  system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;
  system.stateVersion = 6;
  nix.enable = false;
}
