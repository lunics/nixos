import QtQuick
import qs.Common
import qs.Widgets
import qs.Modules.Plugins

PluginComponent {
    id: root
    property var popoutService: null

    pluginId: "taskwarrior"

    // Only render the pill while a task is active (equivalent to the
    // `task +ACTIVE` guard in the hyprpanel module).
    visibilityCommand: "@reader@ --check"
    visibilityInterval: 10

    property string taskLabel: ""
    property int    count: 0
    property string displayText: ""

    function refresh() {
        Proc.runCommand("taskwarrior.read", ["@reader@"], function (stdout, exitCode) {
            if (exitCode !== 0 || !stdout)
                return
            try {
                var d = JSON.parse(stdout)
                root.taskLabel = String(d.label)
                root.count     = Number(d.count)
                // the other active tasks are only counted, never named
                root.displayText = root.taskLabel
                    + (root.count > 1 ? " +" + (root.count - 1) : "")
            } catch (e) {
            }
        }, 200)
    }

    Component.onCompleted: refresh()

    Timer {
        interval: 10000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    horizontalBarPill: Component {
        StyledRect {
            // The bar sizes widgets by implicitWidth (not width); hug the text exactly.
            implicitWidth: label.implicitWidth
            implicitHeight: parent.widgetThickness
            radius: Theme.cornerRadius
            color: Theme.surfaceContainerHigh

            StyledText {
                id: label
                anchors.centerIn: parent
                text: root.displayText
                color: Theme.surfaceText
                font.pixelSize: Theme.fontSizeMedium
            }
        }
    }

    verticalBarPill: Component {
        StyledRect {
            implicitWidth: parent.widgetThickness
            implicitHeight: label.implicitHeight + Theme.spacingM * 2
            radius: Theme.cornerRadius
            color: Theme.surfaceContainerHigh

            StyledText {
                id: label
                anchors.centerIn: parent
                text: root.displayText
                color: Theme.surfaceText
                font.pixelSize: Theme.fontSizeSmall
                rotation: 90
            }
        }
    }
}
