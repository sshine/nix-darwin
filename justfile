list:
  @just --list

switch:
  sudo darwin-rebuild switch --flake .#$(uname -n)
