{
  flake.aspects.scripts.homeManager = { pkgs, ... }:{
    home.packages = [
      (pkgs.writeShellApplication {
        name = "live-wallpaper";

        runtimeInputs = with pkgs; [
          mpvpaper
          wl-clipboard   # read the stream url from the clipboard
          yt-dlp         # youtube, twitch and the other sites mpv resolves
          libnotify
        ];

        text = ''
          # nixpkgs wraps mpvpaper: the process name is .mpvpaper-wrap, so
          # -x mpvpaper never matched; match the argv[0] the wrapper keeps
          if pkill -f '(^|/)mpvpaper( |$)'; then
            exit 0
          fi

          stream="''${1:-$(wl-paste --no-newline)}"

          case "$stream" in
            http*|/*) ;;
            *) notify-send "live wallpaper" "no stream url to play"; exit 1 ;;
          esac

          mpvpaper --fork -o "panscan=1.0 loop-file=inf loop-playlist=inf ytdl-format=best[height<=?1080]" ALL "$stream"
        '';
      })
    ];
  };
}
