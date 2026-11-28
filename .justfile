alias s := switch

default: switch

[linux]
switch host="saxum":
  sudo -v && nixos-rebuild switch --flake ~/foo-flake#{{host}} --sudo
  reset-theme

[macos]
switch host="lumia":
  home-manager switch --flake ~/foo-flake#jdsee@{{host}}

conflict:
  journalctl -xe --unit home-manager-jdsee.service | grep --color -iE "in the way|existing file '[^']+'"
