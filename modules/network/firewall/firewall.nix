{
  flake.aspects.firewall.nixos = {
    key = "aspects/firewall";   # make the key static so the module system dedups this aspect when included by several others

    networking.firewall = {
      enable = true;

      # allowedTCPPorts = [];

      allowedUDPPorts = [
        # 53317     # localsend
      ];
    };
  };
}
