# Mach (Go, v0.16+) from ~/Developer/mach. Replaces the Rust Homebrew cask.
# The module registers the socket-activated controller; the menu bar item is off.
{...}: {
  programs.mach = {
    enable = true;
    menu.enable = false;
  };
}
