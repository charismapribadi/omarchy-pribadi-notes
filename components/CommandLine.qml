import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../lib/Glyphs.mjs" as Glyphs

// Puts the plugin's command on the PATH, or takes it off. The work is the
// command's own link, unlink and link-status, so the button and the terminal
// cannot disagree about what is safe to touch.
Column {
  id: root

  required property var strings

  readonly property string name: "omarchy-pribadi-notes"
  readonly property string script: decodeURIComponent(
    String(Qt.resolvedUrl("../bin/omarchy-pribadi-notes")).replace(/^(file|qs):\/\//, ""))

  // "linked", "unlinked", "stale" or "conflict"; "" until known.
  property string linkState: ""
  property string folder: "~/.local/bin"
  property bool onPath: true
  property string failure: ""
  readonly property bool busy: action.running

  function refresh() {
    status.running = true
  }

  function run(command) {
    failure = ""
    action.command = ["bash", script, command]
    action.running = true
  }

  function described() {
    if (linkState === "") return strings.t("style.cli.busy")
    if (linkState === "conflict") return strings.t("style.cli.conflict").arg(name).arg(folder)
    if (linkState === "stale") return strings.t("style.cli.stale").arg(name)
    if (linkState === "unlinked") return strings.t("style.cli.unlinked").arg(name)
    return onPath ? strings.t("style.cli.linked").arg(name) : strings.t("style.cli.notOnPath").arg(folder)
  }

  Component.onCompleted: refresh()

  spacing: Style.spacing.md

  Process {
    id: status
    command: ["bash", root.script, "link-status", "--json"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          var data = JSON.parse(text)
          root.linkState = String(data.state)
          root.folder = String(data.link).replace(/\/[^\/]*$/, "")
          root.onPath = data.onPath === true
        } catch (error) {
          root.linkState = ""
        }
      }
    }
  }

  Process {
    id: action
    stderr: StdioCollector { id: complaint }
    onExited: function(exitCode) {
      if (exitCode !== 0) root.failure = complaint.text.trim()
      root.refresh()
    }
  }

  Text {
    width: root.width
    textFormat: Text.PlainText
    wrapMode: Text.WordWrap
    text: root.strings.t("style.commandLine.description").arg(root.name)
    color: Qt.alpha(Commons.Color.popups.text, 0.6)
    font.family: Style.font.family
    font.pixelSize: Style.font.caption
  }

  Text {
    width: root.width
    textFormat: Text.PlainText
    wrapMode: Text.WordWrap
    text: root.described()
    color: Commons.Color.popups.text
    font.family: Style.font.family
    font.pixelSize: Style.font.bodySmall
  }

  Row {
    spacing: Style.spacing.md

    Button {
      visible: root.linkState === "unlinked" || root.linkState === "stale"
      bordered: true
      foreground: Commons.Color.popups.text
      iconText: Glyphs.LINK
      text: root.strings.t(root.linkState === "stale" ? "style.cli.relink" : "style.cli.link")
      onClicked: if (!root.busy) root.run("link")
    }
    Button {
      visible: root.linkState === "linked" || root.linkState === "stale"
      bordered: true
      foreground: Commons.Color.popups.text
      iconText: Glyphs.UNLINK
      text: root.strings.t("style.cli.unlink")
      onClicked: if (!root.busy) root.run("unlink")
    }
  }

  Text {
    visible: root.linkState === "unlinked"
    width: root.width
    textFormat: Text.PlainText
    wrapMode: Text.WordWrap
    text: root.strings.t("style.cli.detail").arg(root.name).arg(root.folder)
    color: Qt.alpha(Commons.Color.popups.text, 0.6)
    font.family: Style.font.family
    font.pixelSize: Style.font.caption
  }

  Text {
    visible: root.failure !== ""
    width: root.width
    textFormat: Text.PlainText
    wrapMode: Text.Wrap
    text: root.strings.t("style.cli.failed").arg(root.failure)
    color: Commons.Color.urgent
    font.family: Style.font.family
    font.pixelSize: Style.font.caption
  }
}
