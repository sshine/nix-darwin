list:
  @just --list

switch:
  sudo nix --extra-experimental-features nix-command flakes \
    run nix-darwin/master#darwin-rebuild -- switch --flake .#`uname -n`
