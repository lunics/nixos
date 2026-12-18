{
  flake.aspects.ssh-agent.homeManager = { pkgs, ... }:{
    services.ssh-agent = {
      enable                         = true;
      package                        = pkgs.openssh;
      socket                         = "ssh-agent";   # suffix of $XDG_RUNTIME_DIR
      defaultMaximumIdentityLifetime = null;          # seconds before an added key is dropped, null keeps it forever
      pkcs11Whitelist                = [];            # library patterns accepted by ssh-add -s/-S
    };
  };
}
