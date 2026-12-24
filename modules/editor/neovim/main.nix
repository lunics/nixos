{ config, inputs, lib, ... }:
let
  nixvim-modules = config.nixvim;
in {
  options.nixvim = lib.mkOption {
    type    = lib.types.deferredModule;
    default = {};
  };

  config = {
    flake-file.inputs.nixvim = {
      url = "github:nix-community/nixvim";
    };

    flake.aspects.neovim.homeManager = { config, pkgs, ... }:{
      imports = [ inputs.nixvim.homeModules.nixvim ];

      _.persistent-home.dirs = [ ".local/state/nvim" ];    # undo history, shada

      programs.nixvim = {
        enable = true;
        defaultEditor = config._.editor == "nvim";  # true if editor = nvim
        nixpkgs.useGlobalPackages = true;   # default = false
        _module.args._options = config._;   # nixvim already use it's own config
                                            # only the `_` namespace: passing the
                                            # whole `config` makes nixvim's nixpkgs
                                            # module force the host config -> inf rec
        imports = [
          nixvim-modules                    # the `nixvim` definitions of every flake module
          ./_opts.nix
          ./_plugins
          ./_autocmds
          ./_keymaps
          ./_colorschemes.nix
        ];
      };
    };
  };
}
