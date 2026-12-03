{ lib, ... }: {
  options.wallpaper = lib.mkOption {
    type = lib.types.attrsOf (lib.types.attrsOf (lib.types.path));
    default = {
      light = {
        primary = ./resources/ninhbinh_wter.JPG;
        secondary = ./resources/zen-coder-2-portrait-light.png;
      };
      dark = {
        primary = ./resources/ninhbinh_wter_color.JPG;
        secondary = ./resources/zen-coder-portrait-dark.png;
      };
    };
    description = "Wallpaper configuration";
  };
}
