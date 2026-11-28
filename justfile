list:
  @just --list --unsorted

# Apply the system configuration (sudo).
switch:
  # Use the darwin-rebuild pinned in flake.lock: `nix-darwin/master` hits the
  # unauthenticated GitHub API and its rate limit. -H gives root its own HOME
  # (/var/root) instead of the invoking user's home. Resolve nix to an absolute
  # path so sudo does not need the invoking user's PATH.
  sudo -H --preserve-env=SSH_AUTH_SOCK "$(command -v nix)" \
    --option warn-dirty false \
    --extra-experimental-features 'nix-command flakes' \
    run .#darwin-rebuild -- switch --flake .#sshine-m1

# Format the flake and its modules.
fmt:
  nix fmt

# Update all flake inputs.
update:
  nix flake update
