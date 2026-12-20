{
  flake.aspects.options.vars = { config, options, lib, ... }: with lib; {
    options._ = {
      hostname = mkOption {
        type    = types.str;
        default = "nixos";
      };

      bluetooth-devices = mkOption {
        type = types.listOf (types.submodule {
          options = {
            name = mkOption {
              type    = types.str;
              default = "";
            };
            mac = mkOption {
              type    = types.str;
              default = "";
            };
          };
        });
        default = [];
      };

      net = {
        ipv6 = mkEnableOption "";   # toggle globally ipv6

        ext-interface = mkOption {
          type    = types.str;
          default = "";
        };

        gateway = mkOption {
          type    = types.str;
          default = "";
        };

        nameservers = mkOption {
          type    = types.listOf types.str;
          default = [];
        };

        addr = {                    # used in static allocation
          ipv4 = mkOption {
            type    = types.str;
            default = "";
          };
          ipv6 = mkOption {
            type    = types.str;
            default = "";
          };
        };
      };

      ifaces = mkOption {           # keyed by role, e.g. eth, wifi, br0
        type = types.attrsOf (types.submodule ({ name, ... }: {
          options = {
            name = mkOption {       # kernel name, defaults to the key
              type    = types.str;
              default = name;
            };

            ipv4 = {
              addr = mkOption {     # bare address, static allocation only
                type    = types.str;
                default = "";
              };
              prefix = mkOption {
                type    = types.ints.between 0 32;
                default = 24;
              };
              gateway = mkOption {
                type    = types.str;
                default = "";
              };
            };

            ipv6 = {
              enable = mkEnableOption "";
              addr = mkOption {     # bare address, empty keeps SLAAC/DHCPv6
                type    = types.str;
                default = "";
              };
              prefix = mkOption {
                type    = types.ints.between 0 128;
                default = 64;
              };
              gateway = mkOption {
                type    = types.str;
                default = "";
              };
            };
          };
        }));
        default = {};
      };

      uplink = mkOption {           # key of ifaces facing the upstream network
        type    = types.enum (attrNames config._.ifaces);
        default = "eth";
      };

      nameservers = mkOption {
        type    = types.listOf types.str;
        default = [];
      };

      dns = {
        bind9 = mkEnableOption "";
        nsd   = mkEnableOption "";
        etc_hosts = mkOption {
          type    = types.str;
          default = "";
        };
      };
    };

    # the default eth uplink always exists, an undeclared one keeps an empty name so modules fall back
    # raw definition: the enum check of uplink reads the ifaces names, which would recurse
    config._.ifaces = mkIf (last options._.uplink.definitions == "eth") {
      eth.name = mkDefault "";
    };
  };
}
