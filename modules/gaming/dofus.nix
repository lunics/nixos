{
  flake.aspects = { aspects, ... }:{
    dofus = {
      includes = with aspects; [ lutris ];

      homeManager = { config, pkgs, ... }:
      let
        ankama-env = ''
          export WINEPREFIX="${config.home.homeDirectory}/Games/ankama-launcher"
          export PROTONPATH="${pkgs.proton-ge-bin.steamcompattool}"
          export GAMEID="umu-default"
        '';

        ankama-url = pkgs.writeShellScript "ankama-url" ''
          echo "$(date '+%F %T') $*" >> /tmp/ankama-url.log
          ${ankama-env}
          export UMU_CONTAINER_NSENTER=1   # re-enter the running launcher's container instead of starting a new one
          exec ${pkgs.umu-launcher}/bin/umu-run \
            "$WINEPREFIX/drive_c/Program Files/Ankama/Ankama Launcher/Ankama Launcher.exe" "$1" \
            >> /tmp/ankama-url.log 2>&1
        '';

        # the launcher reads free disk space through powershell Get-CimInstance, which needs both verbs
        ankama-setup = pkgs.writeShellScriptBin "ankama-setup" ''
          ${ankama-env}
          for verb in powershell dotnet48; do                    # skip verbs already in the prefix's winetricks.log
            grep -qx "$verb" "$WINEPREFIX/winetricks.log" 2>/dev/null \
              || ${pkgs.umu-launcher}/bin/umu-run winetricks -q "$verb"
          done
          ${pkgs.umu-launcher}/bin/umu-run powershell \
            'Get-CimInstance -ClassName Win32_LogicalDisk | Select-Object Caption, FreeSpace, Size'
        '';
      in {
        home.packages = [pkgs.umu-launcher ankama-setup];

        # zaap:// callback from the browser login back into the windows launcher
        xdg.desktopEntries.ankama-url = {
          name      = "Ankama Launcher (zaap)";
          exec      = "${ankama-url} %u";
          noDisplay = true;
          mimeType  = [ "x-scheme-handler/zaap" ];
        };

        xdg.mimeApps = {
          enable = true;
          defaultApplications."x-scheme-handler/zaap" = [ "ankama-url.desktop" ];
        };
      };
    };
  };
}
