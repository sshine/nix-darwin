{
  description = "Simon Shine's nix-darwin flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";
    determinate.inputs.nixpkgs.follows = "nixpkgs";

    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    hjem.url = "github:feel-co/hjem";
    hjem.inputs.nixpkgs.follows = "nixpkgs";

    nixvim.url = "github:nix-community/nixvim";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";

    sshine-nix.url = "git+ssh://git@github.com/sshine/nix";
    sshine-nix.inputs.nixpkgs.follows = "nixpkgs";

    claudebox.url = "github:numtide/claudebox";
    claudebox.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{ self, ... }: {
    darwinConfigurations."sshine-m1" = inputs.nix-darwin.lib.darwinSystem {
      specialArgs = inputs // { configRev = self.rev or self.dirtyRev or null; };
      modules = [
        inputs.hjem.darwinModules.default
        inputs.sshine-nix.darwinModules.zsh

        ./configuration.nix
        ./hjem.nix
      ];
    };
  };
}
