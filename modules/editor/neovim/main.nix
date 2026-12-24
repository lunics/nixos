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

    flake.aspects = { aspects, ... }:{
      neovim.includes = [ aspects.nixvim ];    # alias, a host can include neovim or nixvim

      nixvim.homeManager = {
        imports = [ inputs.nixvim.homeModules.nixvim ];

        _ = {
          persistent-home.dirs = [ ".local/state/nvim" ];    # undo history, shada
          editor               = lib.mkDefault "nvim";        # a host can still pick another editor
        };

        programs.nixvim = {
          enable = true;
          defaultEditor = false;              # this flake exports EDITOR and VISUAL itself
          nixpkgs.useGlobalPackages = true;   # reuse the host nixpkgs and its overlays instead of nixvim's own
          imports = [ config.nixvim ];        # the `nixvim` definitions of every flake module
        };
      };
    };
  };
}
