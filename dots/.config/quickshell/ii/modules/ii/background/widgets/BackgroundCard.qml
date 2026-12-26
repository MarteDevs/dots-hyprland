import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.widgets

/**
 * A background widget drawn as a rounded card. Children are laid out in a column.
 */
AbstractBackgroundWidget {
    id: root

    default property alias content: contentColumn.data
    property real padding: 14

    implicitWidth: 184
    implicitHeight: contentColumn.implicitHeight + padding * 2

    StyledRectangularShadow {
        target: card
    }

    Rectangle {
        id: card
        anchors.fill: parent
        radius: Appearance.rounding.normal
        color: Appearance.colors.colLayer0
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
