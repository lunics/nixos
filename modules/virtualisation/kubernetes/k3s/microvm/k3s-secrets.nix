{
  # /run/secrets is relinked on every activation, virtiofsd needs a folder that stays put
  flake.aspects.microvm.nixos = { config, lib, ... }:
  let
    ## argo-cd-tls left out until cert-manager, add it back after argo-cd-admin-password to share it again
    server-generators = ["kubernetes-pki" "argo-cd-admin-password" "argo-cd-ssh-kube-repo" "k3s-token"];
    agent-generators  = ["k3s-token"];

    # deployed secrets already generated, the path of a public file throws while ungenerated
    generator-files = gen: lib.filterAttrs (_: file: file.secret && file.deploy && file.path != "/no-such-path")
      (config.clan.core.vars.generators.${gen}.files or {});

    copy-service = name:
    let
      guest = config.microvm.vms.${name}.config.config;
      dir   = "${config._.k3s.secrets-dir}/${guest.networking.hostName}";
      gens  = if guest.services.k3s.role == "server" then server-generators else agent-generators;
      units = ["microvm-virtiofsd@${name}.service" "microvm@${name}.service"];
    in lib.nameValuePair "k3s-secrets-${name}" {
      description = "Copy the k3s secrets shared with the microvm ${name}";
      wantedBy    = units;
      before      = units;
      serviceConfig = {
        Type            = "oneshot";
        RemainAfterExit = true;
        UMask           = "0077";
      };
      # overwritten in place, a recreated folder would leave virtiofsd on the old one
      script = "install -d -m 0700 ${dir}\n" + lib.concatStrings (lib.concatMap (gen: lib.mapAttrsToList (file: f: ''
        install -D -m 0400 ${f.path} ${dir}/${gen}/${file}
      '') (generator-files gen)) gens);
    };
  in {
    systemd.services = lib.listToAttrs (map copy-service config._.k3s.microvms);
  };
}
