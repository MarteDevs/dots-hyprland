import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.functions

/**
 * A background widget drawn as a rounded card. Children are laid out in a column.
 */
AbstractBackgroundWidget {
    id: root

    default property alias content: contentColumn.data
    property real padding: 14

    implicitWidth: 184
    implicitHeight: contentColumn.implicitHeight + padding * 2

    Rectangle {
        id: card
        anchors.fill: parent
        radius: Appearance.rounding.normal
        color: ColorUtils.applyAlpha(Appearance.colors.colLayer0, root.visibleWhenLocked ? 0.55 : 0.72) // The lock screen blurs the wallpaper, the desktop does not
        border.width: 1
        border.color: ColorUtils.applyAlpha(Appearance.colors.colOnLayer0, 0.2)
    }

    ColumnLayout {
        id: contentColumn
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: root.padding
        }
        spacing: 8
    }
}
