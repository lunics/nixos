{
  flake.aspects.libreoffice.homeManager = { config, lib, pkgs, ... }:{
    _.persistent-home.dirs = [ ".config/libreoffice" ];

    home.packages = with pkgs; [
      libreoffice
    ];
  };
}
