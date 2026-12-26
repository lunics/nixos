{
  flake.aspects.scripts.homeManager = { pkgs, ... }:{
    home.packages = [
      (pkgs.writeShellApplication {
        name = "live-wallpaper";

        runtimeInputs = with pkgs; [
          mpvpaper
          wl-clipboard   # save, read and restore the clipboard around the copy
          wtype          # type ctrl+l ctrl+c into the browser, keyd never sees it
          hyprland       # hyprctl, to check the active window is a browser
          jq
          yt-dlp         # youtube, twitch and the other sites mpv resolves
          libnotify
        ];

        text = ''
          notify() {
            notify-send "live wallpaper" "$1"
          }

          # nixpkgs wraps mpvpaper: the process name is .mpvpaper-wrap, so
          # -x mpvpaper never matched; match the argv[0] the wrapper keeps
          if pkill -f '(^|/)mpvpaper( |$)'; then
            exit 0
          fi

          if [ $# -gt 0 ]; then
            # an argument skips the copy, a local file stays allowed
            stream="$1"

            case "$stream" in
              http*|/*) ;;
              *) notify "no stream url to play"; exit 1 ;;
            esac
          else
            # ctrl+c in a terminal would interrupt the running command
            class=$(hyprctl activewindow -j | jq -r '.class // empty')

            if [[ ! "$class" =~ ^(firefox|librewolf|zen-twilight|zen-beta)$ ]]; then
              notify "the active window is not a browser"
              exit 1
            fi

            saved=$(mktemp)
            saved_type=$(wl-paste --list-types 2>/dev/null | head -n 1) || true

            if [ -n "$saved_type" ]; then
              wl-paste --type "$saved_type" > "$saved" 2>/dev/null || true
            fi

            restore() {
              if [ -n "$saved_type" ]; then
                wl-copy --type "$saved_type" < "$saved"
              else
                wl-copy --clear
              fi
              rm -f "$saved"
            }
            trap restore EXIT

            # an empty clipboard afterwards means the copy failed
            wl-copy --clear

            # let super shift w go up, or wtype's ctrl would add to them
            sleep 0.4
            wtype -M ctrl -k l -s 100 -k c -m ctrl -s 100 -k Escape

            stream=""
            for _ in 1 2 3 4 5 6 7 8 9 10; do
              stream=$(wl-paste --no-newline 2>/dev/null) || true
              if [ -n "$stream" ]; then
                break
              fi
              sleep 0.1
            done

            if [ -z "$stream" ]; then
              notify "the url could not be copied"
              exit 1
            fi

            # the host only, a youtube.com in the path or after an @ is refused
            if [[ ! "$stream" =~ ^https?://([a-z0-9-]+\.)*(youtube\.com|youtu\.be|twitch\.tv)(/|\?|$) ]]; then
              notify "url not supported: $stream"
              exit 1
            fi
          fi

          mpvpaper --fork -o "panscan=1.0 loop-file=inf loop-playlist=inf ytdl-format=best[height<=?1080]" ALL "$stream"
        '';
      })
    ];
  };
}
