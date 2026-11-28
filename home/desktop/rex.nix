{ pkgs, inputs, config, ... }: {
  imports = [ inputs.rex.homeManagerModules.default ];

  programs.rex.enable = true;
  # would make HM own ~/.ssh/config; we include the guard ourselves instead
  programs.rex.sshGuard = false;
  services.rex.enable = true;

  # included from hand-written ~/.ssh/config
  xdg.configFile."rex/ssh_guard.conf".source =
    "${config.programs.rex.package}/share/rex/ssh_config.d/50-rex.conf";

  home.packages = [
    inputs.renux.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
