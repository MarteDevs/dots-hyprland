pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets

BackgroundCard {
    id: root

    configEntryName: "resources"
    property bool showBattery: false

    component Gauge: ColumnLayout {
        id: gauge
        required property string icon
        required property string label
        required property real value
        property real warningThreshold: 0.9

        Layout.fillWidth: true
        spacing: 4

        CircularProgress {
            Layout.alignment: Qt.AlignHCenter
            implicitSize: 44
            lineWidth: 4
            value: Math.max(0, Math.min(1, gauge.value))
            colPrimary: gauge.value >= gauge.warningThreshold ? Appearance.colors.colError : Appearance.colors.colPrimary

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
            text: gauge.label
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colOnLayer0
        }
    }

    RowLayout {
        Layout.fillWidth: true

        Gauge {
            visible: root.showBattery && Battery.available
            icon: Battery.isCharging ? "bolt" : "battery_android_full"
            value: Battery.percentage
            warningThreshold: Battery.isLow && !Battery.isCharging ? 0 : 2 // Here low is the bad end
            label: `${Math.round(Battery.percentage * 100)}%`
        }
        Gauge {
            icon: "planner_review"
            value: ResourceUsage.cpuUsage
            label: `${Math.round(ResourceUsage.cpuUsage * 100)}%`
        }
        Gauge {
            icon: "memory"
            value: ResourceUsage.memoryUsedPercentage
            label: `${Math.round(ResourceUsage.memoryUsedPercentage * 100)}%`
        }
        Gauge {
            icon: "device_thermostat"
            value: ResourceUsage.cpuTemperature / 100
            label: ResourceUsage.cpuTemperature > 0 ? `${Math.round(ResourceUsage.cpuTemperature)}°` : "--"
        }
    }
}
