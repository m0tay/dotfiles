{
  pkgs,
  currentSystemUser,
  ...
}: {
  programs.zsh.enable = true;

  users.users.${currentSystemUser} = {
    isNormalUser = true;
    extraGroups = ["wheel"];
    shell = pkgs.zsh;
    # Keep user services (the Rex server) running while logged out.
    linger = true;
    # SSH in from the Mac (fallback if the Mach agent is down).
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPsjhL45CkMIY4eyZcmJRpU3TuydE1G0jKAQQ8YLlfUL douglascnlobo@icloud.com"
    ];
  };

  security.sudo.wheelNeedsPassword = false;
}
