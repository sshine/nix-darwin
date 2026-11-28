{ inputs, ... }:
{
  darwinSystemModules = [
    (
      { pkgs, ... }:
      {
        # `truck-bin` is the prebuilt macOS tarball from the pinned truck-cli
        # release, wrapped with gh and git on PATH. Installing it needs no Rust
        # toolchain.
        environment.systemPackages = [
          inputs.truck-cli.packages.${pkgs.stdenv.hostPlatform.system}.truck-bin
        ];
      }
    )
  ];
}
