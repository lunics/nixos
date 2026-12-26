{
  flake.aspects.scripts.homeManager = { pkgs, ... }:{
    home.packages = [
      (pkgs.writeShellApplication {
        name = "toggle-video-wallpaper";

        runtimeInputs = with pkgs; [
          mpvpaper
          wl-clipboard   # read the stream url from the clipboard
          yt-dlp         # youtube, twitch and the other sites mpv resolves
          libnotify
        ];

        text = ''
          if pkill -x mpvpaper; then
            exit 0
          fi

          stream="''${1:-$(wl-paste --no-newline)}"

          case "$stream" in
            http*|/*) ;;
            *) notify-send "video wallpaper" "no stream url to play"; exit 1 ;;
          esac

          mpvpaper --fork -o "no-audio loop-file=inf loop-playlist=inf ytdl-format=best[height<=?1080]" ALL "$stream"
        '';
      })
    ];
  };
}
