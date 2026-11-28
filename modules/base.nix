{ self, config, ... }:
{
  darwinSystemModules = [
    (
      { ... }:
      {
        # nix-darwin manages the Nix installation, the daemon, and
        # /etc/nix/nix.conf. There is no Determinate Nix module anymore.
        nix.enable = true;

        nix.settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];

          trusted-users = [
            config.primaryUser
          ];

        };

        # Used for backwards compatibility, read `darwin-rebuild changelog` before you change!
        system.stateVersion = 6;

        # Expose the flake revision to the system configuration.
        system.configurationRevision = self.rev or self.dirtyRev or null;

        nixpkgs.hostPlatform = "aarch64-darwin";
        nixpkgs.config.allowUnfree = true;
        programs.direnv.enable = true;
        programs.direnv.nix-direnv.enable = true;

        # Enable Touch ID for sudo.
        security.pam.services.sudo_local.touchIdAuth = true;

        environment.variables = {
          EDITOR = "nvim";
          VISUAL = "nvim";
          PAGER = "less";
          LESS = "-R";
        };
      }
    )
  ];
}
