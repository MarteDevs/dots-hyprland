import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets

/**
 * A background widget drawn as a rounded card. Children are laid out in a column.
 */
AbstractBackgroundWidget {
    id: root

    default property alias content: contentColumn.data
    property real padding: 14
    readonly property bool glass: visibleWhenLocked // The lock screen blurs the wallpaper behind the card

    implicitWidth: 184
    implicitHeight: contentColumn.implicitHeight + padding * 2

    StyledRectangularShadow {
        target: card
        visible: !root.glass
    }

    Rectangle {
        id: card
        anchors.fill: parent
        radius: Appearance.rounding.normal
        color: root.glass ? ColorUtils.applyAlpha(Appearance.colors.colLayer0, 0.5) : Appearance.colors.colLayer0
        border.width: root.glass ? 1 : 0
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
