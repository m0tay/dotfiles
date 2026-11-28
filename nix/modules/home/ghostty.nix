{config, ...}: let
  dir = "${config.home.homeDirectory}/.dotfiles/nix/modules/home/configs";
  link = config.lib.file.mkOutOfStoreSymlink;
in {
  xdg.configFile."ghostty/config".source = link "${dir}/ghostty.conf";
  xdg.configFile."ghostty/shaders".source = link "${dir}/ghostty-shaders";
}
