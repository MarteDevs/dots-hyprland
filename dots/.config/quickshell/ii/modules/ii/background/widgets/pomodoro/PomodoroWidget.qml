import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets

BackgroundCard {
    id: root

    configEntryName: "pomodoro"

    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        CircularProgress {
            implicitSize: 52
            lineWidth: 4
            colPrimary: Appearance.colors.colPrimary
            value: TimerService.pomodoroSecondsLeft / TimerService.pomodoroLapDuration

            RippleButton {
                anchors.centerIn: parent
                implicitWidth: 34
                implicitHeight: 34
                buttonRadius: Appearance.rounding.full
                onClicked: TimerService.togglePomodoro()
                contentItem: MaterialSymbol {
                    text: TimerService.pomodoroRunning ? "pause" : "play_arrow"
                    fill: 1
                    iconSize: 22
                    horizontalAlignment: Text.AlignHCenter
                    color: Appearance.colors.colPrimary
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            StyledText {
                text: {
                    const minutes = Math.floor(TimerService.pomodoroSecondsLeft / 60).toString().padStart(2, "0");
                    const seconds = Math.floor(TimerService.pomodoroSecondsLeft % 60).toString().padStart(2, "0");
                    return `${minutes}:${seconds}`;
                }
                font.pixelSize: 22
                color: Appearance.colors.colOnLayer0
            }
            StyledText {
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: TimerService.pomodoroLongBreak ? Translation.tr("Long break") : TimerService.pomodoroBreak ? Translation.tr("Break") : Translation.tr("Focus")
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: Appearance.colors.colSubtext
            }
        }

        RippleButton {
            implicitWidth: 28
            implicitHeight: 28
            buttonRadius: Appearance.rounding.full
            enabled: (TimerService.pomodoroSecondsLeft < TimerService.pomodoroLapDuration) || TimerService.pomodoroCycle > 0 || TimerService.pomodoroBreak
            onClicked: TimerService.resetPomodoro()
            contentItem: MaterialSymbol {
                text: "restart_alt"
                iconSize: 18
                horizontalAlignment: Text.AlignHCenter
                color: Appearance.colors.colOnLayer0
            }
        }
    }
}
