{
  flake.aspects = {
    options.vars = { lib, ... }: with lib; {
      options._.nfs-client = {
        server = mkOption {
          type    = types.str;
          default = "";           # ip or hostname
        };
        shares = mkOption {
          type    = types.listOf types.str;
          default = [];           # exported paths, e.g. "/srv/media", relative to the pseudo-root with nfsv4
        };
        mount-root = mkOption {
          type    = types.str;
          default = "/mnt";
        };
        version = mkOption {
          type    = types.str;
          default = "4.2";
        };
      };
    };
  };
}
