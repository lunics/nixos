{ config, inputs, lib, ... }:{
  options.nixvim = lib.mkOption {
    type    = lib.types.deferredModule;
    default = {};
  };

  config = {
    flake-file.inputs.nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows     = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    flake.aspects.nixvim.homeManager = hm@{ ... }:{    # hm: `config` stays the flake one, for config.nixvim
      imports = [ inputs.nixvim.homeModules.nixvim ];

      _.persistent-home.dirs = [ ".local/state/nvim" ];    # undo history, shada

      programs.nixvim = {
        enable = true;
        defaultEditor = hm.config._.editor == "nvim";  # true if editor = nvim
        nixpkgs.useGlobalPackages = true;   # default = false
        imports = [ config.nixvim ];        # the `nixvim` definitions of every flake module
      };
    };
  };
}
