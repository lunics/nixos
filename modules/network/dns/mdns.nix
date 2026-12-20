{
  flake.aspects = { aspects, ... }:{
    # kept out of the dns aspect, <hostname>.local answered only where wanted
    mdns = {
      includes = with aspects; [ firewall ];

      nixos = { config, lib, ... }: with lib;
      let
        backend = config._.mdns.backend;
        uplink  = config._.ifaces.${config._.uplink}.name;
      in {
        services.avahi = mkIf (backend == "avahi") {
          enable       = true;
          nssmdns4     = true;
          openFirewall = false;   # udp 5353 opened by _.firewall.rules.mdns, lan side only
          settings.publish = {
            disable-publishing = false;
            publish-addresses  = true;
          };
        };

        # only one of them may own udp 5353
        services.resolved.settings.Resolve.MulticastDNS = if backend == "systemd-resolved" then "yes" else "no";

        _.firewall.rules.mdns = {
          udp-ports = [ 5353 ];
          ifaces    = mkDefault (optional (uplink != "") uplink);  # a nameless uplink opens every interface
          ipv6      = mkDefault true;                              # mdns answers on ff02::fb too
          ipv4      = mkDefault true;
        };

        # mdns support *.local by default so we shorten ssh <machine>.local to ssh <machine> when using ssh + certificate
        programs.ssh.extraConfig = ''
          CanonicalizeHostname yes
          CanonicalDomains     local
        '';
      };
    };
  };
}
