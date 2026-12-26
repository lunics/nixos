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
          main.capslock = "overload(control, esc)";    # held = ctrl, tapped alone = escape
          control.h = "left";
          control.l = "right";
          control.j = "down";
          control.k = "up";
          "control+shift" = {
            l = "C-S-l";                # kept whole for zsh clear, control.l alone would turn it into shift right
            j = "macro(scrolldown)";    # mouse wheel, the macro repeats it while held
            k = "macro(scrollup)";
          };
          "control+alt" = {             # kept whole for tmux and zellij, control alone would turn them into alt arrows
            h = "C-A-h";
            j = "C-A-j";
            k = "C-A-k";
            l = "C-A-l";
          };
        };
      };
    };
  };

  flake.aspects.keyd.homeManager = { pkgs, ... }:{
    # per-window bindings layered over /etc/keyd/*.conf, applied when the window gets the focus
    xdg.configFile."keyd/app.conf".text = ''
      [firefox]
      control.k = C-k
      control.l = C-l
    '';

    systemd.user.services.keyd-application-mapper = {
      Unit = {
        Description = "keyd per-application bindings, follows the focused window";
        PartOf      = [ "hyprland-session.target" ];
        After       = [ "hyprland-session.target" ];
      };
      Service = {
        Type        = "simple";
        ExecStart   = "${pkgs.keyd}/bin/keyd-application-mapper";
        Environment = [ "KEYD_BIN=${pkgs.keyd}/bin/keyd" ];    # the mapper's wrapper leaves keyd out of its PATH
        Restart     = "on-failure";
        RestartSec  = 5;
      };
      Install.WantedBy = [ "hyprland-session.target" ];
    };
  };
}
