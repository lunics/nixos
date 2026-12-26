{ inputs, ... }:{
  flake-file.inputs.dux = {
    url = "github:duxlabs-dev/dux-shell";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.aspects.dux.homeManager = { config, ... }:
  let
    dms-is-locker = config._.lock-screen == "dms";
  in {
    imports = [ inputs.dux.homeModules.dank-material-shell ];

    _.status_bar = "dux";

    _.persistent-home.dirs = [".local/state/dms"];    # session.json: weather location, night mode, runtime toggles

    # the shell rewrites session.json in place, and its legacy dir migration moves one in, both of
    # which replace the hm symlink with a real file and abort the next activation
    xdg.stateFile."dms/session.json".force = true;

    programs.dank-material-shell = {
      enable = true;

      settings = {
        theme = "dynamic";       # purple (default), dynamic (based on wallpaper), blue, green, orange, red, cyan, pink, coral, amber
        dynamicTheming = true;
        screenPreferences = {
          wallpaper = [];       # disable wallpaper manager
        };
        useAutoLocation = false; # use the manual weather location below (session.weatherCoordinates)
        showWorkspaceIndex = true;

        # 0 = none, 1 = short (200ms, default), 2 = medium (400ms), 3 = long (600ms), 4 = custom
        notificationAnimationSpeed = 3;   
        notificationCustomAnimationDuration = 500;   # in ms 100-800, only used when speed = 4

        # dms only acts as the locker when _.lock-screen says so, otherwise it
        # ignores the logind Lock signal and hands its lock actions to _.lock-cmd
        lockAtStartup           = false;
        lockBeforeSuspend       = dms-is-locker;
        loginctlLockIntegration = dms-is-locker;
        customPowerActionLock   = if dms-is-locker then "" else config._.lock-cmd;

        barConfigs = [{
          id = "default";
          name = "Main Bar";
          enabled = true;
          position = 0;
          screenPreferences = [ "all" ];
          showOnLastDisplay = true;
          leftWidgets = ["workspaceSwitcher"] ++ config._.dux-left-widgets;
          centerWidgets = [ "clock" ];
          rightWidgets = [ 
            "music" 
            "weather" 
            # settings v49 merged cpuUsage and memUsage into one sysmon widget
            {
              id = "sysmon";
              enabled = true;
              separator = "gap";  # one pill for both metrics, separate would draw one per entry
              metrics = [
                { device = "cpu";    vals = ["usage"]; }
                { device = "memory"; vals = ["used"];  }
              ];
            }
            "notificationButton" 
            "battery" 
            "controlCenterButton" 
            "systemTray" 
          ];
          spacing = 4;
          innerPadding = 4;
          bottomGap = 0;
          # without followInterfaceStyle the bar ignores transparency and follows
          # popupTransparency instead, which paints an opaque panel across the whole width
          followInterfaceStyle = false;
          transparency = 0.0;

          # an opacity, not a transparency: 0.7 leaves the section background 30% see-through
          widgetFollowInterfaceStyle = false;
          widgetTransparency = 0.7;
          squareCorners = false;
          noBackground = false;
          widgetStyle = "segments";  # one background per section instead of one per widget
          maximizeWidgetIcons = false;
          maximizeWidgetText = false;
          widgetPadding = 8;
          gothCornersEnabled = false;
          gothCornerRadiusOverride = false;
          gothCornerRadiusValue = 12;
          borderEnabled = false;
          borderColor = "surfaceText";
          borderOpacity = 1.0;
          borderThickness = 1;
          widgetOutlineEnabled = false;
          widgetOutlineColor = "primary";
          widgetOutlineOpacity = 1.0;
          widgetOutlineThickness = 1;
          fontScale = 1.0;
          iconScale = 1.0;
          # both are needed to hide the bar under overlapping windows, hover brings it back
          autoHide = true;
          autoHideStrict = false;
          autoHideDelay = 250;
          showOnWindowsOpen = true;    # misleading name: only show when no window covers the bar strip
          openOnOverview = false;
          visible = true;
          popupGapsAuto = true;
          popupGapsManual = 4;
          maximizeDetection = true;
          useOverlayLayer = false;
          scrollEnabled = true;
          scrollXBehavior = "focusWindow";
          scrollYBehavior = "workspace";
          shadowIntensity = 0;
          shadowOpacity = 60;
          shadowColorMode = "default";
          shadowCustomColor = "#000000";
          clickThrough = false;
          hoverPopouts = false;
          hoverPopoutDelay = 150;
        }];
      };

      session = {
        # boot value only: the dms daemon always starts dark, and a true here loses
        # the race against the theme schedule below and pins dark for the whole day
        isLightMode          = false;

        # gamma filter (colour temperature) 
        nightModeEnabled     = false;
        nightModeAutoEnabled = true;
        nightModeAutoMode    = "time";
        nightModeStartHour   = 21;
        nightModeEndHour     = 6;

        # light/dark theme, on its own schedule instead of reusing the gamma hours
        themeModeAutoEnabled        = true;
        themeModeAutoMode           = "time";
        themeModeShareGammaSettings = false;
        themeModeStartHour          = 21;
        themeModeEndHour            = 7;

        weatherLocation      = "Paris, France";
        weatherCoordinates   = config._.gps-coordinates;
      };

      clipboardSettings = {
        maxHistory     = 25;
        maxEntrySize   = 5242880;
        autoClearDays  = 1;
        clearAtStartup = true;
        disabled       = false;
        disableHistory = false;
        disablePersist = true;
      };

      systemd = {
        enable = true;                # Systemd service for auto-start
        restartIfChanged = true;      # Auto-restart dms.service when dms-shell changes
        target = config.wayland.systemd.target; # = "graphical-session.target" on hyprland
      };
      
      enableVPN              = true;  # VPN management widget
      enableSystemMonitoring = true;  # System monitoring widgets (dgop)
      enableDynamicTheming   = true;  # Wallpaper-based theming (matugen)
      enableAudioWavelength  = true;  # Audio visualizer (cava)
      ## re-enable once khal builds again, its man output fails with sphinx-hook and structuredAttrs
      enableCalendarEvents   = false; # Calendar integration (khal)
      enableClipboardPaste   = false;
    };
  };
}
