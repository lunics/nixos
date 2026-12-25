{
  flake.aspects.open-iscsi.nixos = { config, lib, pkgs, ... }:{
    services.openiscsi = {
      enable             = lib.mkDefault config._.longhorn;
      package            = pkgs.openiscsi;
      name               = "iqn.2020-08.org.linux-iscsi.initiatorhost:example";
      extraConfigFile    = null;
      extraConfig        = "";
      enableAutoLoginOut = false;
      discoverPortal     = null;
    };
  };
}
