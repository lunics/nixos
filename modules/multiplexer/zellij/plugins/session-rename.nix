{
  flake.aspects.zellij.homeManager = { pkgs, ... }:
  let
    # visible prompt to rename the current session, the preset Ctrl o r mode is invisible without a status bar
    session-rename = pkgs.writeShellApplication {
      name = "zellij-session-rename";
      runtimeInputs = [pkgs.fzf];
      text = ''
        trap zellij-hide-floating EXIT    # hide again the floating panes this pane brought up (hide-floating.nix)
        current=''${ZELLIJ_SESSION_NAME:-}    # a new pane gets the current name, even after a rename
        # fzf as a boxed input line: the current name is the grey ghost text, typing replaces it
        status=0
        name=$(fzf --print-query --ghost "$current" --prompt "> " --border rounded --info hidden --no-separator \
          --pointer "" --no-scrollbar --color "border:#ffffff,prompt:#00ff41" < /dev/null | sed -n 1p) || status=$?
        [ "$status" -eq 130 ] && exit 0    # Esc, no match (1) still prints the typed line
        [ -n "$name" ] && [ "$name" != "$current" ] && zellij action rename-session "$name"
        exit 0
      '';
    };
  in {
    home.packages = [session-rename];    # run by the Alt Shift r bind of binds.nix
  };
}
