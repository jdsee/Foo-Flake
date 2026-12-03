{ ... }: {
  programs.pi-coding-agent = {
    enable = true;
    settings = {
      packages = [
        "npm:pi-diff"
        "npm:@dietrichgebert/ponytail"
      ];
    };
  };
}
