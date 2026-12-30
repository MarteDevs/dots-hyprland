pragma Singleton
import qs
import qs.modules.common
import QtQuick
import Quickshell
import Quickshell.Io

/**
 * Keeps the system from locking, turning the screen off or suspending on idle, and from suspending on lid close.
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

    // Blocks lid suspend. hypridle.conf looks for this lock by its name to skip idle suspend.
    // Manual lock, manual suspend and critical battery suspend keep working.
    Process {
        running: root.inhibit
        command: ["systemd-inhibit", "--what=handle-lid-switch", "--who=mantener-activo", "--why=Mantener el sistema activo", "sleep", "infinity"]
    }

    // Activo o compartiendo la pantalla no se bloquea, apaga ni suspende por inactividad (hypridle respeta este permiso).
    // Si se bloquea a mano, «Mantener activo» deja que la pantalla se apague
    Process {
        running: Privacy.screenSharing || (root.inhibit && !GlobalStates.screenLocked)
        command: ["systemd-inhibit", "--what=idle", "--who=sin-inactividad", "--why=Mantener activo o pantalla compartida", "sleep", "infinity"]
    }
}
