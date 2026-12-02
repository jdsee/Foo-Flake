{ pkgs, lib, inputs, config, ... }: {
  imports = [ inputs.rex.homeManagerModules.default ];

  programs.rex = {
    enable = true;
    sshGuard = false; # would make HM own ~/.ssh/config; we include the guard ourselves instead
  };

  services.rex.enable = pkgs.stdenv.hostPlatform.isLinux;

  xdg.configFile."rex/init.lua".source = config.lib.file.mkOutOfStoreSymlink
    "${config.home.homeDirectory}/foo-flake/home/desktop/rex/init.lua";
  xdg.configFile."rex/sessionizer.lua".source = config.lib.file.mkOutOfStoreSymlink
    "${config.home.homeDirectory}/foo-flake/home/desktop/rex/sessionizer.lua";

  # included from ~/.ssh/config
  xdg.configFile."rex/ssh_guard.conf".source =
    "${config.programs.rex.package}/share/rex/ssh_config.d/50-rex.conf";

  home.packages = lib.optionals (inputs.renux.packages ? ${pkgs.stdenv.hostPlatform.system}) [
    inputs.renux.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
