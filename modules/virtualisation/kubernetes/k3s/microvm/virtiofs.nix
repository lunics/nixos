{
  # inside a microvm the secrets come from the host, see k3s-secrets.nix
  flake.aspects.k3s.nixos = { config, lib, options, ... }:
  let
    dir = config._.k3s.secrets-dir;
  in {
    # microvm.shares only exists in a guest, the host module does not declare it
    config = lib.optionalAttrs (options ? microvm.shares) (lib.mkIf config.microvm.guest.enable {
      microvm.shares = [{
        proto      = "virtiofs";
        tag        = "k3s-secrets";
        source     = "${dir}/${config.networking.hostName}";
        mountPoint = dir;
        readOnly   = true;
      }];

      systemd.services.k3s.unitConfig.RequiresMountsFor = dir;
    });
  };
}
