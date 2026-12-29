# Design: InputHookManager and sequences of Hotstrings

State: **approved by the author on 2026-12-29**. Step 1 is accepted. Step 2 is ready for the manual test (section 13). Planned version: 4.1.0.

## 1. What it solves

| Today | In 4.1.0 |
| :--- | :--- |
| *Hotstrings*, *Hotstrings2*, *Hotstrings3* and *ShiftFunctions* read the keyboard separately. The result depends on the order in which they were started. | One program reads the keyboard and keeps the order. |
| `api. cat` gives *Application Programming Interface. cat*, because the dot is lost for *Hotstrings2*. | *Application Programming Interface. Cat* |
| Three copies of *Hotstrings* have to be installed, configured and started with pauses. | One *Hotstrings* with sequences. |
| *ShiftFunctions* blocks each letter and sends it again. | Letters go directly to the screen. |

## 2. Decisions of the author (2026-12-29)

1. The manager is a separate small program, **InputHookManager**. It starts and closes automatically, without its own installation.
2. It has no icon next to the clock. It displays a message only if something goes wrong.
3. *ShiftFunctions* stays a separate project and becomes one of the programs connected to the manager. Its repository may be changed for this purpose. It works alone, as today, until the new version is accepted.
4. The manager has its own repository and the MIT license.
5. Order of sequences: *Hotstrings1*, *Hotstrings2*, *Hotstrings3*.
6. Code of the manager is kept in a separate file. *ReadMe* explains the architecture and why there is no icon (draft in section 10).
7. *KeyboardAndMouseStats* may be connected in future, so the design has to be ready for it.

## 3. Architecture

```
            keyboard
               |
      InputHookManager  ------>  KeyboardAndMouseStats (future: only watches)
               |
               |  asks, one after another, if they are running:
               |
               +-- 1. ShiftFunctions
               |
               +-- 2. Hotstrings
               |         Hotstrings1 -> Hotstrings2 -> Hotstrings3
               |
            screen
```

| Program | What it does | What it does not do any more |
| :--- | :--- | :--- |
| **InputHookManager** | Reads the keyboard. Remembers the last typed text. Asks connected programs in fixed order. Writes corrections to the screen. | |
| **ShiftFunctions** | Decides: letter + *Shift* gives `ą`; *Shift* + letter gives a capital; 3 x *Shift* switches Caps Lock. | Does not read, block or send keys. |
| **Hotstrings** | Recognizes triggerstrings in all sequences. Displays tips, menus, windows. Keeps the database. | Does not use recognition of AutoHotkey and its own InputHook. |

Each of them can be used without the other one: *InputHookManager* + *ShiftFunctions*, *InputHookManager* + *Hotstrings*, or all together.

### Two kinds of connection

| Kind | For | How it works |
| :--- | :--- | :--- |
| **Answers** | *ShiftFunctions*, *Hotstrings* | The manager asks and waits for an answer: *nothing*, or *replace the last n characters with this text*. |
| **Watches** | *KeyboardAndMouseStats* | The manager only informs about keys and does not wait, so a watching program can never slow down typing. |

### Several hooks at the same time

How Windows handles them ([documentation](https://learn.microsoft.com/en-us/windows/win32/winmsg/about-hooks)):

- Each program has at most one keyboard hook here. All *InputHook* objects, hotkeys and hotstrings of one AutoHotkey program use the same one.
- Hooks are a queue, not a race. The program which installed its hook as the last one gets each key as the first one. The next program gets it after the previous one has finished.
- Each program can pass the key on or block it. If it blocks the key, the next programs do not see it at all.
- A slow program delays all next ones, and the letter on the screen too. If it does not answer in time (at most 1 s), Windows removes its hook **without any message**.

Measured with three programs, started in the order 1, 2, 3:

| Time after pressing the key | third | second | first |
| :--- | ---: | ---: | ---: |
| All are fast | 0.08 ms | 0.16 ms | 0.23 ms |
| The third one is slow (40 ms) | 1 ms | 41 ms | 42 ms |

So there is no race for the key. The race begins one step later:

1. **Reaction.** A program notices the key, passes it on, and only then prepares its answer. If two programs answer to the same key, both send texts at the same time, and nobody decides about the order.
2. **Sent texts are keys, too.** They go through the hooks of all programs again. Each program has to guess what to ignore: this is the reason for *SendLevel* and *MinSendLevel*, and this is how the dot in `api. cat` was lost.
3. **The order changes** with each restart of one of the programs.
4. **Slower output.** If another AutoHotkey program has a hook, `SendInput` cannot protect the sent text from keys pressed at the same time.

*InputHookManager* solves 1 to 3 for connected programs: one hook, one program which writes, fixed order. Other programs with hooks can stay, e.g. *KeyboardAndMouseStats*, because it only watches. Rules which follow from it:

- the manager only notes the key in its hook, all work is done later, so Windows never has to wait for it,
- it installs its hook again after unlocking of Windows and after sleep, because a removed hook gives no message (step 2),
- it waits with a correction until the key is on the screen. A program is informed about a key **before** the key has passed hooks of other programs, so a correction sent at once would overtake it. Windows marks the key as pressed only after all hooks have finished, and this is what the manager checks (at most 40 ms).

## 4. Safety

A program which reads the keyboard must never be able to block it.

1. **Keys go directly to the screen**, corrections follow. If the manager stops working, ordinary typing works.
2. **Keys are held back only if it is necessary**:

   | Situation | Which keys | How long |
   | :--- | :--- | :--- |
   | *Shift* was tapped, the next letter has to be a capital | one letter | until the answer |
   | Menu with hotstrings is open | *1* to *7*, arrows, *Tab*, *Enter*, *Esc* | until the menu is closed |
   | A text is being replaced | all | until the text is written, then they are written in the right order |

3. **Limited waiting.** If a program does not answer in 100 ms, the key continues without it. A program which does not answer 3 times in succession is disconnected, and a message is displayed.
4. **Only the manager writes** to the screen, so texts of two programs cannot be mixed.
5. **Restart.** If the manager is closed unexpectedly, connected programs start it again.
6. **Nothing is saved.** The manager keeps the last 200 characters in memory only. They are forgotten after a mouse click, after arrows, *Home*, *End* etc., and after a change of the window.

Measured time of one question to another program: 0.03 ms, two programs one after another: 0.06 ms, a program which is busy: 31 ms, at most 47 ms. Fast typing means 30 ms or more between keys.

## 5. Sequences

- Each sequence has a name, a switch on / off and its own libraries. By default: *Hotstrings1*, *Hotstrings2*, *Hotstrings3*. Names can be changed.
- They are configured in a new menu *Configuration* → *Sequences*. A library belongs to one sequence. The database is already prepared for it.
- Settings of a sequence: triggerstring tips on / off. All other settings are common. Of 93 settings in the present three programs only 9 are different: 2 levels and 3 shortcuts, which are not necessary any more, and 4 settings of tips.
- A replaced text cannot trigger its own sequence again, but it can trigger the next ones.
- All sequences see **one common text**: exactly what is on the screen.

### Why the common text is necessary

Simulated with the real libraries (7 588 + 142 + 6 definitions), no keyboard was used:

| Typed | Order 1, 2, 3 without the common text | Order 1, 2, 3 with the common text |
| :--- | :--- | :--- |
| `api. cat` | API. Cat | API. Cat |
| `np. cat` (exception) | np. cat | np. cat |
| `yes[ cat] dog` (`[` gives `!`, `]` gives `?`) | yes! cat? dog | **yes! Cat? Dog** |
| `api[ cat` | API! cat | **API! Cat** |

Without it *Hotstrings2* sees `[`, because *Hotstrings3* changes it into `!` later, so the capital letter is lost. Compared with the former order 3, 1, 2 in 516 texts: 173 differences without the common text, 1 with it (`nonbreakinghyphen/---cat`, an artificial example).

Time of recognition of one key in all three sequences: 0.1 to 0.25 ms.

## 6. Start and end

1. *Hotstrings* or *ShiftFunctions* starts. If the manager is not running, the program starts it.
2. The program connects: *I am Hotstrings, I answer, my position is 2*.
3. The order of start does not matter. A program can be closed and started again at any time.
4. The manager closes itself 5 s after the last program was disconnected.
5. Both programs contain a copy of the manager. If a program contains a newer one than the running one, the older one is replaced.
6. All programs have to run with the same rights. Windows does not let an ordinary program talk to one which was run as administrator.

## 7. Files and repositories

| Where | What |
| :--- | :--- |
| Repository *InputHookManager* (new, MIT) | *InputHookManager.ahk*: the program. *InputHookClient.ahk*: connection for other programs. Tests, *ReadMe*. |
| *Hotstrings*, folder *v2/InputHookManager* | Copy of both files. A test checks that it is the same as in the repository. |
| *ShiftFunctions*, folder *InputHookManager* | The same. |

A copy is necessary, because a .zip file from GitHub does not contain files of other repositories. An executable file contains the manager as well: *HotstringsV2.exe* starts itself once more with the parameter `/script *INPUTHOOKMANAGER.AHK`.

License: MIT allows the use in *Hotstrings* (MIT) and in *ShiftFunctions* (GPL). Code from *ShiftFunctions* cannot be copied to the manager.

## 8. What the user will see

| | Change |
| :--- | :--- |
| Windows, menus, shortcuts, `hs...` commands, sounds, log, statistics, undo | none |
| Menu *Configuration* | new position *Sequences* |
| List of libraries, window *Move definition* | shows also the sequence |
| Icons next to the clock | one *Hotstrings* instead of three |
| Settings *SendLevel* and *MinSendLevel* | remain for other scripts, not necessary for own sequences |

**Switch.** Until 4.1.0 is accepted, the menu *Configuration* → *Sequences* contains *Use InputHookManager*. It is off at first, and then everything works as in 4.0.1. It can be switched back at any time.

## 9. Order of work

Each step ends with a manual test by the author. The next one starts after acceptance.

| Step | Content | Checked by |
| ---: | :--- | :--- |
| 1 | Sequences inside of *Hotstrings*, with the switch. Libraries of *Hotstrings2* and *Hotstrings3* are added. The code of the manager is already in its own file, but it still runs inside of *Hotstrings*. | Unit tests; all definitions typed with real keys, results compared with recognition of AutoHotkey |
| 2 | *InputHookManager* as a separate program, *Hotstrings* is connected | Tests of safety: a program is busy, stops answering, is closed in the middle of typing; the manager is closed |
| 3 | *ShiftFunctions* is connected (separate branch of its repository) | Its present tests; all functions with and without *Hotstrings* |
| 4 | *ReadMe*, *HotstringsStartup.ps1*, release 4.1.0 with the counter of menu positions | Installation from the beginning |
| later | *KeyboardAndMouseStats* as a watching program | |

### Known difficulties

- **Recognition.** AutoHotkey has recognized triggerstrings until now. Own recognition has to give the same results for each option. This is the biggest part of the work.
- **An error in AutoHotkey**, found during the simulation: `RegExMatch` never ends if it starts in the middle of an emoji, e.g. 🤦. The planned recognizer has to avoid it. The present version is not affected, because it does not use this recognizer.
- **Commands which move the cursor**, e.g. `{Left 5}`: the position of the cursor is not known any more, so the common text is forgotten after them.

## 10. Draft for the ReadMe

> ### How Hotstrings reads the keyboard
>
> *Hotstrings* does not read the keyboard itself. A small helper program does it: **InputHookManager**.
>
> `keyboard → InputHookManager → ShiftFunctions (if you use it) → Hotstrings → screen`
>
> **Why a separate program?** If several programs change what you type, somebody has to decide who is the first one. Without it the result depends on the order in which they were started.
>
> **Do I have to install it?** No. It is a part of *Hotstrings* and of *ShiftFunctions*. It starts with the first of them and closes after the last one.
>
> **Why does it have no icon?** There is nothing to set in it. All settings are in *Hotstrings* and *ShiftFunctions*. You can see it in the *Task Manager*. It displays a message only if something goes wrong.
>
> **Is it safe?** Each key goes directly to your program, and only then *Hotstrings* corrects the text if necessary. So if *InputHookManager* stopped working, you could still type. It keeps the last 200 characters in memory to recognize abbreviations. It does not save them and does not send them anywhere.
>
> **Can I use only one of them?** Yes, *ShiftFunctions* without *Hotstrings* and the other way round.

## 11. Confirmed by the author on 2026-12-29

1. One common text for all sequences.
2. Libraries are assigned to sequences, and only tips have separate settings for each sequence. To be checked in practice.
3. The switch *Use InputHookManager*, off at first.
4. The repository [InputHookManager](https://github.com/mslonik/InputHookManager) was created by the author.

## 12. Step 1: how to test it

1. Exit *Hotstrings*, *Hotstrings2* and *Hotstrings3* (version 1).
2. Copy .csv files of *Hotstrings2* and *Hotstrings3* to the folder *Libraries* of *HotstringsV2*. **Do not overwrite a file with the same name**: rename the new one first, e.g. *Exceptions.csv* to *S3_Exceptions.csv*. Then menu *Libraries* → *Load new and changed .csv files*, answer *Yes*.
3. Menu *Configuration* → *Sequences* → *Use InputHookManager*. The application is reloaded.
4. Menu *Configuration* → *Sequences* → *2. Hotstrings2*: choose libraries which belong to it. The same for *3. Hotstrings3*. A library which is not chosen anywhere belongs to *Hotstrings1*.
5. Type `api. cat`, `np. cat`, `yes[ cat] dog`.

To go back, choose *Use InputHookManager* once more. Everything works as before.

Results of tests on 2026-12-29:

| Test | Result |
| :--- | :--- |
| All 7 643 enabled definitions typed in a simulation | all recognized |
| 27 texts with all options and output functions, typed with real keys (40 ms), compared with AutoHotkey | the same (1 difference is intended: a definition of the third sequence) |
| 8 texts with sequences, menus and exceptions, real keys, 40 ms and 15 ms between keys | all correct |
| Very fast typing, 12 ms between keys, 3 times | *InputHookManager* 3 correct, AutoHotkey 2 correct |
| Everything with the switch off | the same as in 4.0.1 |

Not tested yet: function *Picture (P)*, everyday work.

### Together with ShiftFunctions

Found by the author: `jest. `, *Shift* tapped, `s`, *Shift* tapped gave `jest. świeca` instead of `jest. Świeca`. There were two reasons:

1. *ShiftFunctions* forgot the tapped *Shift* if the previous key (here: space) was released after it, which is usual in fast typing. Corrected in *ShiftFunctions* 2.1.1.
2. Then the letter became a capital because of the library *S2_FirstCapital*, but *ShiftFunctions* was not informed about it and still remembered the small `s`. In version 1 it was informed, because *Hotstrings2* had *SendLevel* = 2. Now it does not depend on this setting:

| *InputHookManager* | How *ShiftFunctions* is informed about the last letter |
| :--- | :--- |
| off | As in version 1: the last letter is sent with level 2. New: it works also for *ShiftFunctions.ahk*, not only for *ShiftFunctions.exe*. |
| on | By a Windows message, nothing is sent twice. Requires *ShiftFunctions* 2.1.1. It will be replaced by the connection in step 3. |

Known limit: if the letter was changed into a capital automatically and *Shift* is tapped in less than about 0.08 s after it, the result can still be wrong, because two programs write at the same time. Step 3 removes it.

Differences in step 1:

- Exceptions without a text, e.g. `np.`, do not display the tooltip *Hotstring was triggered!* and are not counted.
- *F10* switches immediately, because definitions do not have to be registered in AutoHotkey one by one.
- The sequence is not displayed in the list of libraries yet, only in the menu.

## 13. Step 2: InputHookManager as a separate program

Repository: [InputHookManager](https://github.com/mslonik/InputHookManager). *Hotstrings* contains a copy of its two files in the folder *v2/InputHookManager*.

### What is different from the design

| Design | Now | Why |
| :--- | :--- | :--- |
| The manager remembers the last 200 characters. | It keeps only keys which are not handled yet. *Hotstrings* remembers the text. | Less data in the program which reads the keyboard. |
| A program which does not answer 3 times is disconnected and a message is displayed. | It still gets all keys. If a triggerstring is recognized late, everything typed after it is erased and written again. The program is disconnected after 5 s, and it is connected again when it answers. | Computers stop for a moment sometimes. A hotstring must not be lost because of it. |
| Keys for a menu are held until the menu is closed. | *Hotstrings* has to confirm every second that the menu is still displayed, otherwise keys are released after 3 s. | Found with real keys: a fault left text blocked without a time limit. |
| - | A connected program closes a manager which hangs. | A gap in the design: nobody would release held keys. |
| *Hotstrings* does not use any keyboard hook. | It still has one for its shortcuts (*F1* to *F12*, `hsstats/` etc.). It does not block or change letters. | They are standard hotkeys of AutoHotkey. |
| *ShiftFunctions* may be started at any time. | From step 3. Until then it has to be started after the manager, so *Hotstrings* restarts it if necessary. | It still has its own hook. |

### Results of tests on 2026-12-30

| Test | Result |
| :--- | :--- |
| Automatic tests of the manager | 34 of logic, 19 of connection between two programs: all passed |
| Time from the key to the program | 0.1 ms typical |
| 27 texts with all options and output functions, real keys | the same as AutoHotkey (1 difference is intended) |
| 9 texts with sequences, menus and exceptions, real keys, 40 ms between keys | all correct |
| *Hotstrings* stops for 0.15 s, 0.4 s, 1.2 s during typing | all texts correct |
| Very fast typing, 12 ms between keys, 3 times | *InputHookManager* 3 correct, AutoHotkey 0 correct |
| *Hotstrings* hangs | typing works at normal speed, message after 5 s, everything works again when it answers |
| *Hotstrings* hangs or is closed in the middle of a replacement | held keys appear after 3 s or at once, none is lost |
| Manager is closed during typing | no key is lost, replacement works again after 1 s |
| Manager hangs when it holds keys | replaced after 6 s; keys pressed in this time can be lost |
| Together with *ShiftFunctions* 2.1.1 | all correct, also `. s` + *Shift* at 60 ms per key: the former limit of 80 ms does not exist any more |
| Text with 6 000 characters | written once and completely, also if it takes 18 s |
| Executable file | the manager is started from the same file |

Known limit until step 3: *ShiftFunctions* sends each letter again. If you type during the writing of a long text, it can release *Shift* in the middle of it, so one character may be wrong, e.g. `.` instead of `>`.

Not tested yet: sleep of the computer, function *Picture (P)*, everyday work.

### How to test it

1. Reload *Hotstrings* (tray menu → *Reload*). *Use InputHookManager* stays switched on. *ShiftFunctions* is restarted automatically.
2. Open the *Task Manager* → *Details*: there is one more *AutoHotkey64.exe*. In the tab *Processes* it is called *AutoHotkey*.
3. Type as usual: `api. cat`, `np. cat`, `yes[ cat] dog`, `Ala. s` + *Shift*, menus, undo, *F10*.
4. Type a long text quickly.
5. Lock Windows (*Win + L*), unlock it, type `api. cat`. The same after sleep of the computer.
6. Exit *Hotstrings*. After 5 s the additional *AutoHotkey64.exe* disappears.
7. For the curious: close the additional *AutoHotkey64.exe* in the *Task Manager*. Typing works, and about 1 s later hotstrings work again.
