{
  pkgs,
  currentSystemUser,
  ...
}: {
  programs.zsh.enable = true;

  users.users.${currentSystemUser} = {
    isNormalUser = true;
    extraGroups = ["wheel" "docker"];
    shell = pkgs.zsh;
    # Keep user services (the Rex server) running while logged out.
    linger = true;
    # SSH in from the Mac (fallback if the Mach agent is down).
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPsjhL45CkMIY4eyZcmJRpU3TuydE1G0jKAQQ8YLlfUL douglascnlobo@icloud.com"
    ];
  };

  security.sudo.wheelNeedsPassword = false;

  # Projects live in the VM (push often); a recreated VM gets the folder back.
  systemd.tmpfiles.rules = ["d /home/${currentSystemUser}/code 0755 ${currentSystemUser} users -"];
}
