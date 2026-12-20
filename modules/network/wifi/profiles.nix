{
  flake.aspects.wifi.nixos = { config, lib, ... }: with lib;
  let
    wifi = config._.ifaces.wifi or null;
  in {
    networking.networkmanager.ensureProfiles.profiles = mapAttrs (ssid: psk: {
      connection = {
        id   = ssid;
        type = "wifi";
      };

      wifi = {
        mode = "infrastructure";
        ssid = ssid;
      };

      wifi-security.psk = psk;

      ipv4.method = "auto";

      ipv6 = {
        addr-gen-mode = "default";
        method        = "auto";
      } // optionalAttrs (wifi != null) {
        ip6-privacy   = if wifi.ipv6.privacy then 2 else 0;   # 2 prefers the temporary address
      };
    }) config._.wifi;

    _.persistent-system.dirs = [
      "/etc/NetworkManager/system-connections"
    ];
  };
}
