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

    nfs-client.nixos = { config, lib, ... }: with lib;
    let
      nfs = config._.nfs-client;
    in {
      assertions = [
        {
          assertion = nfs.server != "";
          message   = "nfs-client: _.nfs-client.server is empty";
        }
        {
          assertion = nfs.shares != [];
          message   = "nfs-client: _.nfs-client.shares is empty";
        }
      ];

      boot.supportedFilesystems = ["nfs"];

      fileSystems = listToAttrs (map (share:
        nameValuePair "${nfs.mount-root}/${nfs.server}/${removePrefix "/" share}" {
          device  = "${nfs.server}:/${removePrefix "/" share}";
          fsType  = "nfs";
          options = [
            "nfsvers=${nfs.version}"
            "rsize=1048576"                   # 1MB, the max the linux server negotiates
            "wsize=1048576"
            "noatime"
            "nofail"                          # never block boot when the share is unreachable
            "_netdev"
            "noauto"                          # mounted on first access, by the automount unit
            "x-systemd.automount"
            "x-systemd.idle-timeout=600"
            "x-systemd.mount-timeout=10s"
          ] ++ optionals config.services.tailscale.enable [
            "x-systemd.after=tailscaled.service"        # mount nfs after tailscale is ready
          ];
        }) nfs.shares);
    };
  };
}
