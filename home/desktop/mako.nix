{ pkgs, lib, ... }:
let
  nu = lib.getExe pkgs.nushell;
  notificationExpand = ./rofi/rofi-notification.nu;
in
{
  home.packages = with pkgs; [
    libnotify
  ];

  services.mako = {
    enable = true;
    settings = {
      font = "GeistMono Nerd Font 12";
      anchor = "top-center";
      default-timeout = 5000;
      icons = false;
      border-color = "#F79B56";
      border-size = 2;
      padding = "10,20";
      width = 300;
      text-color = "#d3d3d3";
      background-color = "#282828E6";
    };


    extraConfig = ''
      # Middle-click expands the full (untruncated) summary + body in rofi.
      # Left-click keeps mako's default of invoking the notification's own action.
      on-button-middle=exec ${nu} ${notificationExpand} "$id"

      [mode=mute]
      invisible=1

      [mode=light]
      text-color=#2e2e2eff
      background-color=#f2f2f2e6
      border-color=#F79B56
    '';
  };
}
