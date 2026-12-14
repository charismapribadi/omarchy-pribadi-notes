import QtQuick
import qs.Commons

// Compatibility drop-in for qs.Ui WheelScroll (added in Omarchy 4.6.0) so the
// plugin also runs on Omarchy 4.5.x with the exact same flickable/stepHeight API.
WheelHandler {
  id: root

  required property Flickable flickable
  property real stepHeight: Style.space(48)

  acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

  onWheel: function(event) {
    if (!root.flickable) return
    var dy = event.pixelDelta.y !== 0
      ? event.pixelDelta.y
      : (event.angleDelta.y / 120) * root.stepHeight
    var maxY = Math.max(0, root.flickable.contentHeight - root.flickable.height)
    root.flickable.contentY = Math.max(0, Math.min(maxY, root.flickable.contentY - dy))
    event.accepted = true
  }
}
