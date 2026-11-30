import QtQuick
import QtQuick.Effects
import qs.data

// soft light behind its parent, the shells version of the window shadows in sway;
// the window needs Theme.glowPad of free space around the parent for it to show
RectangularShadow {
    anchors.fill: parent
    z: -1
    radius: Theme.radius
    blur: Theme.glowBlur
    color: Theme.glow
}
