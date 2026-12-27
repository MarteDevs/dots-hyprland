pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.modules.ii.background.widgets

/**
 * Claude plan limits, as last saved by scripts/claude/usage-statusline.sh
 */
BackgroundCard {
    id: root

    configEntryName: "claude"

    property var usage: ({})
    readonly property var week: usage.seven_day

    FileView {
        path: FileUtils.trimFileProtocol(`${Directories.state}/user/claude-usage.json`)
        watchChanges: true
        printErrors: false // Missing until Claude Code is used
        onFileChanged: reload()
        onLoaded: {
            try {
                root.usage = JSON.parse(text()) ?? {};
            } catch (e) {
                console.log("[Claude widget] Cannot read the usage file: " + e);
            }
        }
    }

    component Gauge: ColumnLayout {
        id: gauge
        required property string icon
        required property string name
        required property var limit
        // Once the window ends the saved number no longer counts
        readonly property real used: !limit || limit.resets_at * 1000 <= DateTime.clock.date.getTime() ? 0 : limit.used_percentage

        Layout.fillWidth: true
        spacing: 4

        CircularProgress {
            Layout.alignment: Qt.AlignHCenter
            implicitSize: 44
            lineWidth: 4
            value: Math.max(0, Math.min(1, gauge.used / 100))
            colPrimary: gauge.used >= 80 ? Appearance.colors.colError : Appearance.colors.colPrimary

            MaterialSymbol {
                anchors.centerIn: parent
                text: gauge.icon
                iconSize: 18
                color: Appearance.colors.colOnLayer0
            }
        }

        StyledText {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: `${gauge.name} ${gauge.limit ? Math.round(gauge.used) + "%" : "--"}`
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colOnLayer0
        }
    }

    StyledText {
        text: "Claude"
        font.weight: Font.Medium
        color: Appearance.colors.colOnLayer0
    }

    RowLayout {
        Layout.fillWidth: true

        Gauge {
            icon: "schedule"
            name: "5 h"
            limit: root.usage.five_hour
        }
        Gauge {
            icon: "date_range"
            name: Translation.tr("Week")
            limit: root.week
        }
    }

    StyledText {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: root.week ? Translation.tr("Resets %1").arg(Qt.locale().toString(new Date(root.week.resets_at * 1000), "ddd d, " + (Config.options?.time.format ?? "hh:mm"))) : Translation.tr("No data yet")
        font.pixelSize: Appearance.font.pixelSize.smaller
        elide: Text.ElideRight
        color: Appearance.colors.colSubtext
    }
}
