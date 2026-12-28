pragma Singleton
pragma ComponentBehavior: Bound
import qs.modules.common
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

/**
 * Screensharing and mic activity.
 */
Singleton {
    id: root

    // El portal crea este nodo solo mientras una aplicación recibe la pantalla o una ventana (la cámara no cuenta)
    readonly property bool screenSharing: Pipewire.nodes.values.some(node => node.name === "xdg-desktop-portal-hyprland")
    property bool micActive: Pipewire.linkGroups.values.filter(pwlg => pwlg.source.type === PwNodeType.AudioSource && pwlg.target.type === PwNodeType.AudioInStream).map(pwlg => pwlg.target)
}
