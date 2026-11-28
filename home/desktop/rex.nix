{ pkgs, lib, inputs, config, ... }: {
  imports = [ inputs.rex.homeManagerModules.default ];

  programs.rex.enable = true;
  # would make HM own ~/.ssh/config; we include the guard ourselves instead
  programs.rex.sshGuard = false;
  # macOS: the Rex app runs the server
  services.rex.enable = pkgs.stdenv.hostPlatform.isLinux;

  # included from hand-written ~/.ssh/config
  xdg.configFile."rex/ssh_guard.conf".source =
    "${config.programs.rex.package}/share/rex/ssh_config.d/50-rex.conf";

  # renux ships no macOS build
  home.packages = lib.optionals (inputs.renux.packages ? ${pkgs.stdenv.hostPlatform.system}) [
    inputs.renux.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
