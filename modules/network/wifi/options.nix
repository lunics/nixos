{
  flake.aspects.options.vars = { config, lib, ... }: with lib; {
    options._.wifi = mkOption {
      type    = types.attrsOf types.str;
      default = {};
    };

    options._.hostapd = {
      interface = mkOption {
        type    = types.str;
        default = "wlan0";
      };
      ssid = mkOption {
        type    = types.str;
        default = "${config._.hostname}-ap";
      };
      country-code = mkOption {
        type    = types.str;
        default = "FR";
      };
      band = mkOption {
        type    = types.enum ["2g" "5g" "6g" "60g"];
        default = "2g";
      };
      channel = mkOption {          # must exist in the band, 0 = ACS, not supported by every driver
        type    = types.ints.unsigned;
        default = 6;
      };
      wifi = mkOption {             # wifi generation, check `iw list` for AP support before raising it
        type    = types.enum [4 5 6 7];
        default = 4;
      };
      address = mkOption {          # host address and subnet served by the DHCP server
        type    = types.str;
        default = "192.168.12.1/24";
      };
    };
  };
}
