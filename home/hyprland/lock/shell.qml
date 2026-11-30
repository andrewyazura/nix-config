pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam

ShellRoot {
    id: root

    property string password: ""
    property bool checking: false
    property string failure: ""

    function submit() {
        if (password === "" || checking)
            return;
        failure = "";
        checking = true;
        if (!pam.start()) {
            checking = false;
            failure = "pam_start failed";
            password = "";
        }
    }

    PamContext {
        id: pam

        config: "quickshell-lock"

        onPamMessage: {
            if (responseRequired)
                respond(root.password);
            else if (messageIsError)
                root.failure = message;
        }

        onCompleted: result => {
            root.checking = false;
            if (result === PamResult.Success) {
                lock.locked = false;
                Qt.quit();
                return;
            }
            root.failure = root.failure || "Authentication failed";
            root.password = "";
        }

        onError: error => {
            root.checking = false;
            root.failure = PamError.toString(error);
            root.password = "";
        }
    }

    WlSessionLock {
        id: lock

        locked: true

        LockSurface {
            context: root
        }
    }
}
