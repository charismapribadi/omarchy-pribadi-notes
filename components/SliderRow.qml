import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// A named setting on a slider. The value is written when the slider is let go
// of, not on every step of a drag, which would rewrite shell.json each time.
Column {
  id: root

  property string label: ""
  property real value: 0
  property real minimum: 0
  property real maximum: 1
  property real step: 1
  property bool integer: true
  // What to say for a value, as a function.
  property var describe: function(value) { return String(value) }

  signal committed(real value)

  spacing: Style.spacing.xxs

  Item {
    width: root.width
    height: name.implicitHeight

    Text {
      id: name
      anchors.left: parent.left
      textFormat: Text.PlainText
      text: root.label
      color: Commons.Color.popups.text
      font.family: Style.font.family
      font.pixelSize: Style.font.bodySmall
    }
    Text {
      anchors.right: parent.right
      textFormat: Text.PlainText
      text: root.describe(slider.liveValue)
      color: Qt.alpha(Commons.Color.popups.text, 0.6)
      font.family: Style.font.family
      font.pixelSize: Style.font.bodySmall
    }
  }

  PanelSlider {
    id: slider
    width: root.width
    value: root.value
    minimum: root.minimum
    maximum: root.maximum
    step: root.step
    integer: root.integer
    trackColor: Qt.alpha(Commons.Color.popups.text, 0.2)
    fillColor: Commons.Color.popups.text
    knobColor: Commons.Color.popups.text
    onReleased: function(value) { root.committed(value) }
  }
}
