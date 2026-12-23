{
  flake.aspects.zellij.homeManager = { pkgs, lib, ... }:
  let
    # tab suffix from its panes, a program in a VM over ssh reaches it too through the terminal bytes:
    #   ✅ a pane titled "✅…" (OSC 2) is marked NeedsYou (BEL or OSC 9), eg. Claude Code finished
    #   🔔 any other pane marked NeedsYou, eg. Claude Code asks for a permission
    #   ⏳ a pane titled "⏳…", eg. Claude Code at work
    # the suffixes stick, the one in the tab name is the memory, until the tab is shown again
    attention-tabs = pkgs.writeShellApplication {
      name          = "zellij-attention-tabs";
      runtimeInputs = with pkgs; [ zellij jq gawk coreutils ];
      text          = ''
        mark-tabs() {
          local tabs
          tabs=$(zellij -s "$1" action list-tabs -j 2>/dev/null) || return 0
          zellij -s "$1" action list-panes -j 2>/dev/null | jq -r --argjson tabs "$tabs" '
            def needs: .attention.status == "NeedsYou" and .attention.muted != true;
            ($tabs | map({ key: (.tab_id | tostring), value: .active }) | from_entries) as $shown
            | [.[] | select(.is_plugin | not)] | group_by(.tab_id)[]
            | .[0].tab_id as $id | .[0].tab_name as $name
            | (($name | capture(" (?<s>✅|🔔|⏳)$") | .s) // "") as $cur
            | any(.[]; .title | startswith("⏳")) as $working
            | ( if   $shown[$id | tostring]                         then ""    # back on the tab: no suffix at all
                elif any(.[]; needs and (.title | startswith("✅"))) then "✅"
                elif any(.[]; needs)                                then "🔔"
                elif $cur == "✅" or $cur == "🔔"                    then $cur    # sticks until the tab is shown
                elif $working                                       then "⏳"
                elif $cur == "⏳" and any(.[]; .title | startswith("✅")) then "✅"    # finished while away
                else "" end ) as $sfx
            | (($name | sub(" (✅|🔔|⏳)$"; "")) + (if $sfx == "" then "" else " " + $sfx end)) as $want
            | select($want != $name)
            | "\($id)\t\($want)"' \
          | while IFS=$'\t' read -r id name; do
              zellij -s "$1" action rename-tab-by-id "$id" "$name" || true
            done
        }

        while :; do
          # live sessions only, an exited one has no server to ask
          for session in $(zellij list-sessions -n 2>/dev/null | awk '!/EXITED/ { print $1 }' || true); do
            mark-tabs "$session" || true
          done
          sleep 2
        done
      '';
    };
  in {
    systemd.user.services.zellij-attention-tabs = {
      Unit.Description = "mark the zellij tabs with ⏳ ✅ 🔔 from the state of their panes";
      Service = {
        ExecStart  = lib.getExe attention-tabs;
        Restart    = "always";
        RestartSec = 5;
      };
      Install.WantedBy = ["default.target"];
    };
  };
}
