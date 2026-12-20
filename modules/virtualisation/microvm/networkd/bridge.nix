# simple network setup: bridge on real eth0 + TAP interfaces
# https://microvm-nix.github.io/microvm.nix/simple-network.html
{
  flake.aspects.networkd-bridge.nixos = { config, lib, ... }:
  let
    uplink = config._.ifaces.${config._.uplink};
  in {
    # bridge-nat builds its own host-only bridge, bridging the uplink here would steal it
    assertions = [{
      assertion = !(config.systemd.network.netdevs ? "10-microvm");
      message   = "networkd-bridge and networkd-bridge-nat are mutually exclusive, keep only one.";
    }{
      # a nameless uplink leaves br0 without carrier, and wifi cannot be bridged
      assertion = uplink.name != "";
      message   = "networkd-bridge needs a name on the _.ifaces entry of _.uplink, an ethernet one, br0 bridges it.";
    }{
      # br0 takes the uplink address over, an empty value would hand networkd a bare prefix
      assertion = uplink.ipv4.addr != "";
      message   = "networkd-bridge needs a static ipv4.addr on the uplink, br0 carries the host address.";
    }];

    # networkd owns br0 and its uplink here, keep NetworkManager away from both
    networking.networkmanager.unmanaged = [
      "interface-name:br0"
      "interface-name:${uplink.name}"
    ];

    systemd.network = {
      # br0 carries the host address here, so waiting for it is meaningful
      wait-online = {
        enable       = true;
        anyInterface = false;
      };

      networks."10-lan" = {
        matchConfig.Name = [uplink.name "mvm-*"];
        networkConfig = {
          Bridge = "br0";
        };
      };
      
      netdevs."br0" = {
        netdevConfig = {
          Name = "br0";
          Kind = "bridge";
        };
      };
      
      networks."10-lan-bridge" = {
        matchConfig.Name = "br0";
        # gateway/DNS stay optional so a DHCP or RA-configured LAN needs no value
        networkConfig = {
          Address               = [ "${uplink.ipv4.addr}/${toString uplink.ipv4.prefix}" ]
                                  ++ lib.optional (uplink.ipv6.enable && uplink.ipv6.addr != "")
                                       "${uplink.ipv6.addr}/${toString uplink.ipv6.prefix}";
          IPv6AcceptRA          = uplink.ipv6.enable;
          IPv6PrivacyExtensions = uplink.ipv6.enable && uplink.ipv6.privacy;
          Gateway               = lib.filter (g: g != "") ([ uplink.ipv4.gateway ]
                                  ++ lib.optional uplink.ipv6.enable uplink.ipv6.gateway);
        } // lib.optionalAttrs (config._.nameservers != []) {
          DNS                   = config._.nameservers;
        };
        linkConfig.RequiredForOnline = "routable";
      };
    };
  };
}
