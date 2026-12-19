{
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

    nfs-server.nixos = { config, lib, ... }: with lib;
    let
      nfs     = config._.nfs-server;
      clients = concatStringsSep " " (mapAttrsToList (client: c: "${client}(${c.export-options})") nfs.clients);

      fw       = nfs.firewall;
      v6       = filter (hasInfix ":") fw.sources;
      v4       = filter (s: !hasInfix ":" s) fw.sources;
      iif-nft  = optionalString (fw.net-iface != null) ''iifname "${fw.net-iface}" '';
      iif-ipt  = optionalString (fw.net-iface != null) "-i ${fw.net-iface} ";

      # an empty sources list allows the whole family, otherwise only its listed sources
      nft-rule = family: match: sources:
        if fw.sources == [] then [ "${iif-nft}meta nfproto ${family} tcp dport 2049 accept" ]
        else optional (sources != []) "${iif-nft}${match} saddr { ${concatStringsSep ", " sources} } tcp dport 2049 accept";
      ipt-rule = cmd: sources:
        map (src: "${cmd} -A nixos-fw ${iif-ipt}-p tcp --dport 2049 ${optionalString (src != null) "-s ${src} "}-j nixos-fw-accept")
          (if fw.sources == [] then [ null ] else sources);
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

      warnings =
           optional (!fw.ipv4 && !fw.ipv6) "nfs-server: firewall.ipv4 and firewall.ipv6 are off, 2049/tcp stays closed"
        ++ optional (!fw.ipv4 && v4 != []) "nfs-server: firewall.ipv4 is off, the ipv4 sources are ignored"
        ++ optional (!fw.ipv6 && v6 != []) "nfs-server: firewall.ipv6 is off, the ipv6 sources are ignored";

      # nfsv4, the only port left once v3 is off, opened per family since allowedTCPPorts covers both
      networking.firewall = if config.networking.nftables.enable then {
        extraInputRules = concatLines (
             optionals fw.ipv4 (nft-rule "ipv4" "ip"  v4)
          ++ optionals fw.ipv6 (nft-rule "ipv6" "ip6" v6)
        );
      } else {
        extraCommands = concatLines (
             optionals fw.ipv4 (ipt-rule "iptables"  v4)
          ++ optionals fw.ipv6 (ipt-rule "ip6tables" v6)
        );
      };

      _.persistent-system.dirs = [ "/var/lib/nfs" ];   # v4 client state, lets clients reclaim their locks after a reboot
    };
  };
}
