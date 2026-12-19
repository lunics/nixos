{ config, ... }:
let
  aspects = config.flake.aspects;   # the aspects argument would turn options.vars into module options
in {
  flake.aspects = {
    options.vars = { config, lib, ... }: with lib; {
      options._.nfs-server = {
        exports = mkOption {
          type    = types.listOf types.str;
          default = [];           # absolute paths, e.g. "/srv/media"
        };
        clients = mkOption {      # ips, cidrs or domains, e.g. "192.168.1.0/24", "laptop.lan", "*.lan"
          type    = types.attrsOf (types.submodule {
            options.export-options = mkOption {
              type    = types.str;
              default = config._.nfs-server.export-options;
            };
          });
          default = {};
        };
        export-options = mkOption {
          type    = types.str;
          default = "rw,sync,no_subtree_check,root_squash";
        };
        firewall = {
          sources = mkOption {
            type    = types.listOf types.str;
            default = [];         # ips or cidrs allowed on 2049/tcp, empty allows every source
          };
          ipv4 = mkOption {
            type    = types.bool;
            default = true;
          };
          ipv6 = mkOption {
            type    = types.bool;
            default = false;
          };
          net-iface = mkOption {
            type    = types.nullOr types.str;
            default = null;       # opens 2049/tcp on this interface only, null opens it on every interface
          };
        };
      };
    };

    nfs-server.includes = with aspects; [ firewall ];

    nfs-server.nixos = { config, lib, ... }: with lib;
    let
      nfs     = config._.nfs-server;
      clients = concatStringsSep " " (mapAttrsToList (client: c: "${client}(${c.export-options})") nfs.clients);
    in {
      assertions = [
        {
          assertion = nfs.exports != [];
          message   = "nfs-server: _.nfs-server.exports is empty";
        }
        {
          assertion = nfs.clients != {};
          message   = "nfs-server: _.nfs-server.clients is empty";
        }
      ];

      services.nfs = {
        server = {
          enable  = true;
          exports = concatMapStrings (path: "${path} ${clients}\n") nfs.exports;
        };
        settings.nfsd = {
          vers3     = false;          # nfsv4 only, a single tcp port and no mountd/statd to expose
          "vers4.0" = false;
        };
      };

      # nfsv4, the only port left once v3 is off, sources and interfaces set in _.nfs-server.firewall
      _.firewall.rules.nfs-server = {
        tcp-ports = [ 2049 ];
        inherit (nfs.firewall) sources ipv4 ipv6;
        ifaces    = optional (nfs.firewall.net-iface != null) nfs.firewall.net-iface;
      };

      _.persistent-system.dirs = [ "/var/lib/nfs" ];   # v4 client state, lets clients reclaim their locks after a reboot
    };
  };
}
