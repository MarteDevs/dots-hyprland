pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland

/**
 * While a game is open: no compositor effects and silent notifications.
 * Applied at runtime, never saved, so a crash cannot leave it on.
 */
Singleton {
    id: root

    // Steam names Proton games steam_app_<id>, native ones use their own name. The two ids are RPG Maker MV and Wallpaper Engine
    // shortcut: other native games are not known, add their window class here when one is installed
    readonly property var gamePattern: /^(steam_app_(?!(363890|431960)$)\d+|dota2|cs2|gamescope)$/i
    readonly property bool active: ToplevelManager.toplevels.values.some(t => root.gamePattern.test(t.appId))
    property bool wasSilent: false

    function load() {} // Dummy to force init

    onActiveChanged: {
        if (active) {
            wasSilent = Notifications.silent;
            Notifications.silent = true;
            Quickshell.execDetached(["hyprctl", "eval", "hl.config({ animations = { enabled = false }, decoration = { blur = { enabled = false }, shadow = { enabled = false } } })"]);
        } else {
            Notifications.silent = wasSilent;
            Quickshell.execDetached(["hyprctl", "reload", "config-only"]);
        }
    }
}
