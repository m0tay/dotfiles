{
  config,
  inputs,
  ...
}: {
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

  # Determinate Nix (nix.enable = false) reads this file; nix-darwin can't set
  # nix.settings, so Mach's builder record is added here. The hash lets nix-darwin
  # take over the installer-written file. After a change, reload the daemon once:
  #   sudo launchctl kickstart -k system/systems.determinate.nix-daemon
  environment.etc."nix/nix.custom.conf" = {
    knownSha256Hashes = ["6e65fc3c2f8a6266378a6fc9a0fd8b60f4171cd4f786e1cad5035ec8588dacd8"];
    text = ''
      extra-substituters = https://nix-community.cachix.org
      extra-trusted-public-keys = nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=
      builders-use-substitutes = true
      builders = @${config.programs.mach.stateDir}/linux-builder/machines
    '';
  };

  system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;
  system.stateVersion = 6;
  nix.enable = false;
}
