{
  flake.aspects.regular-sleep-svc.homeManager = { config, pkgs, ... }:
  let
    bin    = "/run/current-system/sw/bin";
    notify = "${config._.profile}/bin/notify-send";

    # logind answers CanHibernate unprivileged: yes, no, na or challenge
    script = pkgs.writeShellScript "regular-sleep" ''
      # a calendar timer missed during a suspend fires on resume, whatever the hour
      now=$(${bin}/date +%H%M)
      if [ "$now" -lt 2250 ] || [ "$now" -ge 2300 ]; then
        exit 0
      fi

      # sleep ignores suspended time, a manual suspend mid-countdown would end it on the next resume
      start=$(${bin}/date +%s)
      still-on-time() {
        [ $(( $(${bin}/date +%s) - start )) -le "$1" ] || exit 0
      }

      action=suspend
      if [ "$(${bin}/busctl call org.freedesktop.login1 /org/freedesktop/login1 \
           org.freedesktop.login1.Manager CanHibernate)" = 's "yes"' ]; then
        action=hibernate
      fi

      ${notify} -t 5000 "$action in 10 minutes"
      ${bin}/sleep 300
      still-on-time 330
      ${notify} -t 10000 "$action in 5 minutes"
      ${bin}/sleep 300
      still-on-time 630
      ${notify} -t 10000 -u critical "$action in 10 seconds"
      ${bin}/sleep 10
      still-on-time 660
      ${config._.profile}/bin/save_env    # unlike the aliases, a failure never cancels the sleep
      ${bin}/systemctl "$action"
    '';
  in {
    systemd.user = {
      timers."regular-sleep" = {
        Unit.Description = "Suspend or hibernate (if supported) machine every night at 23:00 pm";
        Timer = {
          OnCalendar = "22:50";
          Persistent = false;
        };
        Install.WantedBy = [ "default.target" ];
      };

      services."regular-sleep" = {
        Unit.Description = "suspend or hibernate machine once regular-sleep.timer is triggered";
        Service = {
          Type      = "oneshot";
          ExecStart = "${script}";
        };
      };
    };
  };
}
