{config, ...}: let
  dir = "${config.home.homeDirectory}/.dotfiles/nix/modules/home/configs";
  link = config.lib.file.mkOutOfStoreSymlink;
in {
  xdg.configFile."neru/config.toml".source = link "${dir}/neru.toml";
}
