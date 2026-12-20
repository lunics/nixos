{
  flake.aspects = { aspects, ... }:{
    sshd = {
      includes = with aspects; [ firewall ];

      nixos = { config, lib, ... }:{
        services.openssh = {
          enable   = true;
          ports    = [ 22 ];
          openFirewall = false;   # opened by _.firewall.rules.sshd, the host narrows its sources
          startWhenNeeded = true;
          authorizedKeysFiles = [
            "/run/secrets/ssh-%u"
            "/run/credentials/@system/ssh-%u"   # when in microvm
            # "/run/secrets/user/%u/ssh/*"      ## retry in microvm, seems working in microvm only
          ];
          settings = {
            PermitRootLogin              = "no";
            PubkeyAuthentication         = true;
            AuthenticationMethods        = "publickey";
            PasswordAuthentication       = false;
            KbdInteractiveAuthentication = false;
            PermitEmptyPasswords         = false;
            MaxAuthTries                 = 3;
            LoginGraceTime               = 30;
            ClientAliveInterval          = 300;
            ClientAliveCountMax          = 2;
            AllowAgentForwarding         = false;
            X11Forwarding                = false;
            GatewayPorts                 = "no";
            StrictModes                  = true;
            UseDns                       = false;
            LogLevel                     = "VERBOSE";

            # nixos defaults, Mozilla modern recommendations
            KexAlgorithms                = [
              "mlkem768x25519-sha256"
              "sntrup761x25519-sha512"
              "sntrup761x25519-sha512@openssh.com"
              "curve25519-sha256"
              "curve25519-sha256@libssh.org"
              "diffie-hellman-group-exchange-sha256"
            ];
            Ciphers                      = [
              "chacha20-poly1305@openssh.com"
              "aes256-gcm@openssh.com"
              "aes128-gcm@openssh.com"
              "aes256-ctr"
              "aes192-ctr"
              "aes128-ctr"
            ];
            Macs                         = [
              "hmac-sha2-512-etm@openssh.com"
              "hmac-sha2-256-etm@openssh.com"
              "umac-128-etm@openssh.com"
            ];
          };
        };

        _.firewall.rules.sshd = {
          tcp-ports = config.services.openssh.ports;
          ipv4      = lib.mkDefault true;
          ipv6      = lib.mkDefault false;
        };

        # a new host identity on every boot breaks the known_hosts of the clients
        # symlink, not bindmount: sshd-keygen writes the missing key through the link, it cannot rm a busy mount
        # keys under /run live on a tmpfs: clan deploys its own one as a var, stable already and without a .pub
        _.persistent-system.files = map (file: { inherit file; how = "symlink"; configureParent = true; })
          (lib.concatMap (key: [ key.path "${key.path}.pub" ])
            (lib.filter (key: !(lib.hasPrefix "/run/" key.path)) config.services.openssh.hostKeys));
      };
    };
  };
}
