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

          # Numtide's cache carries llm-agents.nix builds such as opencode2.
          extra-substituters = [ "https://cache.numtide.com" ];
          extra-trusted-public-keys = [
            "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
          ];

          # Do not warn when evaluating a flake from a dirty Git worktree.
          warn-dirty = false;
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
