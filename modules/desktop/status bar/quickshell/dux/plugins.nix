{ inputs, ... }:{
  flake-file.inputs.dux-plugin-registry = {
    url = "github:duxlabs-dev/dux-plugin-registry";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.aspects.dux.homeManager = { config, pkgs, ... }:{
    imports = [ inputs.dux-plugin-registry.nixosModules.default ];

    programs.dank-material-shell = {
      managePluginSettings = true;
    
      plugins = {
        dankBatteryAlerts.enable = false;
        dockerManager.enable     = false;

        mediaPlayer = {
          enable = true;
          settings = {
            preferredSource = "spotify";
          };
        };
      };
    };
  };
}
