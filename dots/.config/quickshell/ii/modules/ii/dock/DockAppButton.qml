import qs
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import Qt5Compat.GraphicalEffects
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets

DockButton {
    id: root
    property var appToplevel
    property var appListRoot
    property int lastFocused: -1
    property real iconSize: Config.options.dock.height - 25
    // The most that still fits above the dock before the window cuts it
    readonly property real maxZoom: Math.max(1, Math.min(Config.options.dock.magnification / 100, (iconSize + 22) / iconSize))
    // 1 under the pointer, fading to 0 two icons away
    property real restCenter: 0
    property real closeness: {
        const distance = Math.abs(appListRoot.pointerX - restCenter) / (appListRoot.cellWidth * 2);
        return distance < 1 ? (1 + Math.cos(Math.PI * distance)) / 2 : 0;
    }
    Behavior on closeness {
        NumberAnimation { duration: 90; easing.type: Easing.OutQuad }
    }
    property real countDotWidth: 10
    property real countDotHeight: 4
    property bool appIsActive: appToplevel.toplevels.find(t => (t.activated == true)) !== undefined

    readonly property bool isSeparator: appToplevel.appId === "SEPARATOR"
    property var desktopEntry: DesktopEntries.heuristicLookup(appToplevel.appId)
    readonly property bool isLauncher: appToplevel.appId === "LAUNCHER"
    readonly property bool isTrash: appToplevel.appId === "TRASH"
    readonly property bool macStyle: Config.options.dock.macStyle
    enabled: !isSeparator
    implicitWidth: isSeparator ? appListRoot.separatorWidth : appListRoot.cellWidth + iconSize * (maxZoom - 1) * closeness
    colBackgroundHover: macStyle ? "transparent" : Appearance.colors.colLayer1Hover

    readonly property string label: root.isLauncher ? Translation.tr("Applications") : root.isTrash ? Translation.tr("Trash") : (root.desktopEntry?.name ?? root.appToplevel.appId)
    readonly property bool showsLabel: hovered && macStyle && !isSeparator && appToplevel.toplevels.length === 0 // Open apps show their windows instead
    onShowsLabelChanged: if (showsLabel) appListRoot.labelButton = root

    Connections {
        target: DesktopEntries

        function onApplicationsChanged() {
            root.desktopEntry = DesktopEntries.heuristicLookup(appToplevel.appId);
        }
    }

    Loader {
        active: isSeparator
        anchors {
            fill: parent
            topMargin: dockVisualBackground.margin + dockRow.padding + (root.macStyle ? 0 : Appearance.rounding.normal)
            bottomMargin: dockVisualBackground.margin + dockRow.padding + (root.macStyle ? 0 : Appearance.rounding.normal)
        }
        sourceComponent: DockSeparator {}
    }

    Loader {
        anchors.fill: parent
        active: appToplevel.toplevels.length > 0
        sourceComponent: MouseArea {
            id: mouseArea
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
            onEntered: {
                appListRoot.lastHoveredButton = root
                appListRoot.buttonHovered = true
                lastFocused = appToplevel.toplevels.length - 1
            }
            onExited: {
                if (appListRoot.lastHoveredButton === root) {
                    appListRoot.buttonHovered = false
                }
            }
        }
    }

    onClicked: {
        if (isLauncher) {
            GlobalStates.overviewOpen = !GlobalStates.overviewOpen;
            return;
        }
        if (appToplevel.toplevels.length === 0) {
            root.launch();
            return;
        }
        lastFocused = (lastFocused + 1) % appToplevel.toplevels.length
        appToplevel.toplevels[lastFocused].activate()
    }

    function launch() {
        if (isTrash) Quickshell.execDetached(["dolphin", "trash:/"]);
        else root.desktopEntry?.execute();
        root.launched();
    }
    signal launched

    middleClickAction: () => root.launch()

    altAction: () => {
        if (!isLauncher && !isTrash) TaskbarApps.togglePin(appToplevel.appId);
    }

    contentItem: Loader {
        active: !isSeparator
        sourceComponent: Item {
            anchors.centerIn: parent

            Connections {
                target: root
                function onLaunched() { bounce.restart(); }
            }
            SequentialAnimation {
                id: bounce
                loops: 2
                NumberAnimation { target: iconShift; property: "y"; to: -10; duration: 160; easing.type: Easing.OutQuad }
                NumberAnimation { target: iconShift; property: "y"; to: 0; duration: 260; easing.type: Easing.OutBounce }
            }

            Loader {
                id: iconImageLoader
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    bottom: parent.verticalCenter
                    bottomMargin: -root.iconSize / 2
                }
                // Drawn at its largest size and shrunk, so it stays sharp when magnified
                transformOrigin: Item.Bottom
                scale: (1 + (root.maxZoom - 1) * root.closeness) / root.maxZoom
                transform: Translate { id: iconShift }
                active: !root.isSeparator
                sourceComponent: IconImage {
                    source: Quickshell.iconPath(root.isLauncher ? "applications-all"
                        : root.isTrash ? (root.appListRoot.trashFull ? "user-trash-full" : "user-trash")
                        : AppSearch.guessIcon(appToplevel.appId), "image-missing")
                    implicitSize: root.iconSize * root.maxZoom
                }
            }

            Loader {
                active: Config.options.dock.monochromeIcons
                anchors.fill: iconImageLoader
                transformOrigin: Item.Bottom
                scale: iconImageLoader.scale
                transform: Translate { y: iconShift.y }
                sourceComponent: Item {
                    Desaturate {
                        id: desaturatedIcon
                        visible: false // There's already color overlay
                        anchors.fill: parent
                        source: iconImageLoader
                        desaturation: 0.8
                    }
                    ColorOverlay {
                        anchors.fill: desaturatedIcon
                        source: desaturatedIcon
                        color: ColorUtils.transparentize(Appearance.colors.colPrimary, 0.9)
                    }
                }
            }

            RowLayout {
                spacing: 3
                anchors {
                    top: iconImageLoader.bottom
                    topMargin: 2
                    horizontalCenter: parent.horizontalCenter
                }
                Repeater {
                    model: Math.min(appToplevel.toplevels.length, 3)
                    delegate: Rectangle {
                        required property int index
                        radius: Appearance.rounding.full
                        implicitWidth: (root.macStyle || appToplevel.toplevels.length > 3) ? root.countDotHeight // Circles when too many
                            : (appIsActive && appToplevel.toplevels.length === 1) ? root.countDotWidth * 2 : root.countDotWidth
                        Behavior on implicitWidth {
                            animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
                        }
                        implicitHeight: root.countDotHeight
                        color: appIsActive ? Appearance.colors.colPrimary : ColorUtils.transparentize(Appearance.colors.colOnLayer0, 0.4)
                    }
                }
            }
        }
    }
}
