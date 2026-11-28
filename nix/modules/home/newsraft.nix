{config, ...}: let
  dir = "${config.home.homeDirectory}/.dotfiles/nix/modules/home/configs";
  link = config.lib.file.mkOutOfStoreSymlink;
in {
  xdg.configFile."newsraft/config".source = link "${dir}/newsraft.conf";
  xdg.configFile."newsraft/feeds".source = link "${dir}/newsraft.feeds";
}
