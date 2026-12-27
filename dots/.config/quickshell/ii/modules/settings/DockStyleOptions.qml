import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.services
import qs.modules.common
import qs.modules.common.widgets

/**
 * Look of the dock and its icons. Shown in both the Quick and Interface pages.
 */
ColumnLayout {
    id: root
    Layout.fillWidth: true
    spacing: 4

    readonly property string iconScript: Quickshell.shellPath("scripts/colors/icon-theme.sh")
    property var iconPacks: []
    property string iconPack: ""

    Process {
        running: true
        command: [root.iconScript, "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n").filter(line => line.length > 0);
                root.iconPack = lines.find(line => line.startsWith("*"))?.slice(1) ?? "";
                root.iconPacks = lines.map(line => line.replace("*", ""));
            }
        }
    }

    ContentSubsection {
        title: Translation.tr("App icons")
        ConfigSelectionArray {
            currentValue: root.iconPack
            onSelected: newValue => {
                root.iconPack = newValue;
                Quickshell.execDetached([root.iconScript, "set", newValue]);
            }
            options: root.iconPacks.map(name => ({ displayName: name, icon: ["WhiteSur", "Mac + Hatter"].includes(name) ? "laptop_mac" : "interests", value: name }))
        }
    }

    ConfigSwitch {
        buttonIcon: "laptop_mac"
        text: Translation.tr("Mac style")
        checked: Config.options.dock.macStyle
        onCheckedChanged: {
            Config.options.dock.macStyle = checked;
        }
    }
    ConfigSpinBox {
        icon: "height"
        text: Translation.tr("Dock height")
        value: Config.options.dock.height
        from: 50
        to: 90
        stepSize: 5
        onValueChanged: {
            Config.options.dock.height = value;
        }
    }
    ConfigSpinBox {
        icon: "zoom_in"
        text: Translation.tr("Icon magnification on hover (%)")
        value: Config.options.dock.magnification
        from: 100
        to: 160
        stepSize: 5
        onValueChanged: {
            Config.options.dock.magnification = value;
        }
    }
    ConfigSpinBox {
        icon: "blur_on"
        text: Translation.tr("Dock transparency (%)")
        value: Config.options.dock.transparency
        from: 0
        to: 45
        stepSize: 5
        onValueChanged: {
            Config.options.dock.transparency = value;
        }
    }
}
