pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets

BackgroundCard {
    id: root

    configEntryName: "media"
    implicitWidth: 280

    property list<real> visualizerPoints: []
    readonly property var player: MprisController.activePlayer
    visible: opacity > 0 && (root.player?.trackTitle ?? "").length > 0

    component ControlButton: RippleButton {
        id: controlButton
        required property string symbol
        implicitWidth: 28
        implicitHeight: 28
        buttonRadius: Appearance.rounding.full
        contentItem: MaterialSymbol {
            text: controlButton.symbol
            fill: 1
            iconSize: 20
            horizontalAlignment: Text.AlignHCenter
            color: Appearance.colors.colPrimary
        }
    }

    WaveVisualizer {
        parent: root // Behind the whole card, not in its column
        anchors {
            leftMargin: root.padding
            rightMargin: root.padding
            bottomMargin: 1
        }
        visible: points.length > 0
        points: root.visualizerPoints
        color: Appearance.colors.colPrimary
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 12

        ClippingRectangle {
            implicitWidth: 64
            implicitHeight: 64
            radius: Appearance.rounding.small
            color: Appearance.colors.colSecondaryContainer

            MaterialSymbol {
                anchors.centerIn: parent
                visible: art.status !== Image.Ready
                text: "music_note"
                iconSize: 28
                color: Appearance.colors.colOnSecondaryContainer
            }
            Image {
                id: art
                anchors.fill: parent
                source: root.player?.trackArtUrl ?? ""
                sourceSize.height: 128
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            StyledText {
                Layout.fillWidth: true
                text: root.player?.trackTitle ?? ""
                textFormat: Text.PlainText
                elide: Text.ElideRight
                maximumLineCount: 1
                font.weight: Font.Medium
                color: Appearance.colors.colOnLayer0
            }
            StyledText {
                Layout.fillWidth: true
                visible: text.length > 0
                text: root.player?.trackArtist ?? ""
                textFormat: Text.PlainText
                elide: Text.ElideRight
                maximumLineCount: 1
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: Appearance.colors.colSubtext
            }
            RowLayout {
                Layout.leftMargin: -6
                spacing: 2

                ControlButton {
                    symbol: "skip_previous"
                    enabled: MprisController.canGoPrevious
                    onClicked: MprisController.previous()
                }
                ControlButton {
                    symbol: MprisController.isPlaying ? "pause" : "play_arrow"
                    enabled: MprisController.canTogglePlaying
                    onClicked: MprisController.togglePlaying()
                }
                ControlButton {
                    symbol: "skip_next"
                    enabled: MprisController.canGoNext
                    onClicked: MprisController.next()
                }
            }
        }
    }
}
