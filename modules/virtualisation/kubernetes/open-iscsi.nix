{
  flake.aspects.open-iscsi.nixos = { pkgs, ... }:{
    services.openiscsi = {
      enable             = true;
      package            = pkgs.openiscsi;
      name               = "iqn.2020-08.org.linux-iscsi.initiatorhost:example";
      extraConfigFile    = null;
      extraConfig        = "";
      enableAutoLoginOut = false;
      discoverPortal     = null;
    };
  };
}
