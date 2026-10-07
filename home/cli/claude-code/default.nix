{ pkgs, ... }:
let
  ponytail = pkgs.fetchFromGitHub {
    owner = "DietrichGebert";
    repo = "ponytail";
    rev = "v4.10.0";
    sha256 = "sha256-PES5XrSYx0VBXWVHEDRykGy0SAmJfV/luzy8Gfg0aAQ=";
  };
in {
  programs.claude-code = {
    enable = true;
    commands = {
      story = ./commands/story.md;
      bug = ./commands/bug.md;
    };
    context = ./context.md;
    settings = {
      DISABLE_TELEMETRY = 1;
      CLAUDE_CODE_NO_FLICKER = 1;
    };
    marketplaces = {
      inherit ponytail;
    };
    plugins = {
      inherit ponytail;
    };
  };

  home.sessionVariables = {
    CLAUDE_CODE_NO_FLICKER = 1;
  };
}
