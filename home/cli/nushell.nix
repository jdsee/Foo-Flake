{ ... }:
{
  programs.nushell = {
    enable = true;
    loadSessionVariables = true;
    configFile.text = ''
    '';
  };
}
