# Design: excluded programs

State: **approved by the author on 2027-01-01, done in version 4.2.0.** Requests: issues 43 and 44 on GitHub. How to use it: [ReadMe](../README.md#excluded-programs).

## 1. What the users want

| Issue | Request | Example |
| :--- | :--- | :--- |
| 44 | In some programs nothing should be replaced. It should happen automatically when the program becomes active, and end when it is left. | Games, which read each key. Also remote desktops, where another copy of *Hotstrings* may run, and password managers. |
| 43 | In some programs a single library should not work. | *LaTeX* symbols only in a LaTeX editor, *Unicode* symbols everywhere else. |

Before, the only way was *F10* (3 to 5 s with 10 000 definitions) or *Enable/disable libraries*, both by hand.

## 2. What the user sees

New position *Configuration* → *Excluded programs…*, a window with a list of rules:

| On | Program | Title of the window contains | What does not work there |
| :---: | :--- | :--- | :--- |
| ☑ | *game.exe* | | everything |
| ☑ | *mstsc.exe* | | everything |
| ☑ | *chrome.exe* | *My Bank* | everything |
| ☑ | *texstudio.exe* | | *Mathematical*, *PhysicsHotstrings* |

- *Add…* shows programs which are running now, with their names, so nobody has to know the name of the .exe file. Any other name can be typed.
- *Title* is optional. It is necessary for web pages, because all of them belong to the same program.
- *Apply*, *Close* and *Cancel* work as in the other windows with settings.
- In an excluded program there are no replacements, no tips, no menus and no sounds. Commands (`hssuspend/` etc.) and shortcuts do not work either. The tooltip of the icon next to the clock says *HotstringsV2: paused in game.exe*.
- Without any rule everything works as today, and nothing is checked.

## 3. How it works

```
 another window becomes active
        |
        v
 name of the program + title  -->  is there a rule?  --no-->  everything works
        |
       yes
        +-- "everything"  -->  Hotstrings pauses until the window is left
        +-- libraries     -->  their definitions are skipped
```

- Windows itself informs about a change of the active window (`SetWinEventHook`), so usually nothing has to be checked at each key. With *InputHookManager* the window is also checked with each character: somebody may type at once, before the message of Windows comes.
- The title of a window may change without a change of the window, so it is checked twice in a second, but only if the active program has a rule with a title.
- **Everything:** in both modes the same as the pause which is already used in the window *Search*: immediate, without switching of 10 000 definitions. There may be two reasons for a pause at the same time (*Search* and an excluded program), so it ends only when both are over.
- **Single libraries, with *InputHookManager*:** *Hotstrings* recognizes triggerstrings itself, so it skips definitions of these libraries. Immediate. If the same triggerstring is in several libraries, all of them are remembered, and the last one which is not skipped is used.
- **Single libraries, without *InputHookManager*:** AutoHotkey recognizes triggerstrings and erases them before *Hotstrings* is asked. Each definition of such a library would need its own condition (`HotIf`), created again after each change of the rules. Possible, but slower and more complicated.
- Rules are kept in *Config.ini*, section *ExcludedPrograms*.

## 4. Limits

- Keys still go through the keyboard hook, they are only not used. A game which forbids such programs at all needs *Hotstrings* to be closed.
- Programs from Microsoft Store have a common name, *ApplicationFrameHost.exe*. The real name has to be read from a window inside.
- *ShiftFunctions* has its own list since version 2.3.0. *KeyboardAndMouseStats* only counts keys and does not need one.

## 5. Decisions of the author (2027-01-01)

1. Commands like `hssuspend/` do not work in an excluded program. It is described in the *ReadMe*.
2. Single libraries can be chosen only if *InputHookManager* is used.
3. There is also the opposite rule: a library works only in chosen programs.
4. *ShiftFunctions* does not know these rules. Done later: since version 2.3.0 it has its own list, in its configuration file. The code of the rules is common (*ExcludedPrograms.ahk*).

## 6. Tests

| File | Content |
| :--- | :--- |
| *Test_ExcludedPrograms.ahk* | Rules: cases from both requests, saving and loading |
| *Test_Layers.ahk* | The same triggerstring in two libraries |
| *steps_excluded.ahk* | Pause, titles of pages, *Alt + Tab*, both windows, two real programs |
| *steps_layers.ahk* | Single libraries: another text and other tips in another program |
| *steps_close.ahk* | Buttons *Apply*, *Close* and *Cancel* as in the other windows |
