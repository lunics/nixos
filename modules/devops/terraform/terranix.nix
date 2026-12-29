{ inputs, ... }:{
  flake-file.inputs.terranix = {
    url = "github:terranix/terranix";
    inputs = {
      nixpkgs.follows     = "nixpkgs";
      flake-parts.follows = "flake-parts";
      systems.follows     = "systems";
      import-tree.follows = "import-tree";
    };
  };

  imports = [ inputs.terranix.flakeModule ];
}
