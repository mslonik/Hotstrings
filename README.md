# Hotstrings

**A text expander for Microsoft Windows: you type a short abbreviation, *Hotstrings* writes the long text.** It works in all your programs: e-mail, web browser, Word, chat, code editor.

| You type | You get |
| :--- | :--- |
| `api/` | Application Programming Interface |
| `fyi/` | for your information |
| `FYI/` | FOR YOUR INFORMATION |
| `br/` | a menu: 1. Best regards, 2. Kind regards, 3. Yours sincerely, |
| `d/` | 2026-12-29 (always the current date) |

The first three examples come from free libraries with over 10 000 ready definitions. The last two show what you can define yourself.

![Main window](docs/pictures/main.png)

**Contents:**
[What is a text expander?](#what-is-a-text-expander) ·
[How hotstrings work](#how-hotstrings-work) ·
[Requirements](#requirements) ·
[Installation](#installation-step-by-step) ·
[Your first definition](#your-first-definition) ·
[Options](#triggerstring-options) ·
[Output functions](#output-functions) ·
[Special content](#special-content-of-hotstrings) ·
[Shortcuts](#keyboard-shortcuts-and-commands) ·
[Excluded programs](#excluded-programs) ·
[Libraries](#libraries-and-database) ·
[Layers](#layers-and-inputhookmanager) ·
[User interface](#user-interface) ·
[Files, update, uninstallation](#files-update-uninstallation) ·
[Problems](#if-something-does-not-work) ·
[Executable](#how-to-make-executable-out-of-the-script) ·
[For developers](#for-developers) ·
[Version 1](#version-1) ·
[Contact](#license-and-contact)

<br />

# What is a text expander?

A text expander watches what you type. If it recognizes one of your abbreviations, it erases it and writes the full text instead. You do not have to press any special key, open a window or use the mouse.

What people use it for:

- phrases which are repeated every day: greetings, signatures, addresses, answers to customers,
- names and terms which are long or easy to misspell,
- correction of typing mistakes: `teh` → `the`,
- characters which are not on the keyboard: `→`, `°`, `≥`, letters of other languages, emoji: `elephant/` → 🐘,
- your own data: `fs@` → `firstname.secondname@example.com`,
- pieces of code, HTML and Markdown,
- current date and time,
- starting of programs.

**Your typing stays on your computer.** Each text expander has to see the keys which you press, and so does *Hotstrings*. It does not send them anywhere and by default it does not write them to any file (a log of triggered hotstrings can be switched on in the menu *Application*). It connects to the Internet only if you download libraries or check for a new version. The whole source code is in this repository.

<br />

# How hotstrings work

Words used in this application:

| Word | Meaning | Example |
| :--- | :--- | :--- |
| Triggerstring | The abbreviation which you type. | `btw` |
| Hotstring | The text which replaces it. | `by the way` |
| EndChar | The character which ends a word. | space, `.`, `,`, *Enter* |
| Definition | Triggerstring, options, output function, hotstring and comment. | |
| Library | File with definitions on one subject. It can be switched on and off. | *Finance.csv* |

What happens when you type `btw,` (definition without any options):

1. You type `b`, `t`, `w`. A small window with triggerstring tips shows which triggerstrings begin with these letters.
2. You type `,`. It is an EndChar, so the word is finished and *Hotstrings* recognizes the triggerstring `btw`.
3. `btw` is erased and `by the way,` is written. The EndChar is kept.
4. You did not want it? Press *Win + Z* to undo.

Three rules apply if you do not choose any options:

- **The triggerstring has to be a separate word.** `btw` inside of `xbtw` is not replaced.
- **It has to be followed by an EndChar.**
- **The size of letters is adjusted:** `btw` → *by the way*, `Btw` → *By the way*, `BTW` → *BY THE WAY*.

Each of these rules can be changed with [options](#triggerstring-options).

**Why so many triggerstrings end with `/`.** Nobody writes `api/` by accident, so with the option *Immediate Execute (\*)* the text appears as soon as you press `/`, and the ordinary word `api` stays as it is. That is why `/` is not an EndChar by default. The set of EndChars can be changed in the menu *Configuration*.

<details>
<summary>What happens inside of the computer?</summary>

```
 keyboard --1--> Windows --2--> Hotstrings: is there a triggerstring?
                    |                |
                    |                3  yes: erase btw, write "by the way"
                    |                |
                    +-------4--------+--> your program, e.g. Word --5--> screen
```

1. You press a key.
2. *Hotstrings* gets the same key as your program and adds it to the text which you have typed recently.
3. If the end of this text is a triggerstring and its [options](#triggerstring-options) are fulfilled, *Hotstrings* "presses" *Backspace* as many times as necessary and "types" the hotstring.
4. Your program receives it in the same way as from the keyboard. That is why it works in any program.
5. The program displays the text.

</details>

---

<details>
<summary>When does the application forget what I typed?</summary>

The recognition starts from the beginning after:

- an arrow, *Home*, *End*, *PgUp* or *PgDn*: the cursor is in another place now,
- any click of the mouse,
- going to another window,
- *Ctrl* with another key, e.g. *Ctrl + V*.

So if you correct something in the middle of a word, the triggerstring is not recognized. Type it again from its first character.

</details>

---

<details>
<summary>EndChars: which characters end a word?</summary>

EndChars have two functions: they show where a triggerstring begins (directly after an EndChar) and where it ends. By default:

`space` `Tab` `Enter` `.` `,` `:` `;` `!` `?` `'` `"` `-` `_` `(` `)` `[` `]` `{` `}` `\`

Only `/` is switched off. Each of them can be switched in the menu *Configuration* → *Toggle trigger characters (↓ or EndChars)*.

</details>

---

<details>
<summary>Triggerstrings which begin in the same way</summary>

After a replacement the recognition starts from the beginning. So if both definitions have the option *Immediate Execute (\*)*, the longer triggerstring can never be reached:

| Option | Triggerstring | Hotstring | |
| :---: | :--- | :--- | :--- |
| `*` | `btw` | by the way | |
| `*` | `btw2` | back to work | **never**: `btw` was already replaced |

Solutions:

| | Definitions | Comment |
| :--- | :--- | :--- |
| Different last character | `btw1` → by the way, `btw2` → back to work, both `*` | You have to remember which number is which. |
| Menu | `btw/` → by the way ¦ back to work, `*`, output function *MSI* | One triggerstring, you choose the text. |
| **Short and full form (recommended)** | `api` without options → API, `api/` with `*` → Application Programming Interface | `api` and a space gives the abbreviation in capital letters, `api/` its full text. |

The last one is used in the public libraries: *Something (api/)* → *Something (Application Programming Interface)*.

</details>

---

<details>
<summary>What is different from hotstrings written directly in AutoHotkey?</summary>

*Hotstrings* is written in the language [AutoHotkey](https://www.autohotkey.com/), which has hotstrings built in. The application adds:

- windows for adding, searching, moving and testing of definitions, so you do not have to write code,
- libraries with thousands of ready definitions,
- menus: one triggerstring, up to 7 texts to choose from,
- triggerstring tips while you are typing and undo of the last replacement,
- option *Capitalize each word (C2)*,
- warnings if the same triggerstring already exists in other libraries,
- import from and export to AutoHotkey scripts.

</details>

---

<details>
<summary>Limitations</summary>

- In programs which are run as administrator hotstrings work only if *Hotstrings* is run as administrator too. This is a rule of Windows.
- Some games and remote desktops read the keyboard in their own way and do not accept replaced text.
- Do not use two text expanders at the same time, also not two copies of *Hotstrings*: texts would be replaced twice.
- Triggerstrings work in password fields as well. If your password contains one, suspend hotstrings for a while: type `hssuspend/` in another program first, and once more afterwards. Or [exclude](#excluded-programs) the program or the page for good.

</details>

<br />

# Requirements

| | |
| :--- | :--- |
| System | Microsoft Windows 10 or newer. Tested on Windows 10 (64-bit). |
| AutoHotkey | [Version 2.0](https://www.autohotkey.com/) or newer, free of charge. Tested with 2.0.22 and 2.0.35. The older AutoHotkey 1.1 may stay on your computer, both versions can be used side by side. |
| Disk | About 1 MB, with all public libraries about 6 MB. |
| Memory | About 30 MB, with all public libraries (over 10 000 definitions) about 65 MB. |
| Administrator rights | Not necessary for *Hotstrings*. |
| Internet | Only to download the application, libraries and new versions. |

Nothing else has to be installed. The database engine (SQLite) is a part of Windows.

<br />

# Installation, step by step

The whole installation takes a few minutes. There is no installer: you download a folder and run one file.

## 1. Install AutoHotkey 2

1. Open [www.autohotkey.com](https://www.autohotkey.com/), press *Download* and choose version 2.0.
2. Run the downloaded file and press *Install*.

## 2. Download Hotstrings

1. [Download the .zip file](https://github.com/mslonik/Hotstrings/archive/HEAD.zip) (less than 1 MB). It is the same file as from the green button *Code* → *Download ZIP* at the top of this page.
2. Unpack it to a folder where it can stay, e.g. `C:\Users\<your name>\Hotstrings`. Do not run it directly from the .zip file.

> Avoid folders *Documents* and *Desktop* if the Windows function *Controlled folder access* is switched on. It can block writing of settings there, see [If something does not work](#if-something-does-not-work).

## 3. Run it for the first time

Open the folder *v2* and double-click *HotstringsV2.ahk*. The application asks once where to keep its files, and creates them:

| Message | What to answer |
| :--- | :--- |
| *This is the first start of the application. Where would you like to keep its files…?* | **1**: in your user profile (`C:\Users\<your name>\AppData\Local\HotstringsV2`), recommended. **2**: next to the script, e.g. if you run it from a pendrive. |
| *The files of the application have been created in this folder…* | *OK*. Libraries are downloaded in the next step. |

Then the window *Introduction* appears. Close it with *OK*. The icon of *Hotstrings* (a flame) next to the clock shows that the application is running. (With the keyboard: *Win + B*, then arrows and *Enter*.) From now on all definitions work in all programs, and you do not need the main window for that.

## 4. Download libraries

1. Press *Win + Ctrl + H* to open the main window.
2. Choose the menu *Libraries* → *Download public libraries*. 57 files are downloaded, it takes several seconds.
3. Answer *Yes* to the question about loading them. A list of loaded libraries appears.

You do not need all of them. *Libraries* → *Enable/disable libraries* switches off the ones which you do not want, for example those for languages which you do not use.

## 5. Check if it works

Open Notepad and type `api/`. You should see *Application Programming Interface*.

## 6. Start it together with Windows (optional)

Choose the menu *Application* → *Add to Autostart* → *Default mode*.

After the next start *Hotstrings* does not ask any questions.

<details>
<summary>Silent mode</summary>

In silent mode the definitions work as usual, but the main window and its shortcut are not available, so nobody can change anything by accident. It is useful for example if you prepare libraries for other people. Three ways to start it:

- menu *Application* → *Reload* → *Reload in silent mode*,
- menu *Application* → *Add to Autostart* → *Silent mode*,
- with the parameter `l` (small letter L): `HotstringsV2.ahk l`.

To leave it, click the icon next to the clock with the right mouse button and choose *Reload in default mode*.

</details>

---

<details>
<summary>Order of programs in Autostart</summary>

Press *Win + R* and type `shell:startup`. Windows usually starts the files from this folder in alphabetical order, so you can change the order with numbers at the beginning of their names, e.g. *1_HotstringsV2_DM*.

</details>

<br />

# Your first definition

1. Press *Win + Ctrl + H* to open the main window.
2. *Enter triggerstring*: `br/`
3. Select the option *Immediate Execute (\*)*.
4. *Enter hotstring*: `Best regards,{Enter}John`
5. *Select hotstring library*: choose the library for this definition. To make your own one, use the menu *Libraries* → *Add new library file*.
6. Press *F9*. The definition is saved and works at once in all programs.
7. Press *F6* to go to the *Sandbox* and try it there: type `br/`.

To change a definition, click on it in the table, correct it on the left side and press *F9* again. *F8* or *Del* deletes it.

The sign ⓘ next to each field displays a detailed description. Click it once more to hide it.

<details>
<summary>Advice</summary>

- The shorter the triggerstring, the better. It can have up to 40 characters.
- Press *F3* before you add a definition: maybe it already exists. If the same triggerstring is in another library, *Hotstrings* asks what to do.
- The comment is optional. It is a good place for the source of the text, e.g. a link to Wikipedia.
- For characters like 🐘 write the character in the hotstring and its code in the comment (`U+1F418`), or the other way round. Then you can always check which one it is.

</details>

<br />

# Triggerstring options

They decide when a triggerstring is recognized and what happens with it. Letters in brackets are the same as in [AutoHotkey](https://www.autohotkey.com/docs/v2/Hotstrings.htm#Options). They are displayed in the column *Trigg Opt* and saved in library files. Options can be combined, e.g. `*Z`.

<details>
<summary>All options in one table</summary>

| Option | EndChar before the triggerstring? | Triggerstring erased? | EndChar after it? | This EndChar stays? |
| :--- | :---: | :---: | :---: | :---: |
| No options | necessary | yes | necessary | yes |
| Immediate Execute (*) | necessary | yes | **not necessary** | – |
| Inside Word (?) | **not necessary** | yes | necessary | yes |
| No Backspace (B0) | necessary | **no** | necessary | yes |
| No EndChar (O) | necessary | yes | necessary | **no** |

*C*, *C1* and *C2* concern only the size of letters, and *Z* only what happens after the replacement.

AutoHotkey has also options which are not used here: *X* (run code) is replaced by the output function *Run (R)*; *SI*, *SP*, *SE* and *R* are [output functions](#output-functions); *K* and *P* are not available.

</details>

---

<details>
<summary><b>Immediate Execute (*)</b>: no EndChar is necessary</summary>

| Definition | You type | You get |
| :--- | :--- | :--- |
| `btw/` → *by the way*, option `*` | `btw/` | by the way |
| `btw` → *by the way*, without options | `btw,` | by the way, |

The text appears as soon as the last character of the triggerstring is typed. Use it for triggerstrings which cannot be the beginning of an ordinary word, e.g. if they end with `/`.

</details>

---

<details>
<summary><b>Inside Word (?)</b>: also in the middle of other words</summary>

| Definition | You type | You get |
| :--- | :--- | :--- |
| `al` → *airline*, option `?` | `practical is` | practicairline is |
| `al` → *airline*, without options | `practical is` | practical is |

It is useful for endings of words, signs like `(c)` → `©` or units directly after a number. Be careful with short triggerstrings.

</details>

---

<details>
<summary><b>No Backspace (B0)</b>: the triggerstring is not erased</summary>

| Definition | You type | You get |
| :--- | :--- | :--- |
| `<em>` → `</em>{Left 5}`, options `*B0` | `<em>` | `<em></em>` with the cursor in the middle |
| `.ahk` → (empty), options `B0?` | `file.ahk,` | file.ahk, |

The second example is an **exception**. There is another definition `ahk` → *AHK*, which would also change the name of a file `file.ahk`. The definition with an empty hotstring is recognized instead and leaves the text as it was typed. The library *Fileformats* contains many of them.

</details>

---

<details>
<summary><b>No EndChar (O)</b>: EndChar triggers the text, but is not written</summary>

| Definition | You type | You get |
| :--- | :--- | :--- |
| `ar` → *aristocrat*, option `O` | `ar s` | aristocrats |
| `ar` → *aristocrat*, without options | `ar s` | aristocrat s |

Use it if you want to continue the word.

</details>

---

<details>
<summary><b>Reset Recognizer (Z)</b>: each triggerstring starts from the beginning</summary>

After a replacement the application forgets what you typed before. Characters which were already used cannot become a part of the next triggerstring, so there are no unexpected replacements one after another. It is recommended for most definitions, and nearly all public libraries use it.

</details>

---

<details>
<summary><b>Size of letters</b>: Case-Conforming, C, C1, C2</summary>

One of four possibilities. Example: `btw/` → *by the way*.

| Option | `btw/` | `Btw/` | `BTW/` | When to use it |
| :--- | :--- | :--- | :--- | :--- |
| Case-Conforming (default) | by the way | By the way | BY THE WAY | Ordinary texts, which can begin a sentence. |
| Case Sensitive (C) | by the way | – | – | Only exactly the same size of letters is recognized. `WHO` can be *World Health Organization*, and the word `who` stays. |
| Not Case-Conforming (C1) | by the way | by the way | by the way | Names, units and code, which have to be written always in the same way, e.g. *kWh*. |
| Capitalize each word (C2) | by the way | By The Way | BY THE WAY | Titles, positions and names of organizations. This option exists only in *Hotstrings*. |

</details>

---

<details>
<summary><b>Enabled or disabled (En, Dis)</b>: a definition can be switched off without deleting it</summary>

Click the definition in the table with the right mouse button and choose *Enable/disable selected definition*. It stays in the library with the mark *Dis* and is not recognized until you enable it again.

</details>

<br />

# Output functions

They decide how the hotstring is written.

<details>
<summary><b>SendInput (SI)</b>: default, the best choice for most texts</summary>

The text is "typed" very quickly.

</details>

---

<details>
<summary><b>Clipboard (CL)</b>: for long texts</summary>

The text is pasted with *Ctrl + V*, so even long texts appear at once. The previous content of the clipboard is restored afterwards. If a slow program pastes a wrong text (usually the previous content of the clipboard), increase the delay: menu *Clipboard Delay (F7)*, 300 ms by default, from 100 to 1000 ms.

When another function is better:

- Some forms, especially of banks, do not accept pasting. Choose *SendInput (SI)* for such definitions.
- Names of keys in brackets, e.g. `{Enter}` or `{Left 5}`, are pasted as ordinary text. Use *SI* for them.
- If you use a clipboard manager, e.g. [CopyQ](https://hluk.github.io/CopyQ/), each hotstring written in this way is added to its list.

</details>

---

<details>
<summary><b>Menu & SendInput (MSI), Menu & Clipboard (MCL)</b>: one triggerstring, up to 7 texts</summary>

After typing of the triggerstring a small menu appears next to the cursor, e.g. after `bom/`:

![Hotstring menu](docs/pictures/menu.png)

- keys *1* to *7* choose a position at once,
- arrows or *Tab* change the position, *Enter* confirms it, a mouse click works as well,
- *Esc* closes the menu and leaves the triggerstring,
- *?* displays this list.

Put the text which you need most often in the first field: it is selected at the beginning, so *Enter* is enough. Menus are useful also in languages in which words have many forms: one triggerstring can contain all forms of a name.

**Order of positions.** It is constant, as in the definition, so you can remember which number to press. If you prefer to have the most often used texts at the top, choose the menu *Configuration* → *Sort menu hotstrings by usage* → *enable*. From then on each choice is counted, and the next time the menu is sorted: the most often chosen text has the number 1. Texts which were chosen the same number of times keep the order of the definition. The definition itself and library files do not change, and *disable* brings the constant order back.

A sound informs that a menu is waiting. It is played in the background, so you can choose and type at once. It can be changed or switched off in the menu *Configuration* → *Events: signaling*, see [the picture](#pictures-of-other-windows).

</details>

---

<details>
<summary><b>Picture (P)</b>: a picture instead of a text</summary>

The hotstring is a path to a picture file, e.g. `logo/` → `C:\Pictures\logo.png`. After typing of the triggerstring a small menu appears:

![Menu of a picture](docs/pictures/picture.png)

1. opens the picture in Paint and copies it,
2. copies the picture: press *Ctrl + V* and it is in your document or e-mail,
3. copies the path of the file as a text.

The keys are the same as in a menu of hotstrings: *1* to *3*, arrows, *Tab*, *Enter*, a mouse click, *Esc*. Files .png, .jpg, .gif, .bmp, .tif and .ico can be used. Transparent places of a .png file stay transparent in programs which support it, e.g. Microsoft Office; in the other ones they are white.

</details>

---

<details>
<summary><b>Run (R)</b>: starts a program</summary>

The hotstring is a path to a program, e.g. `np/` → `C:\Windows\notepad.exe`.

</details>

---

<details>
<summary><b>Special functions (S1, S2)</b>: one hotstring triggers another one</summary>

Normally the replaced text cannot trigger other hotstrings. With *S2* the whole text, and with *S1* its last character, is sent in such a way that *Hotstrings* and other AutoHotkey scripts see it as typed by you.

</details>

---

<details>
<summary><b>SendRaw (SR), SendEvent (SE), SendPlay (SP)</b>: rarely used</summary>

| Function | Description |
| :--- | :--- |
| SendRaw (SR) | Characters `{ } ^ + ! #` are ordinary text, see [Special content](#special-content-of-hotstrings). |
| SendEvent (SE) | Slower way of typing, for programs which lose characters with *SendInput*. |
| SendPlay (SP) | For some older games. Usually does not work if User Account Control of Windows is active. |

</details>

<br />

# Special content of hotstrings

| In the hotstring | Result |
| :--- | :--- |
| `{Enter}`, `{Tab}`, `{Space 3}` | Key, or the same key 3 times. |
| `{Left 5}`, `{Up}`, `{Home}` | Moves the cursor, e.g. between two tags. |
| `{BackSpace 3}` | Deletes 3 characters. |
| `{+} {!} {^} {#} {{} {}}` | Characters `+ ! ^ # { }`. Without brackets they mean *Shift*, *Alt*, *Ctrl* and *Win*. |
| `{U+1F418}` | Any Unicode character, here 🐘. You can also paste the character itself. |
| `` `n `` and `` `t `` | New line and tabulator. |
| `A_YYYY-A_MM-A_DD` | Current date, e.g. 2026-12-29. |
| `A_Hour:A_Min` | Current time. |
| `A_DDDD`, `A_DDD`, `A_MMMM`, `A_MMM` | Name of the day and of the month, full and short. |

Names of keys in brackets work only with functions which type the text (*SI*, *MSI*, *SE*, *SP*), not with the clipboard (*CL*, *MCL*).

Spaces at the end of a hotstring are removed. To keep them, write `{Space}` or end the text with the character `` ` ``.

All names of keys are described in the [documentation of AutoHotkey](https://www.autohotkey.com/docs/v2/lib/Send.htm#keynames).

<br />

# Keyboard shortcuts and commands

<details>
<summary>In all programs</summary>

| Shortcut | Function |
| :--- | :--- |
| *Win + Ctrl + H* | Opens the main window. |
| *Win + Z* | Undo of the last hotstring. |
| *Ctrl + Win + C* | Copies the clipboard into *Enter hotstring*. The main window has to be open. |
| Key of your choice (switched off at first) | Triggers a definition without writing any trigger character. |

They can be changed in the menu *Configuration* → *Shortcut (hotkey) definitions*. Click the field, press the new key or combination of keys and choose *Apply new hotkey*.

**Key to trigger a definition.** Most definitions wait for a trigger character: space, comma, full stop and so on. If you do not want any character after the hotstring, you can use a separate key instead. Choose it in *Shortcut (hotkey) definitions* → *Key to trigger definition*. It can be nearly any key, e.g. *F8*, *Insert*, *Pause* or *Shift + F8*:

- A Windows key alone can be used, too: tick *Left Win key modifier* or *Right Win key modifier* and leave the field empty (*None*). The menu *Start* opens as usual. The right one is better, because nearly nobody uses it for other shortcuts.
- Combinations with *Ctrl* are not possible: *Ctrl* makes the application forget the typed text.
- A key which already has another function in this list is refused.

The whole list of hotkeys of the application: menu *Application* → *Application hotkeys*.

**Windows keys.** They cannot be typed into the field, so there are two boxes: *Left Win key modifier* and *Right Win key modifier*. Tick one of them, and only this key works. Tick both, and any of them can be pressed, as in the default shortcuts. So *Left Win + Z* and *Right Win + Z* can have different functions.

![Shortcut definition](docs/pictures/shortcut.png)

</details>

---

<details>
<summary>In the main window</summary>

| Shortcut | Function | Shortcut | Function |
| :--- | :--- | :--- | :--- |
| *F1* | This page | *F8*, *Del* | Delete the selected definition |
| *Ctrl + F1* | AutoHotkey: guide to hotstrings | *F9* | Add or change a definition |
| *F2* | Go to the table | *F10* | Suspend or activate all hotstrings |
| *F3* | Search | *F11* | Suspend or activate tips |
| *F4* | Main window: large or small | *Ctrl + S* | Save position of the window |
| *F5* | Clear all fields | *Ctrl + F6* | Show or hide the sandbox |
| *F6* | Go to the sandbox | *Shift + Ctrl + R* | Restart the application |
| *F7* | Clipboard delay | *Shift + Ctrl + S* | Statistics |

</details>

---

<details>
<summary>Commands: triggerstrings which control the application</summary>

You can type them in any program, except of [excluded ones](#excluded-programs):

| Command | Function |
| :--- | :--- |
| `hshelp/` | Opens help in the web browser. |
| `hssuspend/` | Suspends all hotstrings and tips, or activates them again. |
| `hsdisable/`, `hsenable/` | Suspends, activates all hotstrings and tips. |
| `hstoggle/`, `hstrig/` | Switches triggerstring tips on and off. |
| `hsrestart/`, `hsreload/` | Restarts the application. |
| `hsstats/` | Statistics. |
| `hsexit/`, `hsquit/`, `hsstop/` | Closes the application. |

The same list is available in the menu *Application* → *Application hotstrings*. *Save hotstrings and hotkeys to .txt* writes both lists, hotstrings and hotkeys, to a text file which you can print.

</details>

---

<details>
<summary>Undo of the last hotstring (Win + Z)</summary>

Press *Win + Z* directly after a replacement: the hotstring disappears and your triggerstring comes back. It is useful if an abbreviation is the same as an ordinary word, e.g. *can* and *CAN* (Controller Area Network).

*Hotstrings* does not use *Ctrl + Z* for it, so undo of your program works as usual.

</details>

---

<details>
<summary>Triggerstring tips</summary>

While you are typing, a small window lists triggerstrings which begin with the same characters. You can learn new abbreviations in this way.

![Triggerstring tips](docs/pictures/tips.png)

- *F11* in the main window switches them off and on, as well as the menu *Application* → *Triggerstring tips active*. A tick shows the present state, also in the menu of the icon next to the clock.
- *Libraries* → *Enable/disable triggerstring tips* switches them for single libraries. It is a good idea to switch them off for *AutoCorrect*: it contains thousands of misspelled words, which would take the place of useful tips.
- *Configuration* → *Events: signaling* and *Events: styling* change their place, time, order, number, colours and font.
- With [layers](#layers-and-inputhookmanager) tips work also after a corrected letter: type `cat. ap`, and the first letter becomes `A`, but the tips still show *api*. As long as the message *Hotstring was triggered!* is displayed, the tips are directly below it.

</details>

<br />

# Excluded programs

Sometimes nothing should be replaced: in games, in remote desktops with their own *Hotstrings*, in password managers. Or one library should work only in one program, e.g. *LaTeX* symbols only in a LaTeX editor. Choose the menu *Configuration* → *Excluded programs…*

![Excluded programs](docs/pictures/excluded.png)

*Add…* opens a window with one rule:

![One rule](docs/pictures/rule.png)

| Choice | What happens when this program is active |
| :--- | :--- |
| *Nothing works there* | *Hotstrings* is paused: no replacements, tips, menus and sounds. |
| *The chosen libraries do not work there* | The other libraries work as usual. |
| *The chosen libraries work only there* | They do not work in any other program. |

**Commands and shortcuts do not work in an excluded program either.** `hssuspend/`, `hsstats/` and the other [commands](#keyboard-shortcuts-and-commands) stay on the screen as an ordinary text, and *Win + Z* or *Win + Ctrl + H* belong to that program. Go to another window to use them, or use the icon of *Hotstrings* next to the clock. If you place the mouse pointer over the icon, you see *paused in …*.

<details>
<summary>Details</summary>

- It works automatically, as soon as the program becomes active, and ends when you go to another window.
- *Title of the window contains* is optional. It is necessary for web pages, because all of them belong to the same program: *chrome.exe* and *My Bank*. A change of the page is noticed within half a second.
- Single libraries can be chosen only if [InputHookManager](#layers-and-inputhookmanager) is used. Without it AutoHotkey itself recognizes triggerstrings and cannot skip some of them. The whole program can be excluded in both cases.
- If the same triggerstring is in two libraries, e.g. `alpha/` → `α` and `alpha/` → `\alpha`, rules decide which one is used in which program.
- A rule without a tick is kept, but not used.
- *Hotstrings* still reads the keyboard, it only does nothing. If a game does not allow such programs at all, exit *Hotstrings*.
- [ShiftFunctions](https://github.com/mslonik/ShiftFunctions) has its own list of excluded programs: click its icon next to the clock with the right mouse button and choose *Excluded programs…*. *KeyboardAndMouseStats* only counts keys, so it does not need one.

</details>

<br />

# Libraries and database

A library is a group of definitions on one subject, e.g. *Finance* or *PolishHotstrings*. In the main window you choose the library in the list *Select hotstring library*. The menu *Libraries* contains functions for adding, renaming, deleting and switching of libraries.

*Hotstrings* keeps definitions in an [SQLite](https://www.sqlite.org/) database (*Hotstrings.db*, next to *Config.ini*). SQLite is a part of Windows, so nothing has to be installed. Files .csv from the folder *Libraries* are used for import and export:

- at the first start all .csv files are imported, they are not changed,
- menu *Libraries* → *Save changed libraries to .csv files* writes your changes to the files,
- menu *Libraries* → *Load new and changed .csv files* loads files which you added, downloaded or edited. It is checked also at start-up.

A library can be also exchanged with scripts of AutoHotkey (menu *Libraries*):

- *Export from .csv to .ahk* creates a script for AutoHotkey 2 with static (`:*:btw/::by the way`) or dynamic (`Hotstring(":*:btw/", "by the way")`) hotstrings. Exceptions with empty text, date and time and running of applications are exported as functions. Only the first position of a menu is active, the other ones are commented out.
- *Import from .ahk to .csv* reads static and dynamic hotstrings from scripts for AutoHotkey 2, and also 1.1 if they are written in the same way. Hotstrings which run their own code are omitted and listed.

## Temporary library: OneDayOnly

Some definitions are necessary only for one task, e.g. names from the project on which you are working today. You do not have to delete them one by one. Choose the menu *Configuration* → *Library OneDayOnly*:

| Position | When the definitions are deleted |
| :--- | :--- |
| *disable* | Never. This is the default setting. If you return to it later, the library stays as an ordinary one. |
| *Empty it each day* | After midnight, or at the first start on the next day. |
| *Empty it at each start* | At each start of *Hotstrings*. Reloading, e.g. after a change of settings, does not count. |
| *Empty it only on request* | Only if you choose the next position. |
| *Empty it now…* | At once, after a question. |

The library *OneDayOnly* appears on the list of libraries. Add to it only what may disappear: **all its definitions are deleted, the other libraries are never touched.** If you work in the main window at midnight, it is emptied when you leave this window.

Before that, a copy of the library goes to the Recycle Bin of Windows, e.g. *OneDayOnly 2027-01-31 00-00-20.csv*. To get the definitions back, restore this file and choose the menu *Libraries* → *Load new and changed .csv files*: it is an ordinary library then. (If your libraries are on a pendrive, which has no Recycle Bin, the file returns to the temporary folder of Windows: `%TEMP%`.) If the copy cannot be made, nothing is deleted and you see a message.

<details>
<summary>Libraries worth knowing</summary>

| Library | Example | Remarks |
| :--- | :--- | :--- |
| *AbbreviationsEnglish* | `ascii` and a space → ASCII, `ascii/` → American Standard Code for Information Interchange | You do not have to press *Shift* for abbreviations. |
| *CapitalLetters*, *BrandAndProperNames* | `denmark` → Denmark | Names which always begin with a capital letter. If your company has its own names of products, make a separate library for them. |
| *AutoCorrect* | `acn` → can | Over 4800 corrections of typing mistakes, from the well-known script [AutoCorrect.ahk](https://www.autohotkey.com/download/AutoCorrect.ahk). Whether it is good to have mistakes corrected without noticing them is for you to decide. |
| *DiacriticsHotstrings* | `r^` → ř, `c^` → menu: č, ć | Letters of other languages: the letter and `^`. For Polish letters see also [ShiftFunctions](https://github.com/mslonik/ShiftFunctions). |
| *EmojiHotstrings* | `flowers/` → 💐: 🌹🍀🌻🌺🌸 | Windows has its own list of emoji too: *Win + .* |
| *PhysicsHotstrings*, *Mathematical* | `arrows/` → menu with arrows | Symbols of units and mathematics. |
| *TimeHotstrings* | `d[` → 20270101_ | Dates and times. A date at the beginning of names of files keeps them in order. |

All libraries with their authors and licenses: [Hotstrings-Libraries](https://github.com/mslonik/Hotstrings-Libraries).

</details>

---

<details>
<summary>Advice: how to keep your libraries in order</summary>

- Group definitions by subject in several libraries instead of one large library. You can switch off a whole library when you do not need it.
- Keep your own definitions in your own libraries, so the public ones can be replaced with newer versions.
- To move a definition, click it in the table with the right mouse button and choose *Move definition to another library*.
- To find the same triggerstring in several libraries, press *F3* and search for it.

</details>

---

<details>
<summary>Where can I find more definitions?</summary>

- Scripts for AutoHotkey with hotstrings: menu *Libraries* → *Import from .ahk to .csv*.
- Office programs contain large lists of automatic corrections for many languages, e.g. [dictionaries of LibreOffice](https://github.com/LibreOffice/dictionaries). After conversion to the format below they can be used as a library.

</details>

---

<details>
<summary>Format of library files</summary>

Text file .csv in UTF-8 with BOM, one definition in each line, 6 fields separated with `‖`:

`options‖triggerstring‖output function‖En or Dis‖hotstring‖comment`

For example: `*Z‖btw/‖SI‖En‖by the way‖`. Positions of a menu are separated with `¦`. The comment at the beginning of the file, between `/*` and `*/`, is the header of the library.

</details>

---

<details>
<summary>Import and export without the application</summary>


- import of the whole folder: `v2\HotstringsDb.ahk import hotstrings.db Libraries`
- export of all libraries: `v2\HotstringsDb.ahk export hotstrings.db ExportFolder`

</details>

<br />

# Layers and InputHookManager

*[InputHookManager](#how-the-keyboard-is-read) is switched on by default since version 4.3.0. If you update from an older version, your present setting stays as it is. Layers are optional: as long as you do not choose any library for Layer 2 or Layer 3, everything works as described above.*

## What are layers for?

Normally all libraries work side by side, and a replaced text is not examined again (except for the special functions *S1* and *S2*). With layers they work **one after another**, and each layer sees the text corrected by the previous one. There are three of them, for example:

| Layer | What it is good for | Public libraries |
| :--- | :--- | :--- |
| *Layer 1* | abbreviations | all ordinary libraries |
| *Layer 2* | capital letter at the beginning of a sentence | *S2_FirstCapital*, *FirstCapitalExceptions* |
| *Layer 3* | your own rules for single characters | |

| You type | Without layers | With layers |
| :--- | :--- | :--- |
| `api. cat` | API. cat | API. Cat |

Without layers the dot was already used to finish the word `api`, so nobody noticed that a sentence had ended.

*FirstCapitalExceptions* contains abbreviations after which a small letter should stay, now mainly Polish ones, e.g. `godz.`. Add your own in the same way: triggerstring `e.g.`, options *No Backspace (B0)*, *Immediate Execute (\*)* and *Reset Recognizer (Z)*, empty hotstring, a library in *Layer 2*.

## How to use them

1. Menu *Configuration* → *Use InputHookManager and layers* has to be ticked. If it is not, choose *enable* and answer *Yes*. The application is reloaded. *disable* in the same place switches it off at any time.
2. Menu *Configuration* → *Layers configuration*, tab *Layer 2*: click the libraries which belong to this layer. The same for *Layer 3*. Press *Apply*, then *Close*.

![Layers configuration](docs/pictures/layers.png)

<details>
<summary>Window <i>Layers configuration</i> in detail</summary>

- *Layer is active*: switches the whole layer on or off.
- *Triggerstring tips active*: tips are displayed also for this layer. Tips of *Layer 1* are set in the menu *Libraries*.
- List of libraries: click a library to select it, click it again to cancel the selection. With the keyboard: arrows and *Space*. The second column shows the layer of each library.
- Each library belongs to one layer. If you select it in *Layer 3*, it disappears from *Layer 2*. Libraries which are not selected in *Layer 2* or *Layer 3* belong to *Layer 1*.
- *Apply* saves the changes. *Close* asks if changes which were not applied should be saved. *Cancel* closes the window without saving.

</details>

*Output (SendLevel) value* and *Input (MinSendLevel) value* in the same part of the menu concern exchange of texts with other scripts of AutoHotkey. With *InputHookManager* they are dimmed, because this program does it, and their values are not used.

## How the keyboard is read

If layers are used, *Hotstrings* does not read the keyboard itself. A small helper program does it: **InputHookManager**.

```
     keyboard
        |
 InputHookManager  ------------------------------->  screen
        |          writes what the programs decided
        |
        |  asks one after another: is there anything to do?
        |
        +-- 1. ShiftFunctions (if you use it)
        |
        +-- 2. Hotstrings
        |         Layer 1  ->  Layer 2  ->  Layer 3
        |
        +-- KeyboardAndMouseStats (if you use it): only watches, it is never asked
```

| Program | What it does |
| :--- | :--- |
| **InputHookManager** | Reads the keyboard, asks connected programs in fixed order, writes corrections to the screen. |
| **Hotstrings** | Recognizes triggerstrings in all layers, displays tips, menus and windows, keeps your libraries. |
| [**ShiftFunctions**](https://github.com/mslonik/ShiftFunctions) | A separate, optional program of the same author: *Shift* pressed after a letter gives a diacritic (`a` → `ą`), *Shift* pressed before it gives a capital letter. |
| [**KeyboardAndMouseStats**](https://github.com/mslonik/KeyboardAndMouseStats) | A separate, optional program of the same author: counts how often each key is pressed. It gets only codes of released keys, no texts. |

**Why does it have no icon?** Because there is nothing to set in it: all settings are in *Hotstrings*. It starts and closes together with *Hotstrings* and displays a message only if something goes wrong. If you want to see it, open the *Task Manager*: it is one more *AutoHotkey* on the list.

<details>
<summary>Why is it a separate program?</summary>

If two programs change what you type, somebody has to decide which one is the first. Otherwise the result depends on the order in which they were started, and both can write at the same time. *InputHookManager* is this one place: it reads the keyboard once, and only it writes to the screen.

</details>

---

<details>
<summary>Do I have to install it?</summary>

No. It is a part of *Hotstrings* (folder *v2\InputHookManager*), *ShiftFunctions* and *KeyboardAndMouseStats*. The first program which needs it starts it. It closes itself 5 seconds after the last one, and it needs about 12 MB of memory.

</details>

---

<details>
<summary>Is it safe? What if it stops working?</summary>

- Each key goes directly to your program, and only then the text is corrected if necessary. So if *InputHookManager* stopped working, you could still type. *Hotstrings* starts it again within a few seconds.
- Keys are held back only when a text is being replaced, when a hotstring menu is displayed, or for a moment after *Shift* in *ShiftFunctions*. *Tab* and *Enter* wait for a moment if they may end a triggerstring, otherwise *Tab* would move to the next field before the text is replaced. If something goes wrong, they are released after 3 seconds at the latest.
- *InputHookManager* keeps only keys which are not handled yet, usually for less than a millisecond. *Hotstrings* remembers the last 200 characters, only in memory. Nothing is saved, and nothing is sent anywhere.

The source code is in its own [repository](https://github.com/mslonik/InputHookManager).

</details>

---

<details>
<summary>I also use ShiftFunctions</summary>

Use version 2.2.0 or later, the newest one is the best, and switch on the same helper program there: click its icon next to the clock with the right mouse button and choose *Use InputHookManager*. Then the order of starting both programs does not matter. *ShiftFunctions* can use it also without *Hotstrings*, and the other way round.

Without this setting *ShiftFunctions* has to be started after *Hotstrings*. *Hotstrings* notices a wrong order and offers to restart it.

Do not use *ShiftFunctions* 1.x (for AutoHotkey 1.1) together with this version. It reads the keyboard on its own, and a choice from a menu may be spoiled: after `->` and `1` you get `!` instead of `→`, if *Shift* was released before the other key.

</details>

<br />

# User interface

<details>
<summary>Main window and its parts</summary>

See also [the picture](docs/pictures/main.png).

```
+----------------------------------------------------+
|                        MENU                        |
+--------------------+----+--------------------------+
|                    |    |                          |
|                    |    |     LIBRARY CONTENT      |
|     DEFINITION     | F4 |                          |
|                    |    +--------------------------+
|                    |    | SANDBOX                  |
+--------------------+----+--------------------------+
```

| Part | Purpose | If size of the window is changed |
| :--- | :--- | :--- |
| Menu | All functions of the application. | |
| Definition | Triggerstring, options, output function, hotstring, comment and library of one definition. There are 7 fields for hotstrings: the first one for usual definitions, the other ones for positions of a hotstring menu. | Size is constant. |
| Button *F4* | Hides or shows library content. | Height is adjusted. |
| Library content | Table with all definitions of the selected library. | Width and height are adjusted. |
| Sandbox | Place where you can try your hotstrings. | Width is adjusted to the table. If the window is high enough, sandbox moves under the definition, so there is more space for the table. |

Three numbers next to *Select hotstring library*, e.g. `18 / 7701 / 10160`:

1. definitions in the selected library,
2. all loaded definitions,
3. all loaded definitions together with all positions of hotstring menus. A menu with 5 texts counts as 1 definition and 5 positions.

</details>

---

<details>
<summary>Two sizes of the main window (F4)</summary>

| Window | Content | Size |
| :--- | :--- | :--- |
| Main (default) | All parts. | Can be changed. |
| Small | Menu, definition and sandbox, without library content. | Constant. |

Menu is the same in both windows. The key *F4* switches between them and keeps the entered triggerstring, hotstring and library.

</details>

---

<details>
<summary>Sandbox (Ctrl + F6)</summary>

*Ctrl + F6* hides or shows the sandbox. Its label is always visible. If the sandbox is hidden, the table uses the free space. *F6* moves cursor to the sandbox.

</details>

---

<details>
<summary>Context menu of library content</summary>

Click with the right mouse button on the table:

- show or edit library header,
- move definition to another library,
- delete selected definition (also *F8* or *Del*),
- enable or disable selected definition.

</details>

---

<details>
<summary>Position and size of the window (Ctrl + S)</summary>

*Ctrl + S* saves position and size of the window, information if it is the main or the small one, and state of the sandbox. They are used when the window is opened after the next start. If the saved size is too small for all fields, the window is made larger, and it is moved if a part of it would be outside of the screen. They are kept in *Config.ini*, section *GraphicalUserInterface*.

</details>

<br />

# Pictures of other windows

<details>
<summary>Main window without library content (F4)</summary>

![Small main window](docs/pictures/small.png)
</details>

---

<details>
<summary>Search (F3)</summary>

It searches all libraries while you are typing: by triggerstring, hotstring or name of the library. Click the name of a column to sort by it. *Enter* or a click opens the definition in the main window, *Esc* or *F3* closes the search.

![Search window](docs/pictures/search.png)
</details>

---

<details>
<summary>Events: signaling</summary>

The buttons work in the same way in all tabs, also in the window *Events: styling*:

- *Apply* saves the changes. It is dimmed if there is nothing to apply.
- *Close* closes the window. If you have changed something and did not apply it, you are asked whether to save or to reject it. The same happens if you choose another tab.
- *Cancel* rejects the changes and closes the window.

![Events window](docs/pictures/events.png)

Three events can have a sound: a hotstring was written, a menu is waiting, the last hotstring was undone. A sound is one of 88 notes of a piano: number of the key from left to right, name of the note, frequency. It is played as soon as you choose it, so you can go through the list with the keys ↑ and ↓. The slider sets the duration; its value is displayed next to it and when the mouse pointer is over the slider. Choose *Apply* to keep the changes. If the list is still open, the first click outside only closes it, so click *Apply* once more.

![Sound of a menu](docs/pictures/sounds.png)
</details>

---

<details>
<summary>Events: styling</summary>

Choose a color in the list: the field next to it shows its RGB value. To use any other color, click the field and type the value, e.g. *FFE4B5* or *#FFE4B5*; the list then shows *custom*. The button *Test styling* displays a preview. *Apply*, *Close* and *Cancel* work as in the window *Events: signaling*.

![Styling window](docs/pictures/styling.png)
</details>

---

<details>
<summary>Application hotstrings, Application hotkeys, Application statistics</summary>

All three are in the menu *Application*.

![Application hotstrings](docs/pictures/apphotstrings.png)

![Application hotkeys](docs/pictures/apphotkeys.png)

*Number of triggerstrings* is the number of loaded definitions. *Number of hotstrings* is higher, because one triggerstring can open a menu with several hotstrings.

![Application statistics](docs/pictures/statistics.png)
</details>

---

<details>
<summary>About</summary>

![About window](docs/pictures/about.png)
</details>

<br />

# Files, update, uninstallation

<details>
<summary>Where are my files?</summary>

In the folder which you chose at the first start, by default `C:\Users\<your name>\AppData\Local\HotstringsV2`:

| File or folder | Content |
| :--- | :--- |
| *Config.ini* | All settings. |
| *Hotstrings.db* | Database with all definitions. |
| *Hotstrings_backup.db* | Copy of the database, made once a day. |
| *Libraries* | Library files .csv. |
| *Languages* | Texts of the user interface. To translate it, copy *English.txt* under another name, translate the texts on the right side and choose the new file in the menu *Configuration* → *Graphical User Interface* → *Change language*. *English.txt* itself belongs to the application, which keeps it up-to-date. |
| *Previous version* | Next to the script: files of the program before the last update. |
| *Log* | Triggered hotstrings, only if you switched the log on. |
| *Application hotstrings and hotkeys.txt* | Only if you chose *Application* → *Save hotstrings and hotkeys to .txt*. |
| *Sounds* | Files .wav with the sounds which you chose. They are created automatically. You can replace a file with your own one under the same name. |

To take your definitions to another computer, choose the menu *Libraries* → *Save changed libraries to .csv files* and copy the files from the folder *Libraries* to the same folder on the new computer. They are loaded at the next start.

</details>

---

<details>
<summary>How to update</summary>

1. Open the main window and choose the menu *Application* → *Version / Update*.
2. *Check for a new version* shows the number of the last released version.
3. Press *Update now* and answer *Yes*.

![Version / Update](docs/pictures/version.png)

What happens then:

- The new version is downloaded from this page and checked before anything is changed.
- Only files of the program are replaced. Your settings, libraries and database stay unchanged.
- The old files are moved to the folder *Previous version*, next to the script. If something goes wrong in the middle, they are moved back automatically.
- *Hotstrings* starts again and tells you which version it is now.

*Check for a new version at startup* only informs you. *Offer the update at startup* asks whether to install it.

| Your copy | How to update it |
| :--- | :--- |
| Downloaded as a .zip file | *Update now* |
| Made with Git | `git pull`. *Update now* refuses to change it, because your own changes could be lost. |
| Executable file (.exe) | Update the script, then convert it again: *Application* → *Convert to executable (.exe)*. |
| Older than 4.2.0 | Once by hand: exit *Hotstrings*, unpack the folder *v2* from the [.zip file](https://github.com/mslonik/Hotstrings/archive/HEAD.zip) and replace the old files. |

**Back to the previous version:** exit *Hotstrings*, delete the folders *lib*, *src*, *InputHookManager* and the file *HotstringsV2.ahk*, then move everything from the folder *Previous version* to their place.

What is new in each version: [list of versions](https://github.com/mslonik/Hotstrings/releases).

</details>

---

<details>
<summary>How to uninstall</summary>

1. Exit *Hotstrings*: menu *Application* → *Exit*.
2. If you added it to Autostart: press *Win + R*, type `shell:startup` and delete *HotstringsV2_DM* or *HotstringsV2_SM*.
3. Delete the folder of the application and the folder `C:\Users\<your name>\AppData\Local\HotstringsV2`. The second one contains your definitions, so keep a copy if you may need them.

*Hotstrings* does not write anything to the Windows registry.

</details>

<br />

# If something does not work

<details>
<summary>Nothing happens when I type a triggerstring</summary>

- Is the icon of *Hotstrings* visible next to the clock? If not, run *HotstringsV2.ahk*.
- Hotstrings may be suspended. Click the icon with the right mouse button: *Hotstrings active* should have a tick. If it does not, click it.
- Is the definition there? Press *F3* and search for it. *Dis* in the column *En/Dis* means that it is switched off.
- Does the definition have the option `*`? If not, type a space or another EndChar after it.
- Does it work in Notepad, but not in one program? It may be [excluded](#excluded-programs), or run as administrator, see [Limitations](#how-hotstrings-work).

</details>

---

<details>
<summary>Texts are replaced twice, or characters are doubled</summary>

Two copies of *Hotstrings*, or *Hotstrings* and another text expander, are running at the same time. Close one of them.

</details>

---

<details>
<summary>Message: "Hotstrings does not answer"</summary>

It comes from [InputHookManager](#layers-and-inputhookmanager), the helper program which reads the keyboard if layers are switched on. *Hotstrings* has been busy for more than 5 seconds. You can type as usual. The message disappears when *Hotstrings* works again. If it does not, restart *Hotstrings*.

</details>

---

<details>
<summary>Message: "Both programs have to run with the same rights"</summary>

*Hotstrings* runs as administrator and *InputHookManager* does not, or the other way round, so Windows does not let them talk to each other. This can happen if *ShiftFunctions* started it earlier. Exit both *Hotstrings* and *ShiftFunctions*, wait 5 seconds and start both in the same way.

</details>

---

<details>
<summary>Settings or definitions cannot be saved</summary>

Windows may block the application. *Windows Security* → *Virus & threat protection* → *Protection history* shows such cases as *Protected folder access blocked*.

Move the application out of the folder *Documents*, or allow it: *Windows Security* → *Virus & threat protection* → *Manage ransomware protection* → *Allow an app through Controlled folder access* → *Add an allowed app* → `C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe`. Caution: this allows all scripts of AutoHotkey 2 to write there.

</details>

---

<details>
<summary>AutoHotkey displays an error at start</summary>

The message about a required version means that the script was run with AutoHotkey 1.1. Install [AutoHotkey 2](https://www.autohotkey.com/), it can stay next to the older version.

</details>

---

<details>
<summary>I found a bug</summary>

Please [describe it here](https://github.com/mslonik/Hotstrings/issues): what you did, what you expected and what happened. A picture of the message helps a lot.

</details>

<br />

# How to make executable out of the script

An executable (.exe) can be used on computers without AutoHotkey. Be prepared that antivirus programs often warn about executables made in this way.

1. Install AutoHotkey 2 together with its compiler *Ahk2Exe*: open *AutoHotkey Dash* from the Start menu and choose *Compile*. If the compiler is missing, you are asked whether to download it.
2. Run *HotstringsV2.ahk*.
3. In the main window choose the menu *Application* → *Convert to executable (.exe)* and answer *Yes*.
4. After several seconds *HotstringsV2.exe* (64-bit) is ready, next to the script. It contains everything, also *InputHookManager*.

*ShiftFunctions* and *KeyboardAndMouseStats* have the same position in the menu of their icons next to the clock.

From command line, in the folder *v2*:

`"C:\Program Files\AutoHotkey\Compiler\Ahk2Exe.exe" /in HotstringsV2.ahk`

<br />

# For developers

<details>
<summary>Folders of this repository</summary>

| Folder | Content |
| :--- | :--- |
| *v2* | The present version, for AutoHotkey 2. You need only this folder. |
| *v1* | [The older version](#version-1), for AutoHotkey 1.1. |
| *docs* | Pictures for this page, action plan, design of *InputHookManager*. |
| *Archive* | Files which are not used any more. |

</details>

---

<details>
<summary>Source code</summary>

| File | Content |
| :--- | :--- |
| *v2/HotstringsV2.ahk* | Start-up, menus, settings of the compiler. |
| *v2/src/Engine.ahk* | Hotkeys, recognition, output, undo. |
| *v2/src/Data.ahk* | Libraries: load, add, change, move, delete, import, export. |
| *v2/src/Gui.ahk*, *SysTray.ahk* | Windows; tray icon and menus. |
| *v2/src/Config.ahk*, *Globals.ahk* | Settings, languages, updates; global variables. |
| *v2/lib/HotstringStore.ahk*, *SQLite.ahk* | Database. |
| *v2/lib/AhkScript.ahk* | Import from and export to scripts of AutoHotkey. |
| *v2/lib/GuiV1.ahk*, *CmdV1.ahk* | Commands of AutoHotkey 1.1 which work in a different way in version 2. |
| *v2/lib/Layers.ahk* | Own recognition of triggerstrings in layers. |
| *v2/lib/Sounds.ahk* | Sounds of events, played in the background. |
| *v2/lib/WAVlib.ahk*, *PianoNotes.ahk* | Copies from [WAVgenerator](https://github.com/mslonik/WAVgenerator): files .wav and the list of 88 notes. |
| *v2/src/Manager.ahk*, *LayersGui.ahk* | Connection with *InputHookManager*; window *Layers configuration*. |
| *v2/src/ApplyClose.ahk* | Buttons *Apply*, *Close* and *Cancel*: the same rules for all windows with settings. |
| *v2/lib/Updater.ahk* | Automatic update: download, check, replacement of files, return if something goes wrong. |
| *v2/lib/ExcludedPrograms.ahk*, *v2/src/Excluded.ahk* | Excluded programs: rules and the active window (*ShiftFunctions* has a copy); pause and windows with the rules. |
| *v2/lib/MenuUse.ahk*, *v2/src/MenuOrder.ahk* | Menus with hotstrings sorted by usage. |
| *v2/lib/OneDayOnly.ahk*, *v2/src/OneDayOnly.ahk* | Temporary library. |
| *v2/lib/ClipboardPicture.ahk*, *v2/src/Picture.ahk* | Output function *Picture (P)*. |
| *v2/lib/ConvertToExe.ahk* | Menu position *Convert to executable (.exe)*. *ShiftFunctions* and *KeyboardAndMouseStats* have copies. |
| *v2/src/AppHot.ahk* | Lists of hotstrings and hotkeys which control the application, their windows and the .txt file; statistics. |
| *v2/src/Shortcuts.ahk* | Window *Shortcut (hotkey) definitions*. |
| *v2/InputHookManager/* | Copy of [InputHookManager](https://github.com/mslonik/InputHookManager): *InputHookManager.ahk* is the helper program which reads the keyboard, *InputHookClient.ahk* connects *Hotstrings* with it. |

What is done and what is planned: [action plan](docs/ActionPlan.md).

</details>

---

<details>
<summary>Tests</summary>

They do not touch your settings and libraries. The second and third one need Python 3.

- `powershell -ExecutionPolicy Bypass -File v2\tests\RunAll.ps1`: unit tests.
- `powershell -ExecutionPolicy Bypass -File v2\tests\app\RunApp.ps1 -Libraries <folder with .csv files>`: the whole application in an isolated copy, windows are displayed outside of the screen.
- The same with `-Steps steps_layers.ahk` (layers), `steps_windows.ahk` (all buttons and keys), `steps_styling.ahk` (styling of tips), `steps_colors.ahk` (colors), `steps_close.ahk` and `steps_close_styling.ahk` with `-TimeLimit 180` (buttons *Apply*, *Close*, *Cancel*), `steps_apphot.ahk` (menu *Application*, shortcuts), `steps_main.ahk` (layout of the main window), `steps_menus.ahk` with `-TimeLimit 90` (positions *enable* and *disable*, signs ⓘ), `steps_shortcuts.ahk` with `-TimeLimit 90` (window *Shortcut (hotkey) definition*), `steps_silent.ahk` (silent mode), `steps_start.ahk` and `steps_start_app.ahk` (the first start, both answers), `steps_picture.ahk` (pictures), `steps_excluded.ahk` (excluded programs), `steps_usage.ahk` (menus sorted by usage, library *OneDayOnly*), `steps_speed.ahk` (speed), `steps_pictures.ahk` (pictures for this page) or `steps_net.ahk` (downloads).

</details>

---

<details>
<summary>Main window: names and layouts</summary>

- Short names of windows in the source code: *HS3* is the main window, *HS4* the small one.
- Parameters in *Config.ini*: `WhichGui` (HS3 or HS4), `Sandbox` (1: visible, 0: hidden), `MainWindowPosX`, `MainWindowPosY`, `MainWindowPosW`, `MainWindowPosH`, `GuiMaximized`.
- After each change of size AutoHotkey calls `HS3GuiSize`. It only decides which layout is necessary, drawing is done by separate functions:

| | Low window: sandbox under the table | High window: sandbox under the definition |
| :--- | :--- | :--- |
| Sandbox is visible | `F_GuiHS3_Resize2` | `F_GuiHS3_Resize4` |
| Sandbox is hidden, only its label is displayed | `F_GuiHS3_Resize6` | `F_GuiHS3_Resize8` |

</details>

<br />

# Version 1

The folder [v1](v1) contains the older version for AutoHotkey 1.1: *Hotstrings.ahk*. It stays here for present users, but it is not developed any more. The following errors are corrected only in version 2:

- *F10* suspends hotstrings, but does not activate them again,
- EndChar is doubled after exceptions, e.g. `file.ahk,,`,
- statistics do not count hotstrings if the log is switched off,
- public libraries cannot be downloaded,
- **do not use the button *Download repository version***: it damages the application, because the address of the file is out of date,
- *Check repository version* shows an empty version, because the file was moved to the folder *v1*. If a message about it appears at each start, switch off the option *Check if update is available on startup?*.

Library files .csv are the same in both versions. To move to version 2, install it as described above and copy your files to its folder *Libraries*. They are loaded at the next start. Close version 1 first.

<br />

# License and contact

| | |
| :--- | :--- |
| Author | Maciej Słojewski, mslonik (🐘), [mslonik.pl](http://mslonik.pl) |
| License | [MIT](LICENSE_MIT.md) |
| Questions and bugs | [GitHub Issues](https://github.com/mslonik/Hotstrings/issues) |
| Discussion | [AutoHotkey forum](https://www.autohotkey.com/boards/viewtopic.php?f=6&t=82352) |
| Libraries | [Hotstrings-Libraries](https://github.com/mslonik/Hotstrings-Libraries) |
| Films | [YouTube](https://youtu.be/O5TihlOUaAE?si=Hiq7GF3JXmVvEfa-) (they show version 1) |
| Reviews | [SourceForge](https://sourceforge.net/projects/hotstrings/) |
| Help of version 3 | [Hotstrings-Help](https://github.com/mslonik/Hotstrings-Help/tree/6c2616b), state of 2022, with pictures of the old windows. Its content was updated and moved to this page. |

**Credits:** Jack Dunning, who created *Instant Hotstring*, the very first version of this application; Jakub Masiak, co-author of the 3rd edition (2020); the people from the [AutoHotkey forum](https://www.autohotkey.com/boards/) who help others.

If you like *Hotstrings*, please tell others about it, write a review or [support the author ☕](https://www.patreon.com/user?u=18185391).
