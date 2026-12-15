import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "VerseModel.js" as VerseModel

// The verse in full, with arrows to look at other days.
KeyboardPanel {
  id: panel

  // The bar widget: today's date, translation, copy and close.
  required property var host

  property int dayOffset: 0
  property bool copied: false
  readonly property date shownDate: VerseModel.dateFor(host.today, dayOffset)
  readonly property var verse: VerseModel.verseFor(shownDate, host.translation)

  readonly property color foreground: Commons.Color.popups.text
  readonly property color dim: Util.alpha(foreground, 0.7)
  readonly property string family: bar ? bar.fontFamily : Style.font.family

  function step(days) { dayOffset += days }
  function copyVerse() {
    host.copy(verse)
    copied = true
  }

  onOpenChanged: if (open) { dayOffset = 0; copied = false }
  onVerseChanged: copied = false

  focusTarget: loadedContent
  contentWidth: fittedContentWidth(Style.space(380))
  contentHeight: fittedContentHeight(loadedContentHeight)

  content: PanelKeyCatcher {
    anchors.fill: parent
    implicitHeight: column.implicitHeight

    Timer {
      interval: 1500
      running: panel.copied
      onTriggered: panel.copied = false
    }

    onCloseRequested: panel.host.close()
    onTabRequested: function(direction) {
      if (panel.bar && typeof panel.bar.switchPanelFrom === "function") panel.bar.switchPanelFrom(panel.host, direction)
    }
    onMoveRequested: function(dx, dy) {
      if (dx !== 0) panel.step(dx)
      else scroller.contentY = Math.max(0, Math.min(scroller.contentHeight - scroller.height, scroller.contentY + dy * Style.space(40)))
    }
    onReturnRequested: panel.dayOffset = 0
    onTextKey: function(key) {
      if (key === "t") panel.dayOffset = 0
      else if (key === "c") panel.copyVerse()
      else if (key === "v") panel.host.switchTranslation()
    }

    Flickable {
      id: scroller
      anchors.fill: parent
      contentWidth: width
      contentHeight: column.implicitHeight
      clip: true
      boundsBehavior: Flickable.StopAtBounds
      interactive: contentHeight > height

      Column {
        id: column
        width: scroller.width
        spacing: Style.spacing.panelGap

        Item {
          width: parent.width
          height: Math.max(heading.implicitHeight, arrows.implicitHeight)

          Column {
            id: heading
            anchors.left: parent.left
            anchors.right: arrows.left
            anchors.rightMargin: Style.space(8)
            anchors.verticalCenter: parent.verticalCenter
            spacing: Style.space(2)

            Text {
              textFormat: Text.PlainText
              width: parent.width
              text: "Verse of the day"
              color: panel.foreground
              font.family: panel.family
              font.pixelSize: Style.font.title
              font.bold: true
              elide: Text.ElideRight
            }
            Text {
              textFormat: Text.PlainText
              width: parent.width
              text: panel.shownDate.toLocaleDateString(Qt.locale(Commons.I18n.formatLocale), "dddd, d MMMM yyyy")
              color: panel.dim
              font.family: panel.family
              font.pixelSize: Style.font.bodySmall
              elide: Text.ElideRight
            }
          }

          Row {
            id: arrows
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Style.space(4)

            PanelActionButton {
              visible: panel.dayOffset !== 0
              iconText: "\u{F00F6}" // md-calendar_today
              tooltipText: "Back to today"
              foreground: panel.foreground
              fontFamily: panel.family
              onClicked: panel.dayOffset = 0
            }
            PanelActionButton {
              iconText: "\u{F0141}" // md-chevron_left
              tooltipText: "Previous day"
              foreground: panel.foreground
              fontFamily: panel.family
              onClicked: panel.step(-1)
            }
            PanelActionButton {
              iconText: "\u{F0142}" // md-chevron_right
              tooltipText: "Next day"
              foreground: panel.foreground
              fontFamily: panel.family
              onClicked: panel.step(1)
            }
          }
        }

        Text {
          textFormat: Text.PlainText
          width: parent.width
          text: panel.verse.text
          color: panel.foreground
          font.family: panel.family
          font.pixelSize: Style.font.heading
          lineHeight: 1.35
          wrapMode: Text.Wrap
        }

        Column {
          width: parent.width
          spacing: Style.space(2)

          Text {
            textFormat: Text.PlainText
            width: parent.width
            text: panel.verse.reference
            color: Commons.Color.accent
            font.family: panel.family
            font.pixelSize: Style.font.subtitle
            font.bold: true
            wrapMode: Text.Wrap
          }
          Text {
            textFormat: Text.PlainText
            width: parent.width
            text: VerseModel.translationTitle(panel.host.translation)
              + (panel.verse.modernPsalm > 0 ? "\nPsalm " + panel.verse.modernPsalm + " in most modern Bibles" : "")
            color: panel.dim
            font.family: panel.family
            font.pixelSize: Style.font.caption
            wrapMode: Text.Wrap
          }
        }

        PanelSeparator { foreground: panel.foreground }

        Row {
          spacing: Style.spacing.controlGap

          Button {
            text: panel.copied ? "Copied" : "Copy"
            iconText: panel.copied ? "\u{F012C}" : "\u{F018F}" // md-check, md-content_copy
            foreground: panel.foreground
            fontFamily: panel.family
            onClicked: panel.copyVerse()
          }
          Button {
            text: "Read in " + VerseModel.otherTranslation(panel.host.translation)
            iconText: "\u{F00A2}" // md-book_cross
            foreground: panel.foreground
            fontFamily: panel.family
            onClicked: panel.host.switchTranslation()
          }
        }
      }
    }
  }
}
