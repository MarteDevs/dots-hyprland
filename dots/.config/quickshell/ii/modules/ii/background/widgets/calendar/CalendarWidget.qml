pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets
import "../../../sidebarRight/calendar/calendar_layout.js" as CalendarLayout

BackgroundCard {
    id: root

    configEntryName: "calendar"
    implicitWidth: 208

    property int monthShift: 0
    readonly property string today: Qt.formatDate(DateTime.clock.date, "yyyy-MM-dd")
    readonly property var viewingDate: {
        // From the clock: at midnight new Date() can still be a few ms behind it
        const today = new Date(`${root.today}T00:00`);
        return root.monthShift === 0 ? today : new Date(today.getFullYear(), today.getMonth() + root.monthShift, 1);
    }
    // Skip weeks that belong entirely to the next month
    readonly property var weeks: CalendarLayout.getCalendarLayout(root.viewingDate, root.monthShift === 0).filter(week => week.some(day => day.today !== -1))

    onWheel: event => root.monthShift += event.angleDelta.y > 0 ? -1 : 1

    component NavButton: RippleButton {
        id: navButton
        required property string symbol
        implicitWidth: 24
        implicitHeight: 24
        buttonRadius: Appearance.rounding.full
        contentItem: MaterialSymbol {
            text: navButton.symbol
            iconSize: 18
            horizontalAlignment: Text.AlignHCenter
            color: Appearance.colors.colOnLayer0
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 2

        StyledText {
            Layout.fillWidth: true
            Layout.leftMargin: 6
            text: {
                const name = root.viewingDate.toLocaleDateString(Qt.locale(), "MMMM yyyy");
                return name.charAt(0).toUpperCase() + name.slice(1);
            }
            elide: Text.ElideRight
            font.weight: Font.Medium
            color: Appearance.colors.colOnLayer0
        }
        NavButton {
            visible: root.monthShift !== 0
            symbol: "today"
            onClicked: root.monthShift = 0
        }
        NavButton {
            symbol: "chevron_left"
            onClicked: root.monthShift--
        }
        NavButton {
            symbol: "chevron_right"
            onClicked: root.monthShift++
        }
    }

    Grid {
        Layout.alignment: Qt.AlignHCenter
        columns: 7
        spacing: 2

        Repeater {
            model: 7
            StyledText {
                required property int index
                width: 24
                horizontalAlignment: Text.AlignHCenter
                text: Qt.locale().dayName((index + 1) % 7, Locale.ShortFormat).slice(0, 2) // Monday first
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: Appearance.colors.colPrimary
            }
        }

        Repeater {
            model: [].concat(...root.weeks)
            Rectangle {
                id: dayCell
                required property var modelData
                width: 24
                height: 24
                radius: Appearance.rounding.full
                color: modelData.today === 1 ? Appearance.colors.colPrimary : "transparent"

                StyledText {
                    anchors.centerIn: parent
                    text: dayCell.modelData.day
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: dayCell.modelData.today === 1 ? Appearance.colors.colOnPrimary : dayCell.modelData.today === 0 ? Appearance.colors.colOnLayer0 : Appearance.colors.colOutlineVariant
                }
            }
        }
    }
}
