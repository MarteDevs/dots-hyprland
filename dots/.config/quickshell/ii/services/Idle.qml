pragma Singleton
import qs.modules.common
import QtQuick
import Quickshell
import Quickshell.Io

/**
 * Keeps the system from suspending on idle or lid close.
 */
Singleton {
    id: root

    property bool inhibit: false

    Connections {
        target: Persistent
        function onReadyChanged() {
            if (!Persistent.isNewHyprlandInstance) {
                root.inhibit = Persistent.states.idle.inhibit;
            } else {
                Persistent.states.idle.inhibit = root.inhibit;
            }
        }
    }

    function toggleInhibit(active = null) {
        if (active !== null) {
            root.inhibit = active;
        } else {
            root.inhibit = !root.inhibit;
        }
        Persistent.states.idle.inhibit = root.inhibit;
    }

    // Only blocks lid suspend. hypridle.conf looks for this lock by its name to skip idle suspend.
    // Locking, screen off, manual suspend and critical battery suspend keep working.
    Process {
        running: root.inhibit
        command: ["systemd-inhibit", "--what=handle-lid-switch", "--who=mantener-activo", "--why=Mantener el sistema activo", "sleep", "infinity"]
    }

    // Mientras se comparte la pantalla no se bloquea, apaga ni suspende por inactividad (hypridle respeta este permiso)
    Process {
        running: Privacy.screenSharing
        command: ["systemd-inhibit", "--what=idle", "--who=compartir-pantalla", "--why=Pantalla compartida", "sleep", "infinity"]
    }
}
