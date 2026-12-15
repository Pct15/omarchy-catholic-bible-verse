# Catholic Bible Verse Everyday

A new verse every day in the [Omarchy](https://omarchy.org) bar, from a Catholic Bible. Click the reference to read the verse.

![The verse popup under the bar](preview.png)

- One verse for every day of the year, February 29 included. The same date always shows the same verse.
- Verses come from the whole Catholic canon, including Tobit, Judith, Wisdom, Sirach, Baruch and 2 Maccabees.
- Many fixed feasts have a matching verse, such as Luke 1:28 on December 8 and John 1:14 on Christmas Day. Feasts that move, such as Easter, do not.
- Two translations are built in: Douay-Rheims (Challoner revision) and the modern-English Catholic Public Domain Version (CPDV).
- It works offline. The plugin makes no network requests.

## Install

Requires Omarchy 4.6 or later.

```bash
omarchy plugin add https://github.com/Pct15/omarchy-catholic-bible-verse.git
omarchy plugin enable io.github.pct15.catholic-bible-verse
```

To install by hand, copy this folder to `~/.config/omarchy/plugins/io.github.pct15.catholic-bible-verse/`, then run:

```bash
omarchy-shell shell rescanPlugins
omarchy plugin enable io.github.pct15.catholic-bible-verse
```

## Usage

| In the bar | Action |
|---|---|
| Left click | Open or close the verse |
| Middle click | Copy today's verse |
| Right click | Switch translation |

| In the popup | Action |
|---|---|
| Left / Right | Previous or next day |
| T or Enter | Back to today |
| C | Copy the verse |
| V | Switch translation |
| Esc | Close |

To open it from a shortcut or script:

```bash
omarchy-shell shell toggle io.github.pct15.catholic-bible-verse '{}'
```

## Settings

| Setting | Default | What it does |
|---|---|---|
| `translation` | `"Douay-Rheims"` | `"Douay-Rheims"` or `"CPDV"` |
| `showReference` | `true` | Shows the reference beside the icon. Vertical bars always show the icon alone. |

```bash
omarchy bar set io.github.pct15.catholic-bible-verse translation CPDV
```

## Dependencies

`wl-copy` from `wl-clipboard`, used only to copy a verse. Omarchy includes it.

## Remove

```bash
omarchy plugin disable io.github.pct15.catholic-bible-verse
omarchy plugin remove io.github.pct15.catholic-bible-verse
```

## About the texts

Both translations are in the public domain. The text comes from the [scrollmapper Bible databases](https://github.com/scrollmapper/bible_databases).

- **Douay-Rheims Bible, Challoner revision** (1749–1752), the traditional English Catholic Bible and the default here.
- **Catholic Public Domain Version** (2009), an independent translation from the Latin Vulgate by Ronald L. Conte Jr.

Both follow the Vulgate's numbering, so some references differ from newer Bibles. Most Psalms are one number lower: "The Lord is my shepherd" is Psalm 22 here and Psalm 23 elsewhere, and the popup notes the modern number.

Verses were lightly edited to stand alone: psalm titles were left out, quotation marks and end punctuation were completed, and a few typing errors in the source data were corrected.

The NABRE and RSV-CE are not included because they are under copyright.

## License

The code is [MIT](LICENSE). The Bible texts are in the public domain.
