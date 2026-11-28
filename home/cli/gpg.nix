{ pkgs, ... }: {

  programs.gpg.enable = true;

  services = {
    ssh-agent.enable = false;
    gpg-agent = {
      enable = true;
      enableSshSupport = true;
      pinentry.package =
        if pkgs.stdenv.hostPlatform.isDarwin
        then pkgs.pinentry_mac
        else pkgs.pinentry-rofi;
    };
  };
}
