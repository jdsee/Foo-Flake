{ ... }:
{
  imports = [
    ./nix.nix
    ./cli
    ./nvim
    ./desktop/fonts.nix
    ./desktop/ghostty.nix
    ./desktop/rex.nix
    ./desktop/jankyborders.nix
    ./desktop/karabiner
    ./apps/firefox.nix
  ];

  # Real copies instead of symlinks, so Spotlight/Launchpad find the apps
  targets.darwin = {
    copyApps.enable = true;
    linkApps.enable = false;
  };

  # no "Last login" line in new terminals
  home.file.".hushlogin".text = "";
}
