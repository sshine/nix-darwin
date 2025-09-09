list:
  @just --list

switch:
  sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake .#`uname -n`
