import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets.widgetCanvas

AbstractWidget {
    id: root

    required property string configEntryName
    required property int screenWidth
    required property int screenHeight
    required property int scaledScreenWidth
    required property int scaledScreenHeight
    required property real wallpaperScale
    property bool visibleWhenLocked: false
    property var configEntry: Config.options.background.widgets[configEntryName]
    property string placementStrategy: configEntry.placementStrategy
    readonly property real edgeMargin: 24 // Screens can differ in size, keep the widget off the right/bottom edge
    // Smart arrangement: { name: { x, y, color } } for this screen, empty when off
    property var arrangement: ({})
    readonly property bool smart: Config.options.background.widgets.smartArrange
    readonly property var smartSpot: smart ? (arrangement?.[configEntryName] ?? null) : null
    readonly property bool waiting: (!Config.ready || (smart && arrangement === null)) && !GlobalStates.screenLocked
    property real maxHeight: implicitHeight // Room to keep free for widgets that grow
    property real targetX: Math.max(0, Math.min(configEntry.x, scaledScreenWidth - width - edgeMargin))
    property real targetY : Math.max(0, Math.min(configEntry.y, scaledScreenHeight - height - edgeMargin))
    property real homeX: movedTo?.x ?? smartSpot?.x ?? targetX
    property real homeY: movedTo?.y ?? smartSpot?.y ?? targetY
    property var movedTo: null // Dragged while smart: lasts until the next arrangement
    x: homeX
    y: homeY
    animateXPos: opacity === 1 // Appear in place, slide only when already in view
    animateYPos: opacity === 1
    visible: opacity > 0 || waiting // Its size is needed to find it a place
    opacity: (waiting || (GlobalStates.screenLocked && !visibleWhenLocked)) ? 0 : 1
    Behavior on opacity {
        animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
    }
    scale: (draggable && containsPress) ? 1.05 : 1
    Behavior on scale {
        animation: Appearance.animation.elementResize.numberAnimation.createObject(this)
    }

    draggable: smart || placementStrategy === "free"
    // Each screen draws its own copy, so a widget dragged past the edge would just disappear
    drag.minimumX: 0
    drag.maximumX: scaledScreenWidth - width
    drag.minimumY: 0
    drag.maximumY: scaledScreenHeight - height
    onReleased: {
        if (root.x === root.homeX && root.y === root.homeY) return;
        if (root.smart) {
            root.movedTo = { x: root.x, y: root.y };
        } else {
            root.targetX = root.x;
            root.targetY = root.y;
            configEntry.x = root.targetX;
            configEntry.y = root.targetY;
        }
        // Dragging replaced the bindings
        root.x = Qt.binding(() => root.homeX);
        root.y = Qt.binding(() => root.homeY);
    }
    onArrangementChanged: root.movedTo = null
    onSmartChanged: {
        root.movedTo = null;
        refreshPlacementIfNeeded();
    }
    onSmartSpotChanged: if (smartSpot) root.dominantColor = smartSpot.color

    property bool needsColText: false
    property color dominantColor: Appearance.colors.colPrimary
    property bool dominantColorIsDark: dominantColor.hslLightness < 0.5
    property color colText: {
        const onNormalBackground = (GlobalStates.screenLocked && Config.options.lock.blur.enable)
        const adaptiveColor = ColorUtils.colorWithLightness(Appearance.colors.colPrimary, (dominantColorIsDark ? 0.8 : 0.12))
        return onNormalBackground ? Appearance.colors.colOnLayer0 : adaptiveColor;
    }

    property bool wallpaperIsVideo: Config.options.background.wallpaperPath.endsWith(".mp4") || Config.options.background.wallpaperPath.endsWith(".webm") || Config.options.background.wallpaperPath.endsWith(".mkv") || Config.options.background.wallpaperPath.endsWith(".avi") || Config.options.background.wallpaperPath.endsWith(".mov")
    property string wallpaperPath: wallpaperIsVideo ? Config.options.background.thumbnailPath : Config.options.background.wallpaperPath
    
    onWallpaperPathChanged: refreshPlacementIfNeeded()
    onPlacementStrategyChanged: refreshPlacementIfNeeded()
    Connections {
        target: Config
        function onReadyChanged() { refreshPlacementIfNeeded() }
    }
    function refreshPlacementIfNeeded() {
        if (!Config.ready || root.smart) return;
        if (root.placementStrategy === "free" && !root.needsColText) return;
        leastBusyRegionProc.wallpaperPath = root.wallpaperPath;
        leastBusyRegionProc.running = false;
        leastBusyRegionProc.running = true;
    }
    Process {
        id: leastBusyRegionProc
        property string wallpaperPath: root.wallpaperPath
        // TODO: make these less arbitrary
        property int contentWidth: 300
        property int contentHeight: 300
        property int horizontalPadding: 200
        property int verticalPadding: 200
        command: [Quickshell.shellPath("scripts/images/least-busy-region-venv.sh") // Comments to force the formatter to break lines
            , "--screen-width", Math.round(root.scaledScreenWidth) //
            , "--screen-height", Math.round(root.scaledScreenHeight) //
            , "--width", contentWidth //
            , "--height", contentHeight //
            , "--horizontal-padding", horizontalPadding //
            , "--vertical-padding", verticalPadding //
            , wallpaperPath //
            , ...(root.placementStrategy === "mostBusy" ? ["--busiest"] : [])
            // "--visual-output",
        ]
        stdout: StdioCollector {
            id: leastBusyRegionOutputCollector
            onStreamFinished: {
                const output = leastBusyRegionOutputCollector.text;
                // console.log("[Background] Least busy region output:", output)
                if (output.length === 0) return;
                const parsedContent = JSON.parse(output);
                root.dominantColor = parsedContent.dominant_color || Appearance.colors.colPrimary;
                if (root.placementStrategy === "free") return;
                root.targetX = parsedContent.center_x * root.wallpaperScale - root.width / 2;
                root.targetY  = parsedContent.center_y * root.wallpaperScale - root.height / 2;
            }
        }
    }
}

