# Action plan: Hotstrings for AutoHotkey 2.x

State on 2027-01-01, version 4.3.0 (the last release: 4.2.0), branches `master` and `v2-upgrade`.

## 1. Status

| No. | Task | Status |
| --: | :--- | :--- |
| 1 | Repositories checked against remotes | done, see section 2 |
| 2 | Analysis of v1 code, list of bugs | done, see section 4 |
| 3 | Measurement of adding a definition | done, see section 3 |
| 4 | v1: slow sort, wrong options after edit | fixed in *v1/Hotstrings.ahk* |
| 5 | Database + import / export of .csv | done, used by *HotstringsV2*, see section 5 |
| 6 | One recognizer with layers | done, *v2/lib/Layers.ahk* |
| 7 | Conversion of *v1/Hotstrings.ahk* to v2 | done, *v2/HotstringsV2.ahk*; nearly everything confirmed in manual tests, see section 7 |
| 8 | ReadMe | done: text expander, hotstrings, options, requirements, installation tested from the beginning |
| 9 | Version 2 is the main version on GitHub | done; version 1 stays as it is and is not developed any more |
| 10 | Comparison of version 2 with version 1 | done, see section 7; confirmed by the author |
| 11 | Main branch `master` instead of `free` | done |
| 12 | Releases 4.0.0, 4.0.1 | done on 2026-12-29 |
| 13 | Language review of all texts | done, list of changes: *docs/LanguageReview.md* |
| 14 | Counter of menu positions | done, 4.1.0 |
| 15 | InputHookManager and layers | done, 4.1.0: *docs/InputHookManager.md* |
| 16 | *Shift* tapped after an automatic capital letter gives a capital diacritic (`Ś`) | done, *ShiftFunctions* 2.1.1 |
| 17 | Window *Layers configuration* instead of the menu *Sequences* | done, 4.1.0 |
| 18 | Release 4.1.0: *ReadMe*, start-up script, *InputHookManager* 1.1.1, *ShiftFunctions* 2.2.0 | done on 2026-12-30 |
| 19 | Folders *v1* and *v2*, old files in *Archive* | done on 2026-12-30 |
| 20 | *Events: styling*: own color can be typed (fault also in version 1) | done on 2026-12-31 |
| 21 | Sounds in the background, 88 piano notes instead of the frequency slider | done on 2026-12-31 |
| 22 | Sounds after the manual test: chosen note is played at once, text and tooltip show the value of each slider, clipboard delay (*F7*) can be changed again | done on 2027-01-01, sounds accepted |
| 23 | *Events: styling*: the field always shows the RGB value of the chosen color and any value can be typed there | done on 2027-01-01, accepted |
| 24 | *Events: styling*: label *HTML RGB hex values*, *Test styling preview*; *Events: signaling*: *Apply* is dimmed if there is nothing to apply | done on 2027-01-01, continued in 28 |
| 25 | *InputHookManager* 1.2.0: *Tab* and *Enter* wait until it is known if they end a triggerstring. Before, *Tab* moved to another field and the new text was written there | done on 2027-01-01, waits for the manual test |
| 26 | Menu: a position can be chosen although *Shift* from the triggerstring (e.g. `->`) is still pressed | done on 2027-01-01, waits for the manual test |
| 27 | Tests run on their own, invisible desktop: they do not take the active window away from the user any more | done on 2027-01-01 |
| 28 | The same rules for *Apply*, *Close* and *Cancel* in all tabs of *Events: signaling* and *Events: styling* and in *Layers configuration* (*ApplyClose.ahk*): *Apply* is dimmed if there is nothing to apply, *Close* asks about changed values, *Cancel* brings back the saved ones | done on 2027-01-01, waits for the manual test |
| 29 | Menu *Application*: windows *Application hotstrings* and *Application hotkeys*, both lists saved to a .txt file (*AppHot.ahk*); *Application statistics* with aligned columns and number of hotstrings; tick at *Log triggered hotstrings* | done on 2027-01-01, waits for the manual test |
| 30 | Shortcuts: *Key to trigger a definition* can be nearly any key and moved to *Shortcut (hotkey) definitions*, *Toggle triggerstring tips* removed from there (*Shortcuts.ahk*) | done on 2027-01-01, waits for the manual test |
| 31 | Main window: 7 fields for hotstrings show two lines each and do not overlap, 3 units between them; the window is higher and always fits the screen | done on 2027-01-01, waits for the manual test |
| 32 | Menus: *Hotstrings active*, *Triggerstring tips active*, *Log triggered hotstrings* and *Use InputHookManager and layers* have positions *enable* and *disable* with ticks; choosing the present state changes nothing | done, 4.1.1 |
| 33 | *Output (SendLevel) value* and *Input (MinSendLevel) value* under *Layers configuration*, dimmed and not used (always 1) if *InputHookManager* is used | done, 4.1.1 |
| 34 | ⓘ: the first click displays the description, the next one hides it; it disappears also with its window and never covers its ⓘ | done, 4.1.1 |
| 35 | *Shortcut (hotkey) definition*: field in its own row, *Left* and *Right Windows key modifier*; the same key for two functions is refused also if its modifiers were given in another order | done, 4.1.1 |
| 36 | Silent mode works again: since February 2023 (version 1) the parameter `l` was not read | done, 4.1.1 |
| 37 | Content of the repository *Hotstrings-Help* checked, updated and moved to the *ReadMe* | done on 2027-01-01 |
| 38 | Release 4.1.1 | published by the author on 2027-01-01 |
| 39 | *KeyboardAndMouseStats* connected with *InputHookManager* 1.3.0 as a program which only watches: codes of released keys, no characters, no questions | done on 2027-01-01, waits for the manual test |
| 40 | *Convert to executable (.exe)* in the menus of *Hotstrings*, *ShiftFunctions* 2.3.0 and *KeyboardAndMouseStats* (one kind: 64-bit, not compressed) | done, 4.2.0, waits for the manual test |
| 41 | The first start: one question about the location of files instead of three | done, 4.2.0, waits for the manual test |
| 42 | Excluded programs (issues 43 and 44): pause in chosen programs, single libraries with *InputHookManager*: *docs/ExcludedPrograms.md* | done, 4.2.0, accepted |
| 43 | Automatic update from the last published release: check, *Previous version*, return if something goes wrong (*Updater.ahk*) | done, 4.2.0, waits for the manual test |
| 44 | *Picture (P)*: copying to the clipboard works again, also in Paint; menu with all keys and mouse; undo after a picture does not erase text any more | done, 4.2.0, accepted |
| 45 | *Shortcut (hotkey) definition*: two boxes, *Left Win key modifier* and *Right Win key modifier*, instead of four; both = any Windows key; one of them with an empty field = this key alone | done, 4.2.0, released |
| 46 | *InputHookManager* is switched on in the new *Config.ini*. An existing *Config.ini* does not change. A faster *F10* without it is not necessary any more (decision of the author) | done, 4.3.0, waits for the manual test |
| 47 | Issue 20: menu *Configuration* → *Sort menu hotstrings by usage*, off by default. Choices are counted in the database, definitions do not change | done, 4.3.0, waits for the manual test |
| 48 | Issue 14: temporary library *OneDayOnly*, emptied each day, at each start or on request, off by default. A copy goes to the Recycle Bin first | done, 4.3.0, waits for the manual test |
| 49 | *ShiftFunctions*: excluded programs, *Exit* at the bottom of the menu, new pictures of both menus (also *KeyboardAndMouseStats*) | done, waits for the manual test |
| 50 | One autostart script of the author: *Hotstrings*, *ShiftFunctions*, *KeyboardAndMouseStats*, one after another | done, waits for the next start of Windows |
| 51 | Issue 7 (static window always on top): the function *Always on top* of *VariousFunctions* is used instead. Issue 28 (width of its columns): not planned | closed by decision of the author |
| 52 | Tips after a hotstring of another layer: after `. a` → `. A` they continue with `A` (*ap* → *api*), because they use the same text as the recognition. They are displayed directly below the message *Hotstring was triggered!*, or in the usual place if it is not displayed | done, 4.3.0 |

## 2. Repositories

- Folders of *Hotstrings*: *v2* is the present version, *v1* the older one with everything what belongs to it, *docs* documentation, *Archive* files which are not used any more. Settings, libraries, language files and logs inside of *v1* and *v2* are local and are not published.
- *Hotstrings*: `master` is the main branch, `v2-upgrade` is the branch for work. Both are always equal on GitHub. `v1-old` is the state before version 2 (commit `eecc9e8`).
- *Hotstrings-Libraries*: equal to `origin/main`; *zapp.yaml* is not tracked.
- *Hotstrings-Powershell*: has no remote. *HotstringsStartup.ps1* starts version 2 and *ShiftFunctions*, *CopyToPendrive.ps1* copies both to a pendrive. *Hotstrings.ps1* and *BuildCommercialInstaller.ps1* are for version 1 and still expect it in the main folder.
- *Hotstrings2*, *Hotstrings-Libraries2*, *Hotstrings-Libraries3*, *Hotstrings-Documentation*, *Hotstrings-Releases* are not Git repositories, so there is no history or copy on GitHub.

## 3. How long does it take to add a definition

Measured on a copy of 49 installed libraries (7 696 definitions; *S2_Personal.csv* was left out), library *AbbreviationsEnglish.csv*, original functions run outside of the application.

| Step | v1 before | v1 after fix | database |
| :--- | ---: | ---: | ---: |
| sorting of triggerstring tips | **133 s** | 0.31 s | not needed (index) |
| check of duplicates | 31–66 ms | the same | part of the query |
| List View | 61–78 ms | the same | the same |
| writing | 93–413 ms (whole file) | the same | 2.5 ms (52 ms with export of .csv) |
| tips after each pressed key | 13–16 ms | the same | 0.2–0.4 ms |

Not measured: enabling / disabling of GUI controls and the final message box, which stays open up to 10 s.

Reason of 133 s: `F_SortArrayByLength` scanned all definitions once per each possible length, up to the longest text (6 915 characters). The same sort runs at start-up, so it is probably also the reason of the long `Start-Sleep` in *HotstringsStartup.ps1*.

## 4. Bugs in v1

| Function | Problem | Status |
| :--- | :--- | :--- |
| `F_SortArrayByLength` | see above | fixed, the same order confirmed |
| `F_ChangeExistingDef` | after removing `B0` or `Z` the new options were overwritten by the old ones; correct only after restart | fixed, not tested in GUI |
| `F_AddHotstring`, `F_DeleteHotstring` | library file is deleted first and written afterwards; a crash in between loses the library | fixed in v2; open in v1 |
| `F_ModifyLV` | row is found without case sensitivity, so for `api` / `API` (option C) the wrong row may be changed and saved | fixed in v2; open in v1 |
| `F_DetermineOptions` | the first triggerstring with the same letters is taken, also from another library or with other case | open; solved by the pipeline |
| `F_MenuLogEnDis` | log is written to the folder *Library*, which does not exist, so nothing is logged | fixed in v2; open in v1 |
| `F_UnloadTriggTipsFromMemory` | hiding tips of a library removes also its definitions from memory; if the library is switched off later, its hotstrings stay active and the counter is wrong | fixed in v2; open in v1 |
| `F_AddHotstring` | if the triggerstring exists also in another library, its change creates the second copy instead of changing the existing one; probably the reason of many duplicates | fixed in v2; open in v1 |
| `F_ImportLibrary` | columns are mixed up, imported library contains `En` instead of options | fixed in v2; open in v1 |
| `F_DeleteLibrary` (menu) | library is deleted without question | fixed in v2; open in v1 |
| hotkey `F2` | `return` is missing after `Switch`, in some cases it continues to `^s` | open |
| `F_SendIsOflag` | EndChar is sent with SendLevel 0, see section 6 | open; solved by the pipeline |

Libraries: 397 triggerstrings are repeated inside of the same library. Only the first definition can work. *Orthographic.csv*, line 157 (`triangularcolonhalf/`): options begin with an invisible character (U+200D).

## 5. Database: SQLite

- Public domain, one file, no server, transactions: definition is either saved completely or not at all.
- *winsqlite3.dll* is a part of Windows 10, so nothing has to be installed or added to the .exe.
- .csv files stay as the exchange format, so *Hotstrings-Libraries* on GitHub works as before. 49 of 49 libraries are identical, byte by byte, after import and export.

Alternatives: PostgreSQL / MariaDB / Firebird need a server or additional files; DuckDB is meant for analyses, not for many small changes.

### How *HotstringsV2* uses it

- *Hotstrings.db* is next to *Config.ini*. At the first start all libraries are imported from the folder *Libraries*.
- Each change (add, change, enable, disable, delete, move, header) is saved at once as one record. Files .csv are not touched.
- Menu *Libraries* → *Save changed libraries to .csv files*: writes only libraries which were changed. A new definition is put in alphabetical order, so the file differs only in one line.
- Library files changed by an editor or Git are found at start-up or from menu *Load new and changed .csv files*. The program asks before it replaces anything. Files with errors are refused with number of the line.
- Once a day a copy *Hotstrings_backup.db* is made.
- Deletion of a library deletes also its .csv file, as before.

With all libraries (7 696 definitions, 49 libraries):

| Operation | v1 | v2 with files | v2 with database |
| :--- | ---: | ---: | ---: |
| add a definition | 133 s and a message to close | 0.7–1.5 s and a message to close | 0.19 s and a message to close |
| delete a definition | not measured | not measured | 0.15 s |
| start | not measured | about 8 s | 4–5 s |

## 6. Conflicts between instances

### Reason

`api` + `.` + space + `cat`:

1. *Hotstrings* recognizes `api.`. If a hotstring runs a function (always in this application), AutoHotkey removes from its recognizer both the triggerstring **and EndChar**. Option `Z` clears it as well.
2. The dot is sent again with SendLevel 0. Hotstrings of all instances ignore such input.
3. Whether *Hotstrings2* knows about the dot depends only on the order of hooks, so on the start-up sequence.

### Solution

Agreed on 2026-12-29, design: *docs/InputHookManager.md*. It replaces the former plan (one program with layers, *ShiftFunctions* as one of them):

- one separate program, *InputHookManager*, reads the keyboard,
- *ShiftFunctions* and *Hotstrings* are connected to it, each of them can be used alone,
- *Hotstrings*, *Hotstrings2* and *Hotstrings3* become *Layer 1*, *Layer 2* and *Layer 3* inside of one *Hotstrings*, in this order.

## 7. Conversion to v2

| File | Content | Lines |
| :--- | :--- | ---: |
| *v2/HotstringsV2.ahk* | start-up, menus, settings of the compiler | 479 |
| *v2/src/Gui.ahk* | windows, controls, styling | 8 480 |
| *v2/src/SysTray.ahk* | tray icon and menus | 993 |
| *v2/src/Engine.ahk* | hotkeys, recognition, output, undo | 2 644 |
| *v2/src/Data.ahk* | libraries: load, add, delete, import, export | 1 736 |
| *v2/src/Config.ahk* | Config.ini, languages, updates | 2 012 |
| *v2/src/Globals.ahk* | all global variables | 860 |
| *v2/lib/GuiV1.ahk*, *CmdV1.ahk* | commands which work in a different way in v2, translated one to one | 1 004 |

- The name is *HotstringsV2*, so it has its own folder *AppData\Local\HotstringsV2* and does not touch the present configuration.
- Compared with v1: the same menus (two positions more: load and save .csv files), 66 hotkeys, 12 built-in commands (`hsstats/` etc.), settings in *Config.ini* and controls in windows.
- Tested automatically: 83 unit tests and 197 steps in the whole application (add, change, enable, disable, delete, search, tips, menus, export, all buttons of configuration windows, keys, speed) and layout compared with pictures of v1. The steps call about 90 % of 420 functions. The other ones were tested with real typing, by downloads, conversion to .exe and installation, or are not used.
- Tested with real keys: *F9*, *F10*, *F11* in the main window and typing in another window after each of them.
- Tested by simulated typing with 7 700 definitions: correct down to 30 ms between keys.
- Text functions of v1 and v2 (capital letters, escape sequences, gain) compared on 7 618 definitions, each typed as `abc`, `Abc` and `ABC`: no differences.
- Hotstring menus (MSI, MCL) tested with real keys and mouse; examples 1 to 26 of *Examples_TestLib.csv* typed with real keys.
- Installation from the .zip file tested as by a new user: first start, download of 57 public libraries (10 568 definitions, about 6 s), typing, Autostart, exit, second start. Memory 28 MB without libraries, 59 MB with them.
- Known limit: at 45 ms between keys (more than 20 keys per second) 1 of 8 texts was damaged, because the key was pressed at the moment when the window with tips was created. At 70 and 100 ms all texts were correct.
- Not tested: pictures (P), more monitors.
- Keyboard shortcuts of *Active triggerstring tips* are switched off in the source code of v1 (comment), so the tab with the same name in *Events: signalling* does not change anything in both versions. To be decided: restore or remove.
- Export to .ahk creates scripts for AutoHotkey 2 (*v2/lib/AhkScript.ahk*). Tested with all 49 libraries, static and dynamic: AutoHotkey 2 loads the scripts without errors, import gives the same definitions.

With 48 libraries (7 569 definitions): start-up about 8 s, selection of the biggest library 0.55 s (measured while other tests were running).

### Found in the manual test on 2026-12-28

| Problem | Solution |
| :--- | :--- |
| No hotstring worked. *ShiftFunctions* was started before *HotstringsV2*: it takes over each key and sends it again, so *HotstringsV2* got each character twice (`aappii`). | *HotstringsV2* checks the order at start-up and restarts *ShiftFunctions*. It asks only once (*Config.ini*, `RestartShiftFunctions`). |
| At quick typing (70 ms between keys or less) characters were mixed or lost. | Tips are found with an index instead of a search through all definitions, and their window is created after a break of 30 ms. |
| Messages about missing parameters after creation of new *Config.ini*; one empty line too many. | All parameters are saved at once, text of messages corrected. |
| Keys *F8* and *Del* did not delete the selected definition (found before the second manual test). | Corrected, tested with real key messages. |
| *Config.ini* was not created in the default location if its folder already existed (also in v1). | Corrected in v2. |

### Found in the manual test on 2026-12-29 (version with database)

| Problem | Solution |
| :--- | :--- |
| Position of a hotstring menu could not be selected with keys (1 to 7, *Enter*, arrows, *Tab*), although the menu was displayed. In v1 a command without a name of control used the first control of the window, in v2 it uses the window itself, so the list was always empty. | Behaviour of v1 restored in *CmdV1.ahk*. Tested with real keys and mouse. |
| No confirmations after adding, changing, enabling / disabling and deleting of a definition: they were replaced by a tooltip. | Message boxes restored as in v1. New: moving is confirmed too, and message boxes about adding and moving list other libraries with the same triggerstring. |
| Error *Default window has no ListView* during a search. In v1 each thread had its own default window, in v2 it was common for the whole program, so the window with triggerstring tips replaced the search window in the middle of the search. | Each thread has its own default window again (*GuiV1.ahk*), which protects all windows. Functional tests run each step in a separate thread, as in reality. |
| *F10* switched all hotstrings off, but the second *F10* did not switch them on again (also in v1: function `F_SwitchHotstrings` ignored its parameter). In the small window it ended with an error. | Corrected, tested in both windows, also together with *F11*. |
| After `anything.ahk,` a second comma appeared (also in v1). Library *Fileformats* contains the exception `.ahk` (option `B0`, empty hotstring): the text is not erased, but EndChar was sent again. | EndChar is not sent again if option `B0` is applied. |
| Menu *Libraries*: position *Enable/disable triggerstring tips* was doubled. In v1 deletion of a submenu deletes also its position in the parent menu, in v2 it does not. | Position is created only once. A test checks all menus. |
| Export to .ahk created scripts which AutoHotkey 2 did not accept, import did not understand comments and escape sequences. | New module *AhkScript.ahk*. |
| `~` in names of shortcuts; help about hotstrings opened the page of AutoHotkey 1.1. | `~` is not displayed, the page of AutoHotkey 2 is opened. |
| Error *Item has no value* at quick typing (found during the test of installation): two threads destroyed the window with tips at the same time. | Windows are removed from the list before destruction, commands for destroyed windows are ignored as in v1. Stress test added. |
| *Download public libraries* downloaded nothing, because GitHub changed its web page. *Download repository version* would replace the program with the text `404: Not Found` (both also in v1). | List of files is taken from the interface of GitHub, size of files is checked. The new version is downloaded as .zip in the web browser. |
| Window *Move definition to another library*: two narrow columns, names of libraries were cut. | One column, as wide as the longest name. |
| Error message after a click with the middle mouse button on a menu, or after a number typed in other window when the static window shows a menu (found by new tests). | Corrected. |
| *Enter* could choose the position selected in the previous menu instead of the highlighted one (also in v1, found by new tests). | Position is read from the menu. |

### Found in the second manual test on 2026-12-29, and by new tests of all buttons

| Problem | Solution |
| :--- | :--- |
| *F10* still did not switch hotstrings off. *F10* is a hotkey limited to the main window, and AutoHotkey 2 passes this limit to `Hotstring()`: definitions valid everywhere were not found, and thousands of new ones, limited to the main window, were created. Tests called the function without the real key, so they did not show it. | Definitions are always valid in all windows. Tested with the real key and simulated in automatic tests. |
| For the same reason a definition added with *F9* worked only in the main window until the next start. | As above. |
| Ticks in the menu of the system tray could differ from the real state, if *F10*, *F11*, `hsdisable/`, `hstoggle/` and the configuration window were used one after another. | One common state. The test checks ticks in both menus after each combination. |
| *F10* pressed again before the message appeared (3 to 5 s with 10 000 definitions) left a part of definitions in the opposite state. | The second key is ignored until all definitions are switched. |
| Statistics: number of fired hotstrings was 0 if the log was switched off (also in v1), error in the text. | Each hotstring is counted. Text: *Application has been running for 0 h and 5 min.* |
| Windows for change of keyboard shortcuts did not open. | Corrected, all four shortcuts are tested. |
| *Events: signalling*: error after *Tooltip test* in the tab *Active triggerstring tips*; *Cancel* in the tab *Menu hotstring* did nothing (also in v1). | Corrected. |
| *Events: styling*: error after a choice of a custom color for two tooltips (in v1 the color was ignored); custom colors were not displayed after opening of the window; after a change of the tab the answer *Yes* saved always the first tab, and *No* did not restore colors (also in v1). | Corrected, each tab is tested. |
| 9 texts were missing in *English.txt*, so parts of messages were empty (also in v1), and 31 new texts could not be translated. | All texts are in the file. Texts missing in a file of an older version are displayed in English. |

### Found in the third manual test on 2026-12-29

| Problem | Solution |
| :--- | :--- |
| Ticks at *Suspend Hotstrings and all tips* and *Suspend all tips* meant "suspended" (as in v1), which looked like the opposite of the real state. | New names: *Hotstrings active* (*F10*) and *Triggerstring tips active* (*F11*). A tick means that it works. Ticks are also correct after the start and after changes by `hstoggle/`, the shortcut and the configuration window. |
| *F11* pressed after *F10* informed that tips are active, but they were not displayed (also in v1). | Tips are displayed, although hotstrings are suspended. |

### Language review

All 159 message boxes, menus, labels and descriptions under ⓘ were read; 234 texts were changed and 12 added, see *docs/LanguageReview.md*. Found at the same time and corrected:

- Two messages displayed source code instead of a text, one displayed *A&pplication* (also in v1).
- The built-in help (`hstoggle/`), the place of library files, and the ranges of sound and timeout were described incorrectly.
- If the script could not make a copy of itself before a change of encoding, it could delete the original file (also in v1). Now it stops first.
- *English.txt* was written up to three times into the same file. Now it is written again only if the texts of the application change, and the previous file is kept as *English.old*. Translations in other files stay valid, because names of texts (left side) have not changed.
- 174 texts which were not used any more (license keys, moving of folders etc.) were removed from the language file. A test keeps it clean.
- Texts in columns are aligned in each language and on each scale of the screen.

### Counter of menu positions

Next to the list of libraries: `0 / 7701 / 7706`, that is definitions in the selected library / all loaded definitions / all loaded definitions together with positions of all menus. The third number grows by 6 after adding a menu with 5 positions: 1 definition and 5 positions.

- All numbers are updated after selection of a library, adding, changing, moving, deleting, import, and switching of libraries. A test checks them after each of 119 steps in the application.
- After *Clear (F5)* the first number is 0. Before, it kept the value of the previous library, and in the small window the old library stayed in the table of the large one (also in v1).
- The longest numbers fit in both windows with each font and size (5 combinations were tested).

## 8. Next steps

1. Everyday work with 4.3.0, also after sleep of the computer.
2. Release 4.3.0.

All requests from GitHub are done or closed. There are no open ideas.

## 9. Tests

- `powershell -ExecutionPolicy Bypass -File v2\tests\RunAll.ps1`: libraries, database, import and export of .ahk, pipeline, order of programs.
- `powershell -ExecutionPolicy Bypass -File v2\tests\app\RunApp.ps1`: the whole application in an isolated copy (Python 3 is necessary). With `-Steps steps_pictures.ahk` it creates pictures of windows, with `-Steps steps_windows.ahk`, `steps_styling.ahk`, `steps_colors.ahk`, `steps_close.ahk`, `steps_close_styling.ahk`, `steps_apphot.ahk` and `steps_menus.ahk` it presses all buttons and keys, with `-Steps steps_main.ahk` it checks that no controls of the main window overlap, with `-Steps steps_silent.ahk` it starts the application in silent mode, with `-Steps steps_start.ahk` and `steps_start_app.ahk` it checks the first start, with `-Steps steps_speed.ahk` it measures time, with `-Steps steps_net.ahk` it tests downloads.

They do not use the keyboard and only read the libraries.

Rules for a reported fault, after two faults (sounds, colors) which the tests did not find:

1. The expected behaviour is written down first, in the words of the person who reported the fault. If something is not clear, ask.
2. The test starts from the same state as in the report, e.g. the window just after opening, and only does what a user can do: click, choose, type.
3. The test has to fail before the repair with the same symptom as in the report.
4. The result is compared with an independent source, not with the same table or function as in the program.
5. At the end a picture of the window is compared with the picture from the report.
6. A rule given for one window is checked in all similar windows with one common list of rules, see *steps_close.ahk*.
7. Tests must not disturb the user, who may be typing: they run on an invisible desktop (*OnOwnDesktop.ahk*). Tests with real keys start only if nobody has used the keyboard and the mouse for 20 s.
