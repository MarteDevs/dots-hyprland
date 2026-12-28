pragma ComponentBehavior: Bound

import qs
import qs.services
import qs.modules.common
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: clockColumn
    spacing: 4

    // The lock screen has room for a big clock, to be read from afar
    readonly property bool locked: GlobalStates.screenLocked
    property bool isVertical: locked ? Config.options.lock.centerClock : Config.options.background.widgets.clock.digital.vertical
    property color colText: Appearance.colors.colOnSecondaryContainer
    property var textHorizontalAlignment: Text.AlignHCenter

    // Time
    ClockText {
        id: timeTextTop
        text: clockColumn.isVertical ? DateTime.time.split(":")[0].padStart(2, "0") : DateTime.time
        color: clockColumn.colText
        horizontalAlignment: clockColumn.locked ? clockColumn.textHorizontalAlignment : Text.AlignHCenter
        font {
            pixelSize: clockColumn.locked ? (clockColumn.isVertical ? 210 : 150) : Config.options.background.widgets.clock.digital.font.size
            weight: clockColumn.locked ? 750 : Config.options.background.widgets.clock.digital.font.weight
            family: Config.options.background.widgets.clock.digital.font.family
            variableAxes: ({
                    "wdth": clockColumn.locked ? 120 : Config.options.background.widgets.clock.digital.font.width,
                    "ROND": clockColumn.locked ? 100 : Config.options.background.widgets.clock.digital.font.roundness
                })
        }
    }

    Loader {
        Layout.topMargin: clockColumn.locked ? -90 : -40
        Layout.fillWidth: true
        active: clockColumn.isVertical
        visible: active
        sourceComponent: ClockText {
            id: timeTextBottom
            text: DateTime.time.split(":")[1].split(" ")[0].padStart(2, "0")
            color: clockColumn.locked ? Appearance.colors.colPrimary : clockColumn.colText
            horizontalAlignment: clockColumn.textHorizontalAlignment
            font {
                pixelSize: timeTextTop.font.pixelSize
                weight: timeTextTop.font.weight
                family: timeTextTop.font.family
                variableAxes: timeTextTop.font.variableAxes
            }
        }
    }

    // Date
    ClockText {
        visible: Config.options.background.widgets.clock.digital.showDate
        Layout.topMargin: -20
        Layout.fillWidth: true
        text: clockColumn.locked ? DateTime.clock.date.toLocaleDateString(Qt.locale(), Locale.LongFormat) : DateTime.longDate
        font.pixelSize: clockColumn.locked ? 28 : 20
        font.weight: clockColumn.locked ? 500 : 350
        color: clockColumn.locked && !clockColumn.isVertical ? Appearance.colors.colPrimary : clockColumn.colText
        horizontalAlignment: clockColumn.textHorizontalAlignment
    }

    // Quote
    ClockText {
        visible: Config.options.background.widgets.clock.quote.enable && Config.options.background.widgets.clock.quote.text.length > 0
        font.pixelSize: Appearance.font.pixelSize.normal
        text: Config.options.background.widgets.clock.quote.text
        animateChange: false
        color: clockColumn.colText
        horizontalAlignment: clockColumn.textHorizontalAlignment
    }
}
