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
- **Command line**: add, read, search, edit, append to and delete notes from a terminal or a script.
- **Agent skill**: ask a coding agent to put something in your notes, and it knows how.
- **Keyboard shortcut**: open and close the board with `SUPER + ALT + N`, listed with your other bindings under `SUPER + K`.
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
| New note | **New note**, or middle-click the bar icon |
| Edit a note | Click its text |
| Finish editing | `Esc`, or click elsewhere |
| Tick a task | Click its checkbox |
| See the key bindings | The **?** button |

## Key bindings

Press the prefix, `CTRL + SPACE`, release it, then press one key, as in Herdr or tmux. A strip under the board shows the main choices while it waits. The prefix works while you are writing too, so a note can be pinned or recolored without leaving it. "The note" is the one being written, or the one selected on the board.

| After the prefix | Does |
| --- | --- |
| `c` | New note |
| `/` | Search |
| `e` | Edit the note, or finish |
| `p` | Pin or unpin it |
| `z` | Wide or narrow |
| `m` | Show its source or the rendered note |
| `1` … `8` | Color: yellow, pink, blue, green, orange, purple, gray, charcoal |
| `x` | Delete it; press `x` again to confirm |
| `s` | Settings |
| `?` | Cheatsheet |
| `q` | Close the board |
| `Esc` | Cancel |

Without the prefix:

| On the board | Does |
| --- | --- |
| Arrow keys or `h` `j` `k` `l` | Select a note |
| `Enter` | Edit it |
| `/` or `Ctrl+F` | Search |
| `Ctrl+N` | New note |
| `Delete` or `x`, twice | Delete it |
| `?` | Cheatsheet |
| `Esc` | Back, or close |

While writing: `Ctrl+B` bold, `Ctrl+I` italic, `Ctrl+E` or `Esc` finish.

To change the prefix, add `prefix` to the widget's entry in `~/.config/omarchy/shell.json`. It needs `ctrl` or `alt`, with a letter, a digit or `space`:

```json
{ "id": "io.github.charismapribadi.pribadi-notes", "prefix": "ctrl+b" }
```

The prefix takes the place of whatever that combination did while writing: with `ctrl+b`, bold is left to its button.

Hover a note for its buttons: pin, color, wide or narrow, show the source and delete. While you edit, they change to bold, italic, checklist, bullet list and code.

Raw HTML and images in a note are not rendered: they stay as the text you typed. Only `http` and `https` links open, and only when clicked.

A note holds up to 20,000 characters, and the board up to 500 notes.

## Integrations

Three optional extras. Nothing is installed until you ask: open the board, press the style button and, under **Integrations**, press **Set up all** or **Install** on the ones you want.

| Extra | What it changes |
| --- | --- |
| Command line | Creates one link, `~/.local/bin/omarchy-pribadi-notes` |
| Agent skill | Creates a link named `pribadi-notes` in `~/.agents/skills`, and in the `skills` folder of Claude Code, Codex and Pi if you have them |
| Keyboard shortcut | Adds three marked lines to `~/.config/hypr/bindings.lua`, after copying it to `bindings.lua.pribadi-notes.bak` |

The same from a terminal, for all three or only those you name (`cli`, `skill`, `keybinding`):

```bash
notes=~/.config/omarchy/plugins/io.github.charismapribadi.pribadi-notes/bin/omarchy-pribadi-notes
$notes setup
$notes setup-status
$notes unsetup keybinding
```

A file, skill or shortcut that is already there and was not made by this plugin is never replaced. **Remove** and `unsetup` take out only what setup put in.

### Keyboard shortcut

The shortcut is `SUPER + ALT + N`. If something else uses it, nothing is changed; add a binding with a free shortcut to `~/.config/hypr/bindings.lua` yourself:

```lua
o.bind("SUPER + SHIFT + M", "Pribadi Notes", "omarchy-shell shell toggle io.github.charismapribadi.pribadi-notes")
```

### Agent skill

With the skill installed, ask your agent in your own words:

- "Put the decisions from this transcript in Pribadi Notes."
- "Make a sticky note with the steps we just agreed on."
- "What is on my notes board about the release?"

The skill tells the agent to keep notes short, to use the command rather than the notes file, and to ask before deleting. It is a set of instructions, not a restriction: an agent that can run commands as you can read and change every note. If your agent does not see the skill, start a new session.

## Command line

The command ships inside the plugin; [Integrations](#integrations) puts it on your `PATH`.

### Commands

```text
omarchy-pribadi-notes list [--json]               Every note: id, color and first line
omarchy-pribadi-notes search <words> [--json]     The notes that hold every one of the words
omarchy-pribadi-notes show <id> [--json]          One note's Markdown
omarchy-pribadi-notes add [text] [options]        A new note; text may come from a pipe
omarchy-pribadi-notes set <id> [text] [options]   Change a note
omarchy-pribadi-notes append <id> <text>          Add lines to the end of a note
omarchy-pribadi-notes edit <id>                   Edit a note in $VISUAL or $EDITOR
omarchy-pribadi-notes pin <id> | unpin <id>       Keep a note at the top, or let it go
omarchy-pribadi-notes rm <id>...                  Delete notes
omarchy-pribadi-notes open [id] | close | toggle  Control the board
omarchy-pribadi-notes status                      Whether the plugin is running
omarchy-pribadi-notes setup | unsetup [name]...   Add or remove the integrations
omarchy-pribadi-notes setup-status [--json]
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

Press the style button on the board; the sliders change only when clicked or dragged, never by scrolling. Changes apply at once and are saved with the widget's entry in `~/.config/omarchy/shell.json`.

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
| Prefix of the [key bindings](#key-bindings); not on the Style view | `prefix` | `ctrl+space` |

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

Removing the plugin does not undo the [integrations](#integrations), so take them out first:

```bash
~/.config/omarchy/plugins/io.github.charismapribadi.pribadi-notes/bin/omarchy-pribadi-notes unsetup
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
dev/preview.sh keys              # check the key bindings and the sliders
```

`dev/preview.sh --help` lists every scene. Pure logic lives in `lib/`, shared QML in `components/` and the agent skill in `skills/`. `scripts/integrations.sh` installs and removes the optional extras. `scripts/prepare-storage.sh` makes the notes folder private before first use, and `Store.qml` is the only thing that saves notes.

## License

[MIT](LICENSE)
