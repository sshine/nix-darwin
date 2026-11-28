{ ... }:
{
  darwinSystemModules = [
    (
      { pkgs, ... }:
      {
        environment.systemPackages = [
          (pkgs.vscode-with-extensions.override {
            vscode = pkgs.vscodium;
            vscodeExtensions = with pkgs.vscode-extensions; [
              eamodio.gitlens
              asvetliakov.vscode-neovim
              skellock.just
              myriad-dreamin.tinymist

              bbenoist.nix
              kamadorueda.alejandra

              rust-lang.rust-analyzer
              serayuzgur.crates
              tamasfe.even-better-toml
              mkhl.direnv
            ];
          })
        ];
      }
    )
  ];
}
