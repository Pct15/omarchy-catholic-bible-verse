.pragma library
.import "VerseData.js" as Data

var douay = "Douay-Rheims"
var cpdv = "CPDV"

function translationName(value) {
  return String(value || "").toLowerCase() === "cpdv" ? cpdv : douay
}

function translationTitle(value) {
  return translationName(value) === cpdv
    ? "Catholic Public Domain Version" : "Douay-Rheims Bible, Challoner revision"
}

function otherTranslation(value) {
  return translationName(value) === cpdv ? douay : cpdv
}

// Local calendar day as a plain string, so a change of day is a simple compare.
function dayKey(date) {
  return date.getFullYear() + "-" + pad(date.getMonth() + 1) + "-" + pad(date.getDate())
}

// Built from calendar parts at noon, so a daylight saving change never skips
// or repeats a day.
function dateFor(key, offset) {
  var parts = String(key).split("-")
  return new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]) + offset, 12)
}

function pad(number) {
  return (number < 10 ? "0" : "") + number
}

// The same date always gives the same verse. The list has a row for every
// month and day, February 29 included.
function verseFor(date, translation) {
  var day = pad(date.getMonth() + 1) + "-" + pad(date.getDate())
  for (var i = 0; i < Data.verses.length; i++) {
    var row = Data.verses[i]
    if (row[0] !== day) continue
    return {
      reference: row[1],
      modernPsalm: row[2],
      text: translationName(translation) === cpdv ? row[4] : row[3]
    }
  }
  return { reference: "", modernPsalm: 0, text: "" }
}

function clipboardText(verse, translation) {
  return verse.text + "\n— " + verse.reference + " (" + translationName(translation) + ")"
}
