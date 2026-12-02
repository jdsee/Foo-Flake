{ pkgs, config, ... }: {
  home.packages = [ pkgs.mango ];

  # Live link to the repo, so edits apply via auto_reload_config without a rebuild
  xdg.configFile."mango/config.toml".source = config.lib.file.mkOutOfStoreSymlink
    "${config.home.homeDirectory}/foo-flake/home/desktop/mango/config.toml";
}
