list:
  @just --list

switch:
  sudo --preserve-env=SSH_AUTH_SOCK darwin-rebuild switch --flake .#$(uname -n)
