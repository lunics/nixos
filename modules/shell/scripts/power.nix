{
  flake.aspects.scripts.homeManager = { config, pkgs, ... }:{
    home.packages = [
      (pkgs.writers.writeNuBin "power" ''
        def main [action: string] {
          # checked first so a typo cannot reach save_env nor the systemctl call
          if $action not-in ["reboot", "poweroff", "suspend"] {
            error make --unspanned { msg: $"unknown action '($action)': expected 'reboot', 'poweroff' or 'suspend'" }
          }

          # a failing external command aborts the script, which keeps the && semantics
          ${config._.profile}/bin/save_env

          # only the shutdowns skip the inhibitor checks, sleeping still respects them
          let opts = if $action == "suspend" { [] } else { ["--check-inhibitors=no"] }

          # systemctl refuses with one "User <name> is logged in" line per session owned
          # by somebody else, so name them: the shutdowns below override that refusal
          let blocking = (
            loginctl list-sessions --json=short
            | from json
            | where class == "user" and user != $env.USER
          )

          if ($blocking | is-not-empty) {
            print $"sessions of another user blocking ($action):"
            print ($blocking | select session user tty)
            sleep 2sec
          }

          systemctl ...$opts $action
        }
      '')
    ];
  };
}
