{
  # included by the client machines, which do not include the incus aspect
  flake.aspects.incus-client.nixos = { config, lib, pkgs, ... }:
  let
    generator = config.clan.core.vars.generators.incus-client or null;     # null on non-clan machines
    generated = generator != null && generator.files."client.crt".exists;  # a public var throws on .path until generated
    user      = config.users.users.${config._.user};
    dir       = "${user.home}/.config/incus";                              # default config dir of the incus cli and of the opentofu incus provider
  in {
    _.incus-client.enable = true;                      # lets the generator in nixos-hosts deploy client.key here

    # cli only, lts like the daemon in main.nix
    environment.systemPackages = [ pkgs.incus-lts.client ];

    # optionalAttrs, not mkIf: mkIf still forces the path names, so the user, even on non-clan machines
    systemd.tmpfiles.settings = lib.optionalAttrs (generator != null) {
      incus-client = {
        "${user.home}/.config".d = { user = user.name; inherit (user) group; mode = "0755"; };
        ${dir}.d                 = { user = user.name; inherit (user) group; mode = "0700"; };
      } // lib.optionalAttrs generated {
        "${dir}/client.crt"."L+".argument = generator.files."client.crt".path;
        "${dir}/client.key"."L+".argument = generator.files."client.key".path;
      };
    };
  };
}
