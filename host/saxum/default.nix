{ pkgs, inputs, ... }: {
  imports = [
    ./hardware.nix
    ../common.nix
    ../nixos/global
    ../nixos/users/jdsee

    ../nixos/systemd-boot.nix
    ../nixos/yubikey.nix
    ../nixos/nvidia.nix
    ../nixos/obs-virtual-cam.nix
    ../nixos/steam.nix

    ../nixos/services/docker.nix
    ../nixos/services/greetd.nix
    ../nixos/services/pipewire.nix
    ../nixos/services/polkit.nix
    ../nixos/services/kanata.nix
  ];

  system.stateVersion = "24.05";

  home-manager.sharedModules = [ inputs.linked-planet.homeManagerModules.linked-planet ];

  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.initrd.luks.devices."luks-059042ae-dbcd-4cb8-bb6d-87e4ab50830f".device = "/dev/disk/by-uuid/059042ae-dbcd-4cb8-bb6d-87e4ab50830f";
  boot.supportedFilesystems = [ "ntfs" ];

  networking = {
    hostName = "saxum";
    networkmanager = {
      enable = true;
      plugins = with pkgs; [
        networkmanager-openvpn
        networkmanager-openconnect
      ];
    };
  };

  powerManagement.powertop.enable = true;
  environment.systemPackages = with pkgs; [
    openssl
  ];

  environment.pathsToLink = [ "/share/applications" "/share/xdg-desktop-portal" ];

  security = {
    rtkit.enable = true;
    pki.certificateFiles = builtins.map (name: ../../secrets/cert + "/${name}")
      (builtins.attrNames (builtins.readDir ../../secrets/cert));
  };

  programs = {
    dconf.enable = true;
    kdeconnect.enable = false;
  };

  services = {
    dbus.enable = true;
    blueman.enable = true;
    openssh.enable = false;
    udisks2.enable = true;
    hardware.bolt.enable = true;
    printing.enable = true;
    usbmuxd.enable = true;
  };

  systemd.services = {
    NetworkManager-wait-online.enable = false;
    systemd-udevd.restartIfChanged = false;
  };

  hardware = {
    bluetooth.enable = true;
  };
}
