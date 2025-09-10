{
  description = "Example nix-darwin system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";
    determinate.inputs.nixpkgs.follows = "nixpkgs";

    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    # nixvim.url = "github:nix-community/nixvim";
    # nixvim.inputs.nixpkgs.follows = "nixpkgs";

    # sshine-nix.url = "github:sshine/nix";
    # sshine-nix.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{ self, nix-darwin, ... }: {
    darwinConfigurations."sshine-m1" = nix-darwin.lib.darwinSystem {
      specialArgs = inputs // { configRev = self.rev or self.dirtyRev or null; };
      modules = [
        ./configuration.nix
        # sshine-nix.nixosModules.vim
        # sshine-nix.nixosModules.zsh
      ];
    };
  };
}
