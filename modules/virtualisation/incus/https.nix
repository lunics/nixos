{
  flake.aspects = {
    options.vars = { lib, ... }: with lib; {
      # exposes the whole incus api over https, the web ui included
      options._.incus-https = {
        enable  = mkEnableOption "";
        address = mkOption {
          type    = types.str;
          default = "";           # "" = all interfaces, "127.0.0.1" = local only, "[::1]" for ipv6
        };
        port = mkOption {
          type    = types.port;
          default = 8443;
        };
        open-firewall = mkOption {
          type    = types.bool;
          default = false;
        };
      };
    };

    incus.nixos = { config, lib, pkgs, ... }:
    let
      https      = config._.incus-https;
      incus-pkg  = config.virtualisation.incus.package;
      # a public var throws on .path until generated, exists is the only safe check
      client-crt = config.clan.core.vars.generators.incus-client.files."client.crt" or null;
      client     = if client-crt != null && client-crt.exists then client-crt.path else null;
      # retried every 10s for 10min, the address or the resolver may not be up yet at boot
      retry = {
        after                 = ["network-online.target" "nss-lookup.target"];
        wants                 = ["network-online.target" "nss-lookup.target"];
        startLimitBurst       = 60;
        startLimitIntervalSec = 600;
        serviceConfig = {
          Restart    = "on-failure";
          RestartSec = "10s";
        };
      };
    in lib.mkIf https.enable {
      # disabling it later does not unset core.https_address, the preseed never removes anything
      virtualisation.incus.preseed.config."core.https_address" = "${https.address}:${toString https.port}";

      # at boot it fails when started before the dns resolver is up, hence the ordering and the retries
      systemd.services.incus-preseed = retry;

      networking.firewall.allowedTCPPorts = lib.mkIf https.open-firewall [ https.port ];

      # trusts the client certificate of the incus-client generator, replaces the trust token
      systemd.services.incus-trust-client = lib.mkIf (client != null) (lib.mkMerge [ retry {
        wantedBy = [ "multi-user.target" ];
        after    = [ "incus-preseed.service" ];
        requires = [ "incus.service" ];
        path     = [pkgs.openssl pkgs.gnused pkgs.coreutils];
        serviceConfig = {
          Type            = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          fingerprint=$(openssl x509 -in ${client} -noout -fingerprint -sha256 | sed 's/.*=//; s/://g' | tr A-F a-f)
          ${incus-pkg}/bin/incus config trust show "$fingerprint" >/dev/null 2>&1 \
            || ${incus-pkg}/bin/incus config trust add-certificate ${client} --name incus-client
        '';
      } ]);

      # incusd does not retry a failed bind, unset then set reopens the listener without a daemon restart
      systemd.services.incus-https-listen = lib.mkMerge [ retry {
        wantedBy = [ "multi-user.target" ];
        after    = [ "incus-preseed.service" ];
        requires = [ "incus.service" ];
        path     = [pkgs.iproute2 pkgs.gnugrep];
        serviceConfig = {
          Type            = "oneshot";
          RemainAfterExit = true;                       # rerun by an incus restart through requires
        };
        # a failing set exits through set -e, the retry unsets again
        script = ''
          listening() { ss -Htln "sport = :${toString https.port}" | grep -q .; }
          listening && exit 0
          ${incus-pkg}/bin/incus config unset core.https_address || true
          ${incus-pkg}/bin/incus config set core.https_address ${lib.escapeShellArg "${https.address}:${toString https.port}"}
          listening
        '';
      } ];
    };
  };
}
