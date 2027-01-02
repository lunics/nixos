{
  flake.aspects.task_manager.homeManager = { config, lib, pkgs, ... }:
  let
    # not an overlay: the script reads the home-manager config, unknown to the system pkgs
    reader = pkgs.writeScriptBin "dms-taskwarrior" ''
      #!${pkgs.nushell}/bin/nu

      # the dms service inherits neither the shell session variables nor the user profile
      $env.TASKRC   = "${config._.dot_config}/taskwarrior/taskw/taskrc"
      $env.TASKDATA = "${config._.local_share}/taskwarrior"

      def main [--check] {
        # rc.verbose=nothing keeps the override footnotes off stdout, rc.hooks=0 skips
        # the on-modify hooks a read has no use for
        let active = (
          ^${pkgs.taskwarrior3}/bin/task rc.verbose=nothing rc.hooks=0 +ACTIVE export
          | from json
          | sort-by start --reverse    # the task started last is the one shown
        )

        # a non-zero status hides the pill, so only report whether a task is active
        if $check { exit (if ($active | is-empty) { 1 } else { 0 }) }

        if ($active | is-empty) {
          {count: 0, label: ""} | to json --raw
        } else {
          let t = ($active | first)

          {
            count: ($active | length)

            # the project falls back to the description, the rule the on-modify hook uses
            label: ($t.project? | default $t.description | str substring 0..<30)
          } | to json --raw
        }
      }
    '';
  in {
    config = lib.mkIf (config._.status_bar == "dux"){
      _.dux-left-widgets = ["taskwarrior"];

      programs.dank-material-shell = {
        plugins.taskwarrior.src = pkgs.symlinkJoin {
          name  = "dms-taskwarrior-plugin";
          paths = [
            (pkgs.writeTextDir "plugin.json" (builtins.toJSON {
              id           = "taskwarrior";
              name         = "Taskwarrior";
              description  = "Shows the active taskwarrior task in the bar";
              version      = "1.0.0";
              author       = "lunics";
              type         = "widget";
              capabilities = ["dankbar-widget"];
              component    = "./taskwarrior.qml";
              icon         = "task_alt";
            }))

            # the reader is a store path, the qml cannot resolve it on its own
            (pkgs.writeTextDir "taskwarrior.qml" (builtins.replaceStrings
              ["@reader@"] ["${reader}/bin/dms-taskwarrior"]
              (builtins.readFile ./taskwarrior.qml)))
          ];
        };
      };
    };
  };
}
