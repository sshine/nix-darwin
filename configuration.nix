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

  # Automatically load shell.nix / default.nix
  programs.direnv.enable = true;
  programs.direnv.nix-direnv.enable = true;

  # Enable Touch ID for sudo
  security.pam.services.sudo_local.touchIdAuth = true;

  # Set default editor
  environment.variables.EDITOR = "nvim";

  # What to install
  environment.systemPackages = [
    pkgs.neovim
    pkgs.just
    pkgs.jq
    pkgs.fd
    pkgs.ripgrep
    pkgs.nmap
    pkgs.claude-code
    pkgs.opencode
    pkgs.cmake
    pkgs.lefthook
    pkgs.hcloud-upload-image
    # claudebox.packages.aarch64-darwin.default
  ];
}
