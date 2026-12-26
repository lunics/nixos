{
  flake.aspects.options.vars = { lib, ... }: with lib; {
    options._.keyd-ids = mkOption {
      type    = types.listOf types.str;
      default = ["0001:0001"];     # get ids with: sudo keyd monitor, "*" = all keyboards, even zmk ones
    };
  };

  flake.aspects.keyd.nixos = { config, pkgs, ... }:{
    environment.systemPackages = [ pkgs.keyd ];    # the module only runs the daemon, keyd monitor needs the cli

    # keyd-application-mapper talks to the daemon through its socket, owned by the keyd group
    # the group is as powerful as wheel: any member can inject keys through the daemon
    users.groups.keyd = {};
    users.users.${config._.user}.extraGroups = ["keyd"];
    systemd.services.keyd.serviceConfig.CapabilityBoundingSet = ["CAP_SETGID"];    # keyd setgid to keyd before creating the socket, exits if it cannot

    services.keyd = {
      enable = true;
      keyboards.internal = {
        ids = config._.keyd-ids;
        settings = {
          global.chord_timeout = 40;    # in ms
          main."j+k" = "esc";
          main."h+k" = "enter";
          main."h+l" = "backspace";
          main."h+j" = "backspace";
          control.h = "left";
          control.l = "right";
          control.j = "down";
          control.k = "up";
          "control+shift".l = "C-S-l";  # kept whole for zsh clear, control.l alone would turn it into shift right
        };
      };
    };
  };

}
