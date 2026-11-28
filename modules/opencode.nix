{ inputs, ... }:
{
  darwinSystemModules = [
    (
      { pkgs, ... }:
      let
        system = pkgs.stdenv.hostPlatform.system;
      in
      {
        # OpenCode from llm-agents.nix. The binary is `opencode2`; no
        # `opencode` alias is installed.
        environment.systemPackages = [
          inputs.llm-agents.packages.${system}.opencode2
        ];
      }
    )
  ];
}
