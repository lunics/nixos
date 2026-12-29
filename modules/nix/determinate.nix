{ inputs, ... }:{
  flake-file.inputs = {
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
    # no follows: it changes the determinate-nix drv hash, FlakeHub Cache misses and nix rebuilds locally
  };

  flake.aspects.determinate = {
    nixos = { lib, ... }:{
      imports = [ inputs.determinate.nixosModules.default ];

      determinate.enable = true;    # swaps nix-daemon for determinate-nixd

      # determinate-nixd already gcs on disk pressure, mkForce overrides garbage_collector.nix
      ## nixd only frees unrooted paths, old generations are no longer pruned by --delete-older-than
      nix.gc.automatic = lib.mkForce false;
    };

    homeManager = { lib, ... }:{
      imports = [ inputs.determinate.homeManagerModules.default ];    # nix.package = null, keeps a non-determinate nix off the PATH

      nix.gc.automatic = lib.mkForce false;    # same reason as the nixos side, nix-home.nix enables it

      programs.zsh.initContent = ''
        command -v determinate-nixd >/dev/null && eval "$(determinate-nixd completion zsh)"
      '';
    };
  };
}
