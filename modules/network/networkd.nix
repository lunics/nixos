{
  flake.aspects.networkd.nixos = { config, lib, ... }:{
    networking.useNetworkd = true;   # alias of systemd.network.enable = true

    # files generated in /etc/systemd/network
    systemd.network = {
      enable = true;
      config = {
        addRouteTablesToIPRoute2 = true;
        networkConfig = {};   # ipv6 privacy is set per link from _.ifaces.<role>.ipv6.privacy
        routeTables  = {};
        dhcpV6Config = {};
        dhcpV4Config = {};
      };
      # off by default: a networkd link without carrier stalls the switch, aspects owning a real link re-enable it
      wait-online = {
        enable       = lib.mkDefault false;
        anyInterface = lib.mkDefault config.networking.useDHCP;
        timeout      = 30;
        extraArgs    = [];
      };
      links    = {};
      netdevs  = {};
      networks = {};
    };
  };
}
