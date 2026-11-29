{ pkgs, lib, ... }:
{
  programs.ghostty = {
    enable = true;
    # nixpkgs only builds ghostty on Linux; ghostty-bin is the official macOS release
    package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin pkgs.ghostty-bin;
    enableZshIntegration = true;
    installBatSyntax = true;
    installVimSyntax = true;
    # Neobones Dark sets palette color 0 (black) equal to the background,
    # so anything printed in plain black is invisible; override just that.
    themes."neobones-dark-fixed" = {
      palette = [
        "0=#55646d"
        "1=#de6e7c"
        "2=#90ff6b"
        "3=#b77e64"
        "4=#8190d4"
        "5=#b279a7"
        "6=#66a5ad"
        "7=#c6d5cf"
        "8=#334652"
        "9=#e8838f"
        "10=#a0ff85"
        "11=#d68c67"
        "12=#92a0e2"
        "13=#cf86c1"
        "14=#65b8c1"
        "15=#98a39e"
      ];
      background = "#0f191f";
      foreground = "#c6d5cf";
      "cursor-color" = "#ceddd7";
      "cursor-text" = "#0f191f";
      "selection-background" = "#3a3e3d";
      "selection-foreground" = "#c6d5cf";
    };

    settings = {
      theme = "dark:neobones-dark-fixed,light:Neobones Light";
      font-family = "GeistMono Nerd Font";
      font-size = 15;
      mouse-hide-while-typing = true;
      gtk-tabs-location = "hidden";
      # macOS: hidden titlebar keeps the close button yabai needs
      window-decoration = if pkgs.stdenv.hostPlatform.isDarwin then "auto" else "none";
      macos-titlebar-style = "hidden";
      gtk-single-instance = true;
      confirm-close-surface = false;
      # right option stays a compose key for EurKEY umlauts (eurkey.nix)
      macos-option-as-alt = "left";

      keybind = [
        "alt+r=reload_config"
        "ctrl+enter=unbind"
      ] ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
        # Linux-style terminal copy/paste (Karabiner leaves ctrl alone in Ghostty)
        "ctrl+shift+c=copy_to_clipboard"
        "ctrl+shift+v=paste_from_clipboard"
        "ctrl++=increase_font_size:1"
        "ctrl+-=decrease_font_size:1"
        "ctrl+0=reset_font_size"
      ];
    };
  };
}
