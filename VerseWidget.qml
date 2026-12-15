import QtQuick
import Quickshell
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "VerseModel.js" as VerseModel

// Today's verse from a Catholic Bible: the reference in the bar, the text in
// a popup. All text ships with the plugin, so it makes no network requests.
// It talks to the shell only through the `bar` facade it is given.
BarWidget {
  id: root
  moduleName: "io.github.pct15.catholic-bible-verse"

  // Installed plugins are only told about fullscreen windows if they ask.
  readonly property bool acceptsUnderFullscreen: true

  readonly property color barForeground: bar ? bar.barForeground : Commons.Color.foreground
  readonly property string barFont: bar ? bar.fontFamily : Style.font.family

  // ---- settings
  readonly property string translation: VerseModel.translationName(setting("translation", VerseModel.douay))
  readonly property bool showReference: setting("showReference", true) !== false

  // ---- verse
  property string today: VerseModel.dayKey(new Date())
  readonly property var todayVerse: VerseModel.verseFor(VerseModel.dateFor(today, 0), translation)

  function refresh() {
    var now = VerseModel.dayKey(new Date())
    if (now !== today) today = now
  }

  // Checked each minute rather than timed to midnight: a long timer stops
  // during suspend and would come due hours late.
  Timer {
    interval: 60000
    repeat: true
    running: !root.underFullscreen
    onTriggered: root.refresh()
  }
  onUnderFullscreenChanged: if (!underFullscreen) refresh()

  function copy(verse) {
    Quickshell.execDetached(["wl-copy", "--", VerseModel.clipboardText(verse, translation)])
  }

  function switchTranslation() {
    var entry = { id: root.moduleName }
    for (var key in root.settings) if (key !== "id") entry[key] = root.settings[key]
    entry.translation = VerseModel.otherTranslation(root.translation)
    // Applied here first so the text changes on the click; the saved value
    // then comes back through the bar.
    root.settings = entry
    if (root.bar && root.bar.shell && typeof root.bar.shell.updateEntryInline === "function")
      root.bar.shell.updateEntryInline(root.moduleName, entry)
  }

  // ---- popup. The bar needs open, close and opened on this item to route
  //      `omarchy-shell shell toggle <id>` to it.
  property bool opened: false
  property bool popoutSwitchClosing: false

  function open() {
    refresh()
    opened = true
  }
  function close() { opened = false }
  function toggle() { opened ? close() : open() }
  function closeForPopoutSwitch() {
    popoutSwitchClosing = true
    close()
    Qt.callLater(function() { root.popoutSwitchClosing = false })
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  BarIconButton {
    id: button
    width: root.vertical ? root.width : implicitWidth
    height: root.vertical ? implicitHeight : root.height
    // Held against the edge that stays put when the reference changes length.
    x: root.vertical || root.fixedEdge === "start" ? 0
      : root.fixedEdge === "end" ? root.width - width : (root.width - width) / 2
    y: !root.vertical || root.fixedEdge === "start" ? 0
      : root.fixedEdge === "end" ? root.height - height : (root.height - height) / 2
    bar: root.bar
    foreground: root.barForeground
    fontFamily: root.barFont
    text: "\u{F00A2}" // Nerd Font md-book_cross
    labelText: root.showReference && !root.vertical ? root.todayVerse.reference : ""
    slotSize: Style.bar.statusSlot
    tooltipText: root.opened ? "" : "Verse of the day: " + root.todayVerse.reference

    onPressed: function(mouseButton) {
      if (mouseButton === Qt.RightButton) root.switchTranslation()
      else if (mouseButton === Qt.MiddleButton) root.copy(root.todayVerse)
      else root.toggle()
    }
  }

  VersePopup {
    host: root
    anchorItem: button
    bar: root.bar
    owner: root
    open: root.opened
  }
}
