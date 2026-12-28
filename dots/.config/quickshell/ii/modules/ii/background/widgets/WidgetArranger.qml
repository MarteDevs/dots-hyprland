import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.modules.common

/**
 * Asks for the tidiest widget layout that leaves the wallpaper's subject visible.
 * Runs once per change of wallpaper, screen size or set of widgets.
 */
Item {
    id: root

    required property Item canvas
    required property string wallpaperPath
    required property int screenWidth
    required property int screenHeight
    property var arrangement: null // Until the first answer: widgets stay hidden instead of travelling to their place

    readonly property var options: Config.options.background.widgets
    readonly property string trigger: [
        Config.ready, options.smartArrange, wallpaperPath, screenWidth, screenHeight,
        options.clock.style, options.clock.digital.vertical, options.clock.digital.font.size, options.clock.quote.enable,
        ...["clock", "weather", "calendar", "media", "resources", "pomodoro", "claude", "todo"].map(name => options[name].enable)
    ].join("|")
    onTriggerChanged: settle.restart()
    Component.onCompleted: settle.restart()

    Timer { // Let new widgets load and get their size
        id: settle
        interval: 500
        onTriggered: {
            if (!Config.ready || !root.options.smartArrange) return;
            if (root.wallpaperPath.length === 0) {
                root.arrangement = {};
                return;
            }
            if (GlobalStates.screenLocked) { // The clock has another size while locked
                settle.restart();
                return;
            }
            const widgets = Array.from(root.canvas.children)
                .filter(child => child.shown && child.item?.configEntryName)
                .map(child => child.item);
            proc.running = false;
            proc.command = [Quickshell.shellPath("scripts/images/arrange-widgets-venv.sh"),
                root.wallpaperPath, root.screenWidth, root.screenHeight,
                ...widgets.map(w => [w.configEntryName, w.implicitWidth, w.implicitHeight, w.maxHeight].join(":"))
            ];
            proc.running = true;
        }
    }

    Process {
        id: proc
        stdout: StdioCollector {
            onStreamFinished: if (text.length > 0) root.arrangement = JSON.parse(text)
        }
        onExited: (exitCode, exitStatus) => { // It failed on its own (not restarted): use the saved places
            if (exitCode !== 0 && exitStatus === 0 && root.arrangement === null) root.arrangement = {};
        }
    }
}
