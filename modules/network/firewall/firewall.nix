{
  flake.aspects.firewall.nixos = { config, lib, ... }: with lib;
  let
    rules = config._.firewall.rules;
    nft   = config.networking.nftables.enable;

    v4       = r: filter (s: !hasInfix ":" s) r.sources;
    v6       = r: filter (hasInfix ":") r.sources;
    families = r: optional r.ipv4 { nfproto = "ipv4"; match = "ip";  cmd = "iptables";  srcs = v4 r; }
               ++ optional r.ipv6 { nfproto = "ipv6"; match = "ip6"; cmd = "ip6tables"; srcs = v6 r; };
    protos   = r: filter (p: p.ports != []) [
      { proto = "tcp"; ports = r.tcp-ports; }
      { proto = "udp"; ports = r.udp-ports; }
    ];
    nft-set  = xs: "{ ${concatStringsSep ", " xs} }";
    or-any   = xs: if xs == [] then [ null ] else xs;

    # an empty sources list allows the whole family, otherwise only its listed sources
    nft-rules = r: concatMap (f: concatMap (p:
      let
        iif   = optionalString (r.ifaces != []) "iifname ${nft-set (map (i: ''"${i}"'') r.ifaces)} ";
        dport = "${p.proto} dport ${nft-set (map toString p.ports)} accept";
      in
        if r.sources == [] then [ "${iif}meta nfproto ${f.nfproto} ${dport}" ]
        else optional (f.srcs != []) "${iif}${f.match} saddr ${nft-set f.srcs} ${dport}"
    ) (protos r)) (families r);

    ipt-rules = r: concatMap (f: optionals (r.sources == [] || f.srcs != []) (concatMap (p:
      map (x: "${f.cmd} -A nixos-fw ${optionalString (x.iface != null) "-i ${x.iface} "}-p ${p.proto} --dport ${toString x.port} ${optionalString (x.src != null) "-s ${x.src} "}-j nixos-fw-accept")
        (cartesianProduct { iface = or-any r.ifaces; src = or-any f.srcs; port = p.ports; })
    ) (protos r))) (families r);
  in {
    key = "aspects/firewall";   # make the key static so the module system dedups this aspect when included by several others

    warnings = concatLists (mapAttrsToList (name: r:
         optional (!r.ipv4 && !r.ipv6) "firewall: rules.${name}.ipv4 and ipv6 are off, its ports stay closed"
      ++ optional (!r.ipv4 && v4 r != []) "firewall: rules.${name}.ipv4 is off, its ipv4 sources are ignored"
      ++ optional (!r.ipv6 && v6 r != []) "firewall: rules.${name}.ipv6 is off, its ipv6 sources are ignored"
    ) rules);

    networking.firewall = {
      enable = true;

      # allowedTCPPorts = [];

      allowedUDPPorts = [
        # 53317     # localsend
      ];

      # _.firewall.rules opened per family, since allowedTCPPorts always covers both
      extraInputRules = mkIf nft (concatLines (concatMap nft-rules (attrValues rules)));
      extraCommands   = mkIf (!nft) (concatLines (concatMap ipt-rules (attrValues rules)));
    };
  };
}
