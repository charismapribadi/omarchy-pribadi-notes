# Pribadi Notes

Markdown sticky notes for the [Omarchy](https://omarchy.org) bar: a board of notes over your dimmed desktop, in your own colors and font, with a command line to manage them.

*Pribadi* is the Indonesian word for "personal": these are your personal notes.

![The Pribadi Notes board](preview.png)

## Features

- **A board, not a popup**: notes float in the middle of the screen while the desktop behind is dimmed, and blurred where Hyprland blur is on.
- **Markdown**: headings, bold, italic, strikethrough, lists, task lists, quotes, code, tables, rules and web links. A note is shown rendered; click it to edit the source.
- **Checkboxes you can click**: tick a task without opening the note.
- **Search**: type to narrow the board to the notes that have every word.
- **Your style**: four color presets, a color of your own for any of the eight note colors, text color, font, text size, rounding, shadow and how see-through the board is.
- **Command line**: add, read, edit, append to and delete notes from a terminal or a script.
- Pin notes to the top, or make one span two columns.
- Notes are saved as you type. They are stored on your machine and nowhere else.
- Follows the Omarchy theme and language (English and Indonesian included).

## Requirements

- Omarchy with the Quickshell-based shell (developed and tested on 4.6)
- `jq` and `omarchy-shell`, both part of Omarchy, for the command line
- A Nerd Font for the icons, which Omarchy installs

The plugin makes no network requests.

## Performance

Nothing of the plugin runs on a timer while the board is closed. The board is built the first time you open it and kept for the next time, and a note's buttons are built when you first use them.

On an older computer, the part most worth turning down is the blur behind the board: set **Board background** to 100% on the Style sheet and no blur is asked for.

## Install

```bash
omarchy plugin add https://github.com/charismapribadi/omarchy-pribadi-notes --enable
```

Enabling it adds a note icon to the left side of the bar. To put it elsewhere, for example on the right:

```bash
omarchy bar put io.github.charismapribadi.pribadi-notes --section right
```

## Using the board

| Action | How |
| --- | --- |
| Open the board | Click the bar icon |
| Close it | `Esc`, the close button, or click an empty spot |
| New note | **New note**, `Ctrl+N`, or middle-click the bar icon |
| Search | `/` or `Ctrl+F` |
| Edit a note | Click its text, or select it and press `Enter` |
| Bold, italic, code while editing | `Ctrl+B`, `Ctrl+I`, `Ctrl+E`, or the note's buttons |
| Finish editing | `Esc`, or click elsewhere |
| Tick a task | Click its checkbox |
| Move between notes | Arrow keys or `h` `j` `k` `l` |
| Edit the selected note | `Enter` or `Ctrl+E` |
| Delete the selected note | `Delete` or `x`, twice |

Hover a note for its buttons: pin, color, wide or narrow, show the source and delete. While you edit, they change to bold, italic, checklist, bullet list and code.

Raw HTML and images in a note are not rendered: they stay as the text you typed. Only `http` and `https` links open, and only when clicked.

A note holds up to 20,000 characters, and the board up to 500 notes.

### Opening it with a key binding

Add a binding to `~/.config/hypr/bindings.lua`, using a shortcut that is free on your system:

```lua
o.bind("SUPER + ALT + N", "Pribadi Notes", "omarchy-shell shell toggle io.github.charismapribadi.pribadi-notes")
```

## Command line

The command ships inside the plugin. To put it on your `PATH`, open the board, press the style button, and under **Command line** press **Add to PATH**. This creates one link, `~/.local/bin/omarchy-pribadi-notes`, and never replaces a file that is already there.

The same from a terminal:

```bash
~/.config/omarchy/plugins/io.github.charismapribadi.pribadi-notes/bin/omarchy-pribadi-notes link
```

### Commands

```text
omarchy-pribadi-notes list [--json]               Every note: id, color and first line
omarchy-pribadi-notes show <id> [--json]          One note's Markdown
omarchy-pribadi-notes add [text] [options]        A new note; text may come from a pipe
omarchy-pribadi-notes set <id> [text] [options]   Change a note
omarchy-pribadi-notes append <id> <text>          Add lines to the end of a note
omarchy-pribadi-notes edit <id>                   Edit a note in $VISUAL or $EDITOR
omarchy-pribadi-notes pin <id> | unpin <id>       Keep a note at the top, or let it go
omarchy-pribadi-notes rm <id>...                  Delete notes
omarchy-pribadi-notes open [id] | close | toggle  Control the board
omarchy-pribadi-notes status                      Whether the plugin is running
omarchy-pribadi-notes link | unlink | link-status
```

Options of `add` and `set`:

| Option | Meaning |
| --- | --- |
| `-c`, `--color <name>` | `yellow`, `pink`, `blue`, `green`, `orange`, `purple`, `gray`, `charcoal` |
| `-p`, `--pin` / `--unpin` | Pin to the top, or not |
| `-w`, `--wide` / `--narrow` | Span two columns, or one |
| `-o`, `--open` | Bring the note up on the board |
| `-` | Read the text from standard input |

An id can be shortened to any start of it that only one note has. `list` gives the first line of each note; `show` gives the whole text.

### Examples

```bash
omarchy-pribadi-notes add "Buy milk" --color pink
git log --oneline -5 | omarchy-pribadi-notes add --pin
id=$(omarchy-pribadi-notes add "# Today")
omarchy-pribadi-notes append "$id" "- [ ] Call the bank"
omarchy-pribadi-notes list --json | jq -r '.[] | select(.pinned) | .id'
omarchy-pribadi-notes show "$id" > today.md
```

The command talks to the running shell, so the shell must be up and the plugin enabled.

## Style settings

Press the style button on the board. Changes apply at once and are saved with the widget's entry in `~/.config/omarchy/shell.json`.

| Setting | Key | Default |
| --- | --- | --- |
| Color preset: `pastel`, `paper`, `vivid`, `dusk` | `palette` | `pastel` |
| Your own paper and text colors | `colors` | `{}` |
| Color of new notes; `auto` takes the colors in turn | `defaultColor` | `auto` |
| One color for every note | `singleColor` | `false` |
| Font; empty is a sans-serif font of your system | `fontFamily` | `""` |
| Text size, 10 to 28; 0 is the default size | `fontSize` | `0` |
| Render Markdown | `markdown` | `true` |
| Corner rounding, 0 to 24; -1 follows the theme | `cornerRadius` | `14` |
| Shadow, 0 to 0.6 | `shadow` | `0.18` |
| How solid the board's background is, 0.2 to 1 | `backdrop` | `0.72` |

To change one by hand, add it to the entry:

```json
{ "id": "io.github.charismapribadi.pribadi-notes", "palette": "dusk", "fontSize": 14 }
```

Code in a rendered note keeps the system monospace font.

## Your data

Notes are in `$XDG_DATA_HOME/omarchy-pribadi-notes/notes.json`, which is `~/.local/share/omarchy-pribadi-notes/notes.json` unless you changed it. The folder is readable by your user only (`0700`) and the file too (`0600`). They are not encrypted, and any program running as your user can read and change notes, either from the file or through the shell's IPC, so do not keep passwords in them.

If the file cannot be read as notes, or is not safely yours, the board says why and leaves it untouched.

## Update and remove

```bash
omarchy plugin update io.github.charismapribadi.pribadi-notes
```

Before removing, take the command off your `PATH` if you added it:

```bash
omarchy-pribadi-notes unlink
omarchy plugin remove io.github.charismapribadi.pribadi-notes
```

Your notes stay where they are. Delete `~/.local/share/omarchy-pribadi-notes/` to remove them too.

## Development

Link a checkout into the plugin folder, then enable it:

```bash
ln -s "$PWD" ~/.config/omarchy/plugins/io.github.charismapribadi.pribadi-notes
omarchy-shell shell rescanPlugins
omarchy plugin enable io.github.charismapribadi.pribadi-notes
```

Checks:

```bash
node --test tests/*.test.mjs     # logic and command line (needs Node.js and jq)
omarchy plugin validate .
dev/preview.sh board             # render the board to an image, off screen
dev/preview.sh edit              # check that editing a note keeps its text
```

`dev/preview.sh --help` lists every scene. Pure logic lives in `lib/` and shared QML in `components/`. `scripts/prepare-storage.sh` makes the notes folder private before first use, and `Store.qml` is the only thing that saves notes.

## License

[MIT](LICENSE)
