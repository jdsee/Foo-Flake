{ pkgs, lib, ... }:
{
  programs.ghostty = {
    enable = true;
    package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin pkgs.ghostty-bin;
    enableZshIntegration = true;
    installBatSyntax = true;
    installVimSyntax = true;
    themes."silver-point-dark" = {
      palette = [
        "0=#707070"
        "1=#b4b4b4"
        "2=#707070"
        "3=#b4b4b4"
        "4=#707070"
        "5=#b4b4b4"
        "6=#707070"
        "7=#b4b4b4"
        "8=#707070"
        "9=#f4f4f4"
        "10=#b4b4b4"
        "11=#f4f4f4"
        "12=#b4b4b4"
        "13=#f4f4f4"
        "14=#b4b4b4"
        "15=#f4f4f4"
      ];
      background = "#131313";
      foreground = "#b4b4b4";
      "cursor-color" = "#f4f4f4";
      "cursor-text" = "#1a1a1a";
      "selection-background" = "#b4b4b4";
      "selection-foreground" = "#1a1a1a";
    };
    # Colour 15 is the background (#f4f4f4) in Rex; same fix the other way.
    themes."silver-point-light" = {
      palette = [
        "0=#1a1a1a"
        "1=#5c5c5c"
        "2=#8e8e8e"
        "3=#5c5c5c"
        "4=#8e8e8e"
        "5=#5c5c5c"
        "6=#8e8e8e"
        "7=#8e8e8e"
        "8=#5c5c5c"
        "9=#1a1a1a"
        "10=#5c5c5c"
        "11=#1a1a1a"
        "12=#5c5c5c"
        "13=#1a1a1a"
        "14=#5c5c5c"
        "15=#8e8e8e"
      ];
      background = "#f4f4f4";
      foreground = "#1a1a1a";
      "cursor-color" = "#1a1a1a";
      "cursor-text" = "#f4f4f4";
      "selection-background" = "#1a1a1a";
      "selection-foreground" = "#f4f4f4";
    };

    settings = {
      theme = "dark:silver-point-dark,light:silver-point-light";
      font-family = "GeistMono Nerd Font";
      # Rex-style glass: see-through and blurred (Linux needs compositor blur too)
      background-opacity = 0.85;
      background-blur = 20;
      background-opacity-cells = true; # coloured cells (cursor line, bars) are see-through too
      font-size = 15;
      mouse-hide-while-typing = true;
      window-show-tab-bar = "never";
      # macOS: hidden titlebar keeps the close button yabai needs
      window-decoration = if pkgs.stdenv.hostPlatform.isDarwin then "auto" else "none";
      macos-titlebar-style = "hidden";
      gtk-single-instance = true;
      confirm-close-surface = false;
      macos-option-as-alt = "left";

      keybind = [
        "alt+r=reload_config"
        "ctrl+enter=unbind"
      ] ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
        "ctrl+shift+c=copy_to_clipboard"
        "ctrl+shift+v=paste_from_clipboard"
        "ctrl++=increase_font_size:1"
        "ctrl+-=decrease_font_size:1"
        "ctrl+0=reset_font_size"
      ];
    };
  };
}
