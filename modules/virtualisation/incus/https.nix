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
      https     = config._.incus-https;
      incus-pkg = config.virtualisation.incus.package;
      # clan returns /no-such-path for a generator declared but not yet generated
      client    = config.clan.core.vars.generators.incus-client.files."client.crt".path or null;
    in lib.mkIf https.enable {
      # disabling it later does not unset core.https_address, the preseed never removes anything
      virtualisation.incus.preseed.config."core.https_address" = "${https.address}:${toString https.port}";

      networking.firewall.allowedTCPPorts = lib.mkIf https.open-firewall [ https.port ];

      # trusts the client certificate of the incus-client generator, replaces the trust token
      systemd.services.incus-trust-client = lib.mkIf (client != null && client != "/no-such-path") {
        wantedBy = [ "multi-user.target" ];
        after    = [ "incus-preseed.service" ];
        requires = [ "incus.service" ];
        path     = [pkgs.openssl pkgs.gnused];
        serviceConfig = {
          Type            = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          fingerprint=$(openssl x509 -in ${client} -noout -fingerprint -sha256 | sed 's/.*=//; s/://g' | tr A-F a-f)
          ${incus-pkg}/bin/incus config trust show "$fingerprint" >/dev/null 2>&1 \
            || ${incus-pkg}/bin/incus config trust add-certificate ${client} --name incus-client
        '';
      };
    };
  };
}
