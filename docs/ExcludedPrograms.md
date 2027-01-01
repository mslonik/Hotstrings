# Design: excluded programs

State: **proposal of 2027-01-01, waits for decisions of the author** (section 6). Nothing is implemented yet. Requests: issues 43 and 44 on GitHub.

## 1. What the users want

| Issue | Request | Example |
| :--- | :--- | :--- |
| 44 | In some programs nothing should be replaced. It should happen automatically when the program becomes active, and end when it is left. | Games, which read each key. Also remote desktops, where another copy of *Hotstrings* may run, and password managers. |
| 43 | In some programs a single library should not work. | *LaTeX* symbols only in a LaTeX editor, *Unicode* symbols everywhere else. |

Today the only way is *F10* (3 to 5 s with 10 000 definitions) or *Enable/disable libraries*, both by hand.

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
- In an excluded program there are no replacements, no tips, no menus and no sounds. The tooltip of the icon next to the clock says *Hotstrings: paused in game.exe*.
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

- Windows itself informs about a change of the active window (`SetWinEventHook`), so nothing has to be checked at each key.
- **Everything:** in both modes the same as the pause which is already used in the window *Search*: immediate, without switching of 10 000 definitions.
- **Single libraries, with *InputHookManager*:** *Hotstrings* recognizes triggerstrings itself, so it skips definitions of these libraries. Immediate.
- **Single libraries, without *InputHookManager*:** AutoHotkey recognizes triggerstrings and erases them before *Hotstrings* is asked. Each definition of such a library would need its own condition (`HotIf`), created again after each change of the rules. Possible, but slower and more complicated.
- Rules are kept in *Config.ini*, section *ExcludedPrograms*.

## 4. Limits

- Keys still go through the keyboard hook, they are only not used. A game which forbids such programs at all needs *Hotstrings* to be closed.
- Programs from Microsoft Store have a common name, *ApplicationFrameHost.exe*. The real name has to be read from a window inside.
- *ShiftFunctions* and *KeyboardAndMouseStats* do not know these rules.

## 5. Steps

| Step | Content | Tests |
| --: | :--- | :--- |
| 1 | Rules in *Config.ini*, pause in chosen programs, tooltip of the icon (issue 44) | Rules with simulated windows; two real windows, one of them excluded |
| 2 | Window *Excluded programs* | All buttons, *Apply*, *Close*, *Cancel* |
| 3 | Single libraries with *InputHookManager* (issue 43) | Two libraries with the same triggerstring, different in two programs |
| 4 | *ReadMe*, release | |

## 6. Questions to the author

1. **Commands** like `hssuspend/`: should they work in an excluded program? Proposal: no, because nothing should be written there. The icon next to the clock works everywhere.
2. **Single libraries without *InputHookManager*:** proposal: not available, the window says *switch on InputHookManager*. Otherwise step 3 is much longer.
3. **The opposite rule**, *this library works only in…*: it fits the example with LaTeX better than a list of all other programs. Proposal: yes, as a second kind of rule in step 3.
4. ***ShiftFunctions***: should it be paused by the same rules? Proposal: later, in *InputHookManager*, so one list would be valid for all connected programs.
