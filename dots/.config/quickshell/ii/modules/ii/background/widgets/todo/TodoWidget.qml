pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets

BackgroundCard {
    id: root

    configEntryName: "todo"

    readonly property int maxShown: 4
    maxHeight: 215 // With every row shown
    // Keep the index in the full list, Todo needs it to mark items
    readonly property var pending: Todo.list.map((item, i) => ({ content: item.content, originalIndex: i, done: item.done })).filter(item => !item.done)

    RowLayout {
        Layout.fillWidth: true

        StyledText {
            Layout.fillWidth: true
            text: Translation.tr("To Do") + (root.pending.length > 0 ? ` · ${root.pending.length}` : "")
            font.weight: Font.Medium
            color: Appearance.colors.colOnLayer0
        }

        RippleButton {
            implicitWidth: 26
            implicitHeight: 26
            buttonRadius: Appearance.rounding.full
            // The background can't take keyboard input, so tasks are typed in the sidebar
            onClicked: {
                Persistent.states.sidebar.bottomGroup.collapsed = false;
                Persistent.states.sidebar.bottomGroup.tab = 1;
                GlobalStates.sidebarRightOpen = true;
            }
            contentItem: MaterialSymbol {
                text: "add"
                iconSize: 18
                horizontalAlignment: Text.AlignHCenter
                color: Appearance.colors.colOnLayer0
            }
        }
    }

    StyledText {
        visible: root.pending.length === 0
        text: Translation.tr("Nothing here!")
        color: Appearance.colors.colSubtext
    }

    Repeater {
        model: root.pending.slice(0, root.maxShown)

        RowLayout {
            id: taskRow
            required property var modelData
            Layout.fillWidth: true
            spacing: 6

            RippleButton {
                implicitWidth: 24
                implicitHeight: 24
                buttonRadius: Appearance.rounding.full
                onClicked: Todo.markDone(taskRow.modelData.originalIndex)
                contentItem: MaterialSymbol {
                    text: "radio_button_unchecked"
                    iconSize: 18
                    horizontalAlignment: Text.AlignHCenter
                    color: Appearance.colors.colPrimary
                }
            }

            StyledText {
                Layout.fillWidth: true
                text: taskRow.modelData.content
                textFormat: Text.PlainText
                elide: Text.ElideRight
                maximumLineCount: 1
                color: Appearance.colors.colOnLayer0
            }
        }
    }

    StyledText {
        visible: root.pending.length > root.maxShown
        text: `+${root.pending.length - root.maxShown}`
        color: Appearance.colors.colSubtext
    }
}
