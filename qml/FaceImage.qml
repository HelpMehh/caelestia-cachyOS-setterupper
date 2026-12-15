// Added by caelestia-setup (not part of Caelestia). Installed into the shell's
// components/ folder by patches/patch_shell.py, and used in place of Visual
// for the profile picture (~/.face) on the lock screen and the dashboard.
// Needs caelestia-shell 2.6 or newer, which brought Visual.
//
// Visual shows only the first frame of a GIF or WebP. So an animated one
// plays through AnimatedImage instead, at its own size: AnimatedImage can
// only shrink to an exact size, which squashes pictures that aren't square.
// Everything else (still pictures, a missing file) goes to Visual as before,
// which shrinks pictures to the size shown. A quick look at the file at 8x8
// pixels tells which of the two it is.

import QtQuick
import Caelestia.Config
import Caelestia.Multimedia

Item {
    id: root

    property string source
    // Same meaning as Visual.ready, which the shell's code checks.
    readonly property bool ready: !picture.item ? false : animated ? picture.item.status === Image.Ready : picture.item.ready

    property bool checked: false
    property bool animated: false

    // Counts the frames, then lets go of the file.
    AnimatedImage {
        id: probe

        visible: false
        source: root.source
        sourceSize: Qt.size(8, 8)
        asynchronous: true
        cache: false
        playing: false
        onStatusChanged: {
            if (status === Image.Ready || status === Image.Error) {
                root.animated = status === Image.Ready && frameCount > 1;
                root.checked = true;
                source = "";
            }
        }
    }

    Loader {
        id: picture

        anchors.fill: parent
        active: root.checked
        sourceComponent: root.animated ? animatedPicture : stillPicture
    }

    Component {
        id: stillPicture

        Visual {
            source: root.source
        }
    }

    Component {
        id: animatedPicture

        AnimatedImage {
            source: root.source
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
            // Pause while the dashboard is closed.
            playing: visible
            // Fade in like Visual does.
            opacity: status === Image.Ready ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: Tokens.anim.durations.expressiveDefaultEffects
                    easing: Tokens.anim.expressiveDefaultEffects
                }
            }
        }
    }
}
