{ pkgs, determinate, configRev, ... }: {
  # Add the Determinate nix-darwin module
  imports = [
    determinate.darwinModules.default
  ];

  # Let Determinate Nix handle Nix configuration
  nix.enable = false;

  # ...
  system.configurationRevision = configRev;

  # Necessary for using flakes on this system.
  nix.settings.experimental-features = "nix-command flakes";

  # Used for backwards compatibility, please read the changelog before changing.
  # $ darwin-rebuild changelog
  system.stateVersion = 6;

  # The platform the configuration will be used on.
  nixpkgs.hostPlatform = "aarch64-darwin";

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # What to install
  environment.systemPackages = [
    pkgs.vim
    pkgs.just
    pkgs.claude-code
  ];
}
