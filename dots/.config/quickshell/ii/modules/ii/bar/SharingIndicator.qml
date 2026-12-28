import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import qs.modules.common
import qs.modules.common.widgets

// Aviso de pantalla compartida. Al pulsarlo muestra u oculta la barrita de Chrome, que se abre guardada (hypr/custom/rules.lua)
Rectangle {
    id: root
    property bool showText: true

    implicitWidth: row.implicitWidth + 8 * 2
    implicitHeight: row.implicitHeight + 2 * 2
    radius: Appearance.rounding.full
    color: Appearance.colors.colError

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 4
        MaterialSymbol {
            text: "screen_share"
            fill: 1
            iconSize: Appearance.font.pixelSize.larger
            color: Appearance.colors.colOnError
        }
        StyledText {
            visible: root.showText
            text: "Compartiendo"
            font.pixelSize: Appearance.font.pixelSize.small
            color: Appearance.colors.colOnError
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: Hyprland.dispatch('hl.dsp.workspace.toggle_special("compartir")')
    }
}
