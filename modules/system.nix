{
  lib,
  config,
  inputs,
  ...
}:
{
  options.darwinSystemModules = lib.mkOption {
    type = lib.types.listOf lib.types.raw;
    default = [ ];
    description = ''
      Modules appended to every nix-darwin configuration. Each module file in
      this directory contributes one, so adding a file is enough to include it.
    '';
  };

  config = {
    systems = [ "aarch64-darwin" ];

    perSystem =
      { system, ... }:
      {
        # Use the nix-darwin revision pinned in flake.lock for switching
        # instead of resolving `nix-darwin/master`, which hits the
        # unauthenticated GitHub API and its rate limit.
        packages.darwin-rebuild = inputs.nix-darwin.packages.${system}.darwin-rebuild;
      };

    flake.darwinConfigurations.sshine-m1 = inputs.nix-darwin.lib.darwinSystem {
      specialArgs = inputs;
      modules = [
        inputs.hjem.darwinModules.default
      ]
      ++ config.darwinSystemModules;
    };
  };
}
