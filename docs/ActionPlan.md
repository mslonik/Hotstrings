# Action plan: Hotstrings for AutoHotkey 2.x

State on 2026-12-28, branch `v2-upgrade` (based on `free`).

## 1. Status

| No. | Task | Status |
| --: | :--- | :--- |
| 1 | Repositories checked against remotes | done, see section 2 |
| 2 | Analysis of v1 code, list of bugs | done, see section 4 |
| 3 | Measurement of adding a definition | done, see section 3 |
| 4 | v1: slow sort, wrong options after edit | fixed in *Hotstrings.ahk* |
| 5 | Database + import / export of .csv | done, *v2/lib/HotstringStore.ahk*, *v2/HotstringsDb.ahk* |
| 6 | One recognizer with layers | logic done and tested, *v2/lib/Pipeline.ahk*; not connected to keyboard |
| 7 | Conversion of *Hotstrings.ahk* to v2 | done, *v2/HotstringsV2.ahk*; manual test in progress, see section 7 |
| 8 | ReadMe: requirements, building of .exe, screenshots | done |
| 9 | Manager of instances, connected to the database and the pipeline | not started |

## 2. Repositories

- *Hotstrings*: `free` is equal to `origin/free`. Local `master` follows `origin/master`, which does not exist any more.
- *Hotstrings-Libraries*: equal to `origin/main`; *zapp.yaml* is not tracked.
- *Hotstrings-Powershell*: has no remote; *HotstringsStartup.ps1* has a not committed change (sleep 10 s → 15 s).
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
| `F_AddHotstring`, `F_DeleteHotstring` | library file is deleted first and written afterwards; a crash in between loses the library | open; solved by the database |
| `F_ModifyLV` | row is found without case sensitivity, so for `api` / `API` (option C) the wrong row may be changed and saved | open; solved by the database |
| `F_DetermineOptions` | the first triggerstring with the same letters is taken, also from another library or with other case | open; solved by the pipeline |
| `F_MenuLogEnDis` | log is written to the folder *Library*, which does not exist, so nothing is logged | fixed in v2; open in v1 |
| `F_UnloadTriggTipsFromMemory` | hiding tips of a library removes also its definitions from memory; if the library is switched off later, its hotstrings stay active and the counter is wrong | open in both; solved by the database |
| hotkey `F2` | `return` is missing after `Switch`, in some cases it continues to `^s` | open |
| `F_SendIsOflag` | EndChar is sent with SendLevel 0, see section 6 | open; solved by the pipeline |

Libraries: 397 triggerstrings are repeated inside of the same library. Only the first definition can work. *Orthographic.csv*, line 157 (`triangularcolonhalf/`): options begin with an invisible character (U+200D).

## 5. Database: SQLite

- Public domain, one file, no server, transactions: definition is either saved completely or not at all.
- *winsqlite3.dll* is a part of Windows 10, so nothing has to be installed or added to the .exe.
- .csv files stay as the exchange format, so *Hotstrings-Libraries* on GitHub works as before. 49 of 49 libraries are identical, byte by byte, after import and export.

Alternatives: PostgreSQL / MariaDB / Firebird need a server or additional files; DuckDB is meant for analyses, not for many small changes.

## 6. Conflicts between instances

### Reason

`api` + `.` + space + `cat`:

1. *Hotstrings* recognizes `api.`. If a hotstring runs a function (always in this application), AutoHotkey removes from its recognizer both the triggerstring **and EndChar**. Option `Z` clears it as well.
2. The dot is sent again with SendLevel 0. Hotstrings of all instances ignore such input.
3. Whether *Hotstrings2* knows about the dot depends only on the order of hooks, so on the start-up sequence.

### API between processes or one process?

API is possible, but more complicated: each key would have to wait for answers of the other processes, and one process would have to read the keyboard and decide about the order anyway.

Decision (2026-12-28, to be verified in practice): a **manager** with any number of instances inside of one program. Each instance has a name, libraries, priority and on / off switch. Technically it is **one process with layers in fixed order**, all definitions in one database, column `layer`:

`key → ShiftFunctions → layer 3 (keys, e.g. [ → !) → layer 1 (texts) → layer 2 (first capital) → screen`

- Each layer sees the text after the previous one, together with EndChar.
- EndChar may begin the next triggerstring, but the replaced text cannot trigger its own layer again.
- `S1` / `S2` definitions trigger the next layers, as now with SendLevel.
- *FirstCapitalExceptions* work also for text created by another hotstring.

Confirmed by tests: `api. cat` → `Application Programming Interface. Cat`, `np. cat` stays, `api[ cat` → `Application Programming Interface! Cat`.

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
- Tested automatically: 77 steps in the whole application (add, change, enable, disable, delete, search, tips, menus, export, all windows) and layout compared with pictures of v1.
- Tested by simulated typing with 7 700 definitions: correct down to 30 ms between keys.
- Not tested: hotkeys, clipboard output (CL, MCL), pictures (P), updates from GitHub, import from .ahk, change of language, more monitors.
- Export to .ahk still creates scripts for AutoHotkey 1.1.

With 48 libraries (7 569 definitions): start-up about 8 s, selection of the biggest library 0.55 s (measured while other tests were running).

### Found in the manual test on 2026-12-28

| Problem | Solution |
| :--- | :--- |
| No hotstring worked. *ShiftFunctions* was started before *HotstringsV2*: it takes over each key and sends it again, so *HotstringsV2* got each character twice (`aappii`). | *HotstringsV2* checks the order at start-up and restarts *ShiftFunctions*. It asks only once (*Config.ini*, `RestartShiftFunctions`). |
| At quick typing (70 ms between keys or less) characters were mixed or lost. | Tips are found with an index instead of a search through all definitions, and their window is created after a break of 30 ms. |
| Messages about missing parameters after creation of new *Config.ini*; one empty line too many. | All parameters are saved at once, text of messages corrected. |
| *Config.ini* was not created in the default location if its folder already existed (also in v1). | Corrected in v2. |

## 8. Next steps

1. Manual test of *HotstringsV2* in everyday work. Exit *Hotstrings*, *Hotstrings2* and *Hotstrings3* first, otherwise texts are replaced twice.
2. Database instead of arrays and .csv files: faster adding, no loss of files, correct work of `api` / `API`.
3. Manager: window with instances, their libraries, order and interactions; connection of the pipeline to the keyboard; *ShiftFunctions* as one of instances.
4. Release; *HotstringsStartup.ps1* reduced to one program.

## 9. Tests

- `powershell -ExecutionPolicy Bypass -File v2\tests\RunAll.ps1`: libraries, database, pipeline, order of programs.
- `powershell -ExecutionPolicy Bypass -File v2\tests\app\RunApp.ps1`: the whole application in an isolated copy (Python 3 is necessary). With `-Steps steps_pictures.ahk` it creates pictures of windows.

They do not use the keyboard and only read the libraries.
