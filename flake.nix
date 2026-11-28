{
  description = "Simon Shine's nix-darwin flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";

    import-tree.url = "github:denful/import-tree";

    hjem.url = "github:feel-co/hjem";
    hjem.inputs.nixpkgs.follows = "nixpkgs";

    nixvim.url = "github:nix-community/nixvim";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";

    llm-agents.url = "github:numtide/llm-agents.nix";
    llm-agents.inputs.nixpkgs.follows = "nixpkgs";

    treefmt-nix.url = "github:numtide/treefmt-nix";
    treefmt-nix.inputs.nixpkgs.follows = "nixpkgs";

    walltime-rs.url = "github:sshine/walltime-rs";
    walltime-rs.inputs.nixpkgs.follows = "nixpkgs";

    hashpinner.url = "github:sshine/hashpinner";
    hashpinner.inputs.nixpkgs.follows = "nixpkgs";
    hashpinner.inputs.flake-parts.follows = "flake-parts";
    hashpinner.inputs.treefmt-nix.follows = "treefmt-nix";

    agency-manager.url = "github:sshine/agency-manager";
    agency-manager.inputs.nixpkgs.follows = "nixpkgs";
    agency-manager.inputs.flake-parts.follows = "flake-parts";
    agency-manager.inputs.import-tree.follows = "import-tree";
    agency-manager.inputs.treefmt-nix.follows = "treefmt-nix";

    truck-cli.url = "github:sshine/truck-cli";
    truck-cli.inputs.nixpkgs.follows = "nixpkgs";

    bubblebox.url = "github:nix-tools/bubblebox";
    bubblebox.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{ flake-parts, import-tree, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        (import-tree ./modules)
      ];
    };
}
