{ inputs, lib, self, config, ... }:
let
  iso-installer = config.iso-installer;
in {
  config.flake-file.inputs.nixos-images = {
    url = "github:nix-community/nixos-images";
    inputs.nixos-unstable.follows = "nixpkgs";   # nixos-stable kept to match the official release
  };

  # Root keys of the iso, set by the consuming flake (e.g. nixos-hosts from its clan vars).
  # Named so a clan app (e.g. install-machine) reads lib.attrNames config.iso-installer.ssh-keys
  # at eval time to know which private keys to load.
  options.iso-installer.ssh-keys = lib.mkOption {
    type    = lib.types.attrsOf lib.types.str;
    default = {};
  };

  # iroh secret key of the iso (openssl rand -hex 32), "" builds the iso without iroh
  options.iso-installer.iroh-secret = lib.mkOption {
    type    = lib.types.str;
    default = "";
  };

  config.flake.aspects = {
    nixos-images.nixos = { pkgs, ... }:
    let
      iroh      = iso-installer.iroh-secret != "";
      # remote doors to sshd, each on its own loopback address so sshd tells them apart
      tor-addr  = "127.0.0.1";
      iroh-addr = "127.0.0.2";
      remote-addrs = [ tor-addr ] ++ lib.optional iroh iroh-addr;
      # same dumbpipe as the one generating the ticket, iroh breaks its protocol between 0.x versions
      dumbpipe = inputs.nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system}.dumbpipe;
    in {
      imports = [
        inputs.nixos-images.nixosModules.image-installer
        self.modules.nixos.location
      ];

      boot.zfs.forceImportRoot = false;

      users.users.root.openssh.authorizedKeys.keys =
        lib.filter (key: key != "") (lib.attrValues iso-installer.ssh-keys);

      services.openssh.settings = {
        PermitRootLogin        = "yes";
        PasswordAuthentication = true;
        PubkeyAuthentication   = true;
      };

      # keys only over tor and iroh, passwords kept for the lan and console
      services.openssh.extraConfig = lib.mkAfter ''
        Match LocalAddress ${lib.concatStringsSep "," remote-addrs}
          PasswordAuthentication no
          KbdInteractiveAuthentication no
      '';

      # tor hidden ssh service, already on in nixos-images, made explicit with its target
      tor-ssh.enable = true;
      services.tor.relay.onionServices.hidden-ssh.map = lib.mkForce [
        { port = 22; target = { addr = tor-addr; port = 22; }; }
      ];

      # sshd exposed over iroh, modelled on clan-core's p2p-ssh-iroh service
      systemd.services.iso-installer-iroh = lib.mkIf iroh {
        description = "Expose sshd via dumbpipe (iroh)";
        after       = ["network-online.target" "sshd.service"];
        wants       = [ "network-online.target" ];
        wantedBy    = [ "multi-user.target" ];

        serviceConfig = {
          # the secret ends up in the store, as the whole iso does
          LoadCredential  = "iroh-secret:${pkgs.writeText "iso-installer-iroh-secret" iso-installer.iroh-secret}";
          ExecStart       = "${pkgs.writeShellScript "iso-installer-iroh" ''
            export IROH_SECRET
            IROH_SECRET="$(cat "$CREDENTIALS_DIRECTORY/iroh-secret")"
            exec ${dumbpipe}/bin/dumbpipe listen-tcp --host ${iroh-addr}:22
          ''}";
          Restart         = "always";
          RestartSec      = 5;
          DynamicUser     = true;
          ProtectSystem   = "strict";
          ProtectHome     = true;
          PrivateTmp      = true;
          NoNewPrivileges = true;
        };
      };

      services.tlp = {
        enable   = true;
        settings = {
          START_CHARGE_THRESH_BAT0 = 41;
          STOP_CHARGE_THRESH_BAT0  = 61;
          START_CHARGE_THRESH_BAT1 = 41;
          STOP_CHARGE_THRESH_BAT1  = 61;
        };
      };
    };
  };

  # root ssh access to the iso
  #   from nixos-hosts: nix run .#build-iso-installer   iso-installer.ssh-keys + random password shown on the console
  #                                                     + iroh (dumbpipe ticket) when iso-installer.iroh-secret is set, keys only
  #   from nixos:       nix build .#iso-installer       random password shown on the console only
  #                     nix build .#iso-installer -o ~/.cache/iso-installer/result   out link in the user cache instead of ./result
  config.perSystem ={ system, ... }: lib.optionalAttrs (lib.hasSuffix "-linux" system) {
    # exposed as a package only, so nixos-hosts doesn't list the installer as a machine
    packages.iso-installer =(inputs.nixos-images.inputs.nixos-stable.lib.nixosSystem {
      modules = [
        (self.lib.vars "options")
        self.modules.nixos.nixos-images
        { nixpkgs.hostPlatform = system; }
      ];
    }).config.system.build.isoImage;
  };
}
