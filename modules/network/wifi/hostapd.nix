{
  flake.aspects = { aspects, ... }:{
    hostapd = {
      includes = with aspects; [
        networkd
      ];
      nixos = { config, lib, ... }:
      let
        cfg      = config._.hostapd;
        clan-psk = config.clan.core.vars.generators.hostapd-psk.files.psk.path or null;
        sops-psk = config.sops.secrets."hostapd-psk".path or null;
        psk      = if clan-psk != null && clan-psk != "/no-such-path" then clan-psk else sops-psk;
      in {
        assertions = [{
          assertion = psk != null;
          message   = "hostapd needs a passphrase: a clan vars generator hostapd-psk or a sops secret hostapd-psk.";
        }];

        services.hostapd = {
          enable = true;
          radios.${cfg.interface} = {
            band         = cfg.band;
            channel      = cfg.channel;
            countryCode  = cfg.country-code;
            wifi4.enable = true;
            wifi6.enable = cfg.wifi >= 6;
            wifi7.enable = cfg.wifi >= 7;
            networks.${cfg.interface} = {
              ssid = cfg.ssid;
              authentication = {
                mode            = "wpa3-sae-transition";   # WPA3 with a WPA2 fallback for older clients
                wpaPasswordFile = psk;
                saePasswords    = [{ passwordFile = psk; }];
              };
            };
          };
        };

        # the AP interface belongs to hostapd + networkd only
        networking.networkmanager.unmanaged = ["interface-name:${cfg.interface}"];
        systemd.services.iwd.serviceConfig.ExecStart = lib.mkIf config.networking.wireless.iwd.enable [
          ""
          "${config.networking.wireless.iwd.package}/libexec/iwd --nointerfaces=${cfg.interface}"
        ];

        # address + DHCP server, DNS handed out is the one of the uplink
        systemd.network.networks."30-hostapd" = {
          matchConfig.Name = cfg.interface;
          address          = [cfg.address];
          networkConfig = {
            DHCPServer              = true;
            ConfigureWithoutCarrier = true;   # keep the address while hostapd restarts
          };
          dhcpServerConfig = {
            PoolOffset = 100;
            PoolSize   = 100;
          };
          linkConfig.RequiredForOnline = "no";
        };

        networking.firewall.interfaces.${cfg.interface}.allowedUDPPorts = [67];

        networking.nat = {
          enable             = true;
          externalInterface  = null;          # masquerade on whichever uplink holds the default route
          internalInterfaces = [cfg.interface];
        };
      };
    };
  };
}
