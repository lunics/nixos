{
  flake.aspects.flatpak = {
    homeManager = {
      _.persistent-home.dirs = [
        ".local/share/flatpak"    # user remotes, runtimes and apps
        ".var/app"                # per app data and config
      ];
    };

    nixos = { config, pkgs, ... }:{
      services.flatpak = {
        enable  = true;            # needs xdg.portal.enable on the host
        package = pkgs.flatpak;
      };

      _.persistent-system.dirs = [ "/var/lib/flatpak" ];    # system remotes, runtimes and apps

      systemd.services.flatpak-flathub = {    # nixos adds no remote by default
        wantedBy = [ "multi-user.target" ];
        wants    = [ "network-online.target" ];
        after    = [ "network-online.target" ];
        path     = [ config.services.flatpak.package ];
        serviceConfig.Type = "oneshot";
        script = ''
          flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
        '';
      };
    };
  };
}
