{ inputs, ... }:{
  flake-file.inputs.terranix = {
    url = "github:terranix/terranix";
    inputs = {
      nixpkgs.follows     = "nixpkgs";
      flake-parts.follows = "flake-parts";
      systems.follows     = "systems";
      import-tree.follows = "import-tree";
    };
  };

  imports = [ inputs.terranix.flakeModule ];

  # on the options aspect: every host gets a unit per _.terranix entry that declares modules, none otherwise
  flake.aspects.options.nixos = { config, lib, pkgs, ... }:
  let
    configs = lib.filterAttrs (_: cfg: cfg.modules != []) config._.terranix;

    mk-service = name: cfg:
    let
      tf-config = inputs.terranix.lib.terranixConfiguration {
        inherit pkgs;
        inherit (cfg) modules;
      };
      tofu = pkgs.opentofu.withPlugins cfg.plugins;
    in {
      description     = "tofu apply of the ${name} terranix config";
      after           = cfg.after ++ cfg.requires ++ ["network-online.target"];
      wants           = ["network-online.target"];
      requires        = cfg.requires;
      wantedBy        = ["multi-user.target"];
      restartTriggers = [ tf-config ];          # rerun by a switch only when the generated config.tf.json changes

      serviceConfig = {
        Type               = "oneshot";
        RemainAfterExit    = true;
        StateDirectory     = "terranix/${name}";
        StateDirectoryMode = "0700";
        WorkingDirectory   = "/var/lib/terranix/${name}";
        LoadCredential     =lib.mapAttrsToList (var: path: "${var}:${path}") cfg.secrets;
      };

      # -auto-approve: no plan is reviewed, a change forcing a replacement destroys and recreates the resource
      script = ''
        ${lib.concatMapStrings (var: ''
          export ${var}="$(< "$CREDENTIALS_DIRECTORY/${var}")"
        '') (lib.attrNames cfg.secrets)}
        cp -f ${tf-config} config.tf.json
        ${tofu}/bin/tofu init -input=false -upgrade    # -upgrade: the lock file follows the providers of nixpkgs
        ${tofu}/bin/tofu apply -input=false -auto-approve
      '';
    };
  in {
    systemd.services = lib.mapAttrs' (name: cfg: lib.nameValuePair "terranix-${name}" (mk-service name cfg)) configs;

    # the tofu state, lost with an ephemeral root, tofu would then recreate the existing resources
    _.persistent-system.dirs = lib.mapAttrsToList (name: _: {
      directory = "/var/lib/terranix/${name}";
      mode      = "0700";
    }) configs;
  };
}
