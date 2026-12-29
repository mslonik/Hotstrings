# Language review of Hotstrings

Date: 2026-12-29. Texts of the user interface after version 4.0.0: 157 texts of message boxes, 36 texts of menus and windows, 41 longer descriptions.

If you do not like a new text, write which one. It is changed in one place, in *v2/src/Config.ahk*.

## Message boxes

| Old text | New text |
| :--- | :--- |
| "SP" or SendPlay may have no effect at all if UAC is enabled, even if the script is running as an administrator. For more information, refer to the AutoHotkey FAQ (help). | The output function "SendPlay (SP)" may have no effect at all if UAC is enabled, even if the application runs as administrator. For more information, see the AutoHotkey FAQ. |
| (Current configuration will be saved befor reload takes place). | (The current configuration will be saved before the reload.) |
| 1 or 2 | (1 or 2) |
| A library with that name already exists! | A library with this name already exists. |
| After downloading libraries aren't automaticlly loaded into memory. Would you like to upload content of libraries folder into memory? | Downloaded libraries are not loaded into memory automatically. Would you like to load them now? |
| All of them are "immediate execute" (\*) | All of them are executed immediately, without an EndChar, |
| All tips (e.g. triggerstring tips, tips displayed after definition is completed, udno) are now ACTIVE. | All tips (triggerstring tips and tooltips displayed after a hotstring is triggered or undone) are now ACTIVE. |
| All tips (e.g. triggerstring tips, tips displayed after definition is completed, udno) are now SUSPENDED. | All tips (triggerstring tips and tooltips displayed after a hotstring is triggered or undone) are now SUSPENDED. |
| and active in whole operating system (any window) | and they work in the whole operating system (in any window) |
| Application language changed to: | The language of the application has been changed to: |
| Application will exit with error no. 3 (not-recognized bom). | The application will exit with error no. 3 (BOM not recognized). |
| Are you sure you want to exit this application now? | Are you sure you want to exit the application now? |
| Are you sure you want to reload this application now? | Are you sure you want to reload the application now? |
| At first select library name which you intend to delete. | First select the library you want to delete. |
| Built with Autohotkey.exe version | Built with AutoHotkey.exe version |
| Choose existing hotstring library file before saving new (triggerstring, hotstring) definition! | Select an existing library file before you save a new definition. |
| Close and interrupt | close the menu |
| Content of clipboard contain new line characters. Do you want to remove them? | The content of the clipboard contains line breaks. Do you want to remove them? |
| Content of this text field is not file path or file wasn't found. For ouput function "Picture (P)" it is required to enter correct filepath. | The content of this field is not a path to a file, or the file was not found. The output function "Picture (P)" requires a correct path. |
| Content of this text field is not recognized as file path or file wasn't found. | The content of this field is not a path to a file, or the file was not found. |
| Copy from the last day | Latest backup copy |
| Current script / application location | Folder of the application |
| Default value of | The default value of |
| disable triggerstring tips and hotstrings | suspend hotstrings and triggerstring tips |
| Do you want to load them? Definitions of these libraries will be replaced by content of the files. | Do you want to load them? The definitions in these libraries will be replaced with the content of the files. |
| Do you want to overwrite them with definitions from Hotstrings? | Do you want to overwrite them with the definitions from Hotstrings? |
| Do you want to reload application now? | Do you want to reload the application now? |
| Do you wish to apply your changes? | Do you want to apply your changes? |
| does not exist. Instead default English.txt will be created. Where would you like to create it? | does not exist. The default file English.txt will be created. Where would you like to create it? |
| Editing of library header is possible only if library is enabled (not DISABLED). | The header can be edited only if the library is enabled (not DISABLED). |
| enable triggerstring tips and hotstrings | activate hotstrings and triggerstring tips |
| Enter a name for the new library | Enter a name for the new library. |
| enter selected hotstring | enter the selected hotstring |
| ERROR was read | The value "ERROR" was read. |
| exit Hotstrings application | exit the application |
| Exiting | The application will be closed |
| Exiting. | The application will be closed. |
| File couldn't be created for some reason. | could not be created. |
| file couldn't be deleted for some reason. | could not be deleted. |
| Filecopy was not susscessful. | The file could not be copied. |
| Filedelete was not susscessful. | The file could not be deleted. |
| folder was created | This folder has been created |
| Found another definition which will be enabled | Another definition with the same triggerstring will be enabled |
| has been downloaded to the location | Location: |
| Header of library | Header of the library |
| Hotstring definitions are now ACTIVE. | Hotstrings are now ACTIVE. |
| Hotstring definitions are now SUSPENDED. | Hotstrings are now SUSPENDED. |
| Hotstring definitions are still active. | Hotstrings are still active. |
| Hotstring text is blank. Do you want to proceed? | The hotstring is empty. Do you want to proceed? |
| If you answer "No" edition of the current definition will be interrupted. | If you answer "No", the new definition will not be added. |
| If you answer "No", the application will exit with error no. 3 (not-recognized bom). | If you answer "No", the application will exit with error no. 3 (BOM not recognized). |
| If you answer "No", then you will get a chance to fix your new created definition. | If you answer "No", you can correct the new definition. |
| If you answer "No", you'll get a chance to try again. | If you answer "No", you can correct it and try again. |
| If you answer "Yes" definition existing in another library will not be changed. | If you answer "Yes", the definition in the other library will not be changed. |
| If you answer "Yes" it will be overwritten with chosen settings. | If you answer "Yes", it will be overwritten with the chosen settings. |
| If you answer "Yes", new definition will be added just as you've entered it. | If you answer "Yes", the new definition will be added exactly as you entered it. |
| If you answer "Yes", new definition will be added with no triggerstring option selected. | If you answer "Yes", the new definition will be added without any triggerstring option. |
| If you answer "Yes", the existing file will be deleted. If you answer "No", the current task will be continued and new content will be added to existing file. | If you answer "Yes", the existing file will be deleted. If you answer "No", the new content will be added to the existing file. |
| If you answer "Yes", the old file will be saved with extension changed from .csv to .old and new file with the filename and BOM will be saved. | If you answer "Yes", the old file will be kept with the extension .old, and a new file with the BOM will be saved under the original name. |
| If you answer "Yes", then new definition will be created, but seleced special character will not be visible. | If you answer "Yes", the new definition will be created, but the special character will not be visible. |
| If you apply "SI" or "MSI" or "SE" output function then some characters like | If you use the output function "SI", "MSI" or "SE", characters such as |
| If you don't apply it, previous changes will be lost. | If you do not apply it, the change will be lost. |
| In order to add similar definition to existing one use C option for both definitions (old and new) and change the case of triggerstrings. | A definition with the same triggerstring, but in a different case of letters, already exists in this library. To keep both of them, use the option "Case Sensitive (C)" in both definitions. |
| In order to aplly new font style it's necesssary to reload the application. | The application has to be reloaded to apply the new font size. |
| In order to aplly new font type it's necesssary to reload the application. | The application has to be reloaded to apply the new font type. |
| In order to aplly new size of margin it's necesssary to reload the application. | The application has to be reloaded to apply the new margin size. |
| In order to aplly new style it's necesssary to reload the application. | The application has to be reloaded to apply the new style. |
| In order to change existing library filename at first select one from drop down list. | To rename a library file, first select it from the drop-down list. |
| In order to display library content please at first select hotstring library | To display the content of a library, select the library first |
| In order to display library header please at first select library name from drop down list. | To display the header of a library, first select the library from the drop-down list. |
| In order to edit library header please at first select library name from drop down list. | To edit the header of a library, first select the library from the drop-down list. |
| In order to restore default configuration, the current Config.ini file will be deleted. This action cannot be undone. Next application will be reloaded and upon start the Config.ini with default settings will be created. | To restore the default configuration, the current Config.ini file will be deleted. This action cannot be undone. Then the application will be reloaded, and a new Config.ini with default settings will be created. |
| Incorrect value. Select custom RGB hex value. Please try again. | Incorrect value. Enter the custom color as an RGB value in hexadecimal form, e.g. 00FF00, and try again. |
| information | Information |
| It means other script threads are still running. Triggerstring tips are off for your convenience. | The application keeps running. Triggerstring tips are switched off as well. |
| It means triggerstring tips state is restored and hotstring definitions will be triggered as usual. | They are triggered as usual, and triggerstring tips are restored to their previous state. |
| Last hotstring undo function is currently unsuported for those characters, sorry. | Sorry, hotstrings with these keys cannot be undone yet. |
| Leave this field empty and then press "Add/Edit hotstring (F9)" again to get GUI enabling file selection. | To select the file in a window, leave this field empty and press "Add / Edit hotstring (F9)" again. |
| Library has been exported | The library has been exported |
| Library has been imported. | The library has been imported. |
| Link file (.lnk) was created in AutoStart folder | A shortcut has been created in the Autostart folder |
| List of public libraries could not be downloaded. Check your Internet connection or download the files manually: | The list of public libraries could not be downloaded. Check your Internet connection or download the files manually: |
| Logging of d(t, o, h) | Log of triggered hotstrings |
| MSPaint.exe (Paint application) wasn't found or couldn't be run. | Microsoft Paint (mspaint.exe) was not found or could not be run. |
| Name of the library cannot contain any of the following characters | The name of a library cannot contain any of the following characters |
| New definition is identical with existing one. Please try again. | The new definition is identical to the existing one, so nothing was changed. |
| New definition was added. | The new definition has been added. |
| New settings are now applied. | The new settings have been applied. |
| no | No |
| Non-existing or corrupted file. | The file does not exist or is corrupted. |
| Number of fired hotstrings | Number of triggered hotstrings |
| Number of loaded d(t, o, h) | Number of loaded definitions |
| On start-up the local version of application was compared with repository version and difference was discovered: | The version of your application is different from the version in the repository: |
| options | Options |
| output function | Output function |
| Parameter has no value. | The parameter has no value. |
| Parameter is missing within Config.ini or file is corrupted. | The parameter is missing from Config.ini, or the file is corrupted. |
| Path to executable file is blank. Do you want to select it now from inteactive GUI? | The path to the executable file is empty. Do you want to select the file now? |
| Path to picture file is blank. Do you want to select it now from inteactive GUI? | The path to the picture file is empty. Do you want to select the file now? |
| Position of this window is saved in Config.ini. | The position of this window has been saved in Config.ini. |
| Problem with reading parameter | There was a problem with reading the parameter |
| Problem with writing parameter | There was a problem with writing the parameter |
| Public library: | Downloaded public libraries: |
| question | Question |
| Recognized encoding of the file: | Detected encoding of the file: |
| reload Hotstrings application | reload the application |
| Required content is copied to the Clipboard | The path has been copied to the clipboard. |
| run web browser, enter Hotstrings webpage | open the web page of Hotstrings |
| Select a row in the list-view, please! | First select a row in the table. |
| Selected definition d(t, o, h) will be deleted. Do you want to proceed? | The selected definition will be deleted. Do you want to proceed? |
| Shortcuts available for hotstring menu: | Keys which work in the hotstring menu: |
| show application statistics | show the statistics |
| show main application GUI | open the main window |
| Something went wrong on time of file removal. | The file could not be deleted. |
| Something went wrong on time of file rename. Perhaps file was occupied by any process? | The file could not be renamed. It may be in use by another program. |
| Something went wrong on time of processint d(t, o, h) | The definition could not be processed. |
| Something went wrong with hotstring EndChars | The EndChars could not be set. |
| Something went wrong with link file (.lnk) creation | The shortcut (.lnk) could not be created. |
| Sorry, it's not allowed to use combination of Caps Lock, Scroll Lock and Num Lock for the same purpose. | Sorry, only one of the keys Caps Lock, Scroll Lock and Num Lock can be selected. |
| Sorry, it's not allowed to use ordinary hotkey combined with Caps Lock or Scroll Lock or Num Lock. | Sorry, a shortcut cannot be combined with Caps Lock, Scroll Lock or Num Lock. |
| Such file already exists | This file already exists |
| suspend triggerstrings tips and hotstrings | suspend or activate hotstrings and triggerstring tips |
| The (triggerstring, hotstring) definitions have been uploaded from library file | The definitions from the following library file have been loaded into memory |
| The (triggerstring, hotstring) definitions stored in the following library file have been unloaded from memory | The definitions from the following library file have been removed from memory |
| The default Config.ini has now been created in location: | The default Config.ini has been created in this location: |
| The definition was moved to another library. | The definition has been moved to another library. |
| The executable file is prepared by Ahk2Exe and compressed by mpress.exe: | The executable file has been created by Ahk2Exe and compressed with mpress.exe: |
| The executable file is prepared by Ahk2Exe and compressed by upx.exe: | The executable file has been created by Ahk2Exe and compressed with upx.exe: |
| The executable file is prepared by Ahk2Exe, but not compressed: | The executable file has been created by Ahk2Exe without compression: |
| The following file(s) haven't been downloaded as they are already present in the location | The following files were not downloaded, because they already exist in this location |
| The following folder wasn't created for some reason | The following folder could not be created |
| The library has been deleted, its content have been removed from memory. | The library has been deleted, and its definitions have been removed from memory. |
| The same triggerstring exists also in the following libraries | The same triggerstring also exists in the following libraries |
| The selected file is empty. Process of export will be interrupted. | The selected library is empty, so nothing was exported. |
| The selected file is empty. Process of import will be interrupted. | The selected file does not contain any definitions, so nothing was imported. |
| The selected triggerstring already exists in destination library file: | The selected triggerstring already exists in the destination library: |
| The web browser will download the current version as a .zip file. | Your web browser will download the current version as a .zip file. |
| There is no Libraries subfolder and no library (\*.csv) file exists! | There is no Libraries folder and no library file (\*.csv). |
| There is the only one library, so you can't move definition to another library. | There is only one library, so the definition cannot be moved to another one. |
| This library was changed also in Hotstrings. These changes would be lost. | This library was also changed in Hotstrings. These changes would be lost. |
| Tip: If you copy text from PDF file it's adviced to remove them. | Tip: If you have copied the text from a PDF file, it is best to remove them. |
| toggle triggerstrings tips and hotstrings | switch triggerstring tips on or off |
| Triggerstring cannot be empty if you wish to add new hotstring | The triggerstring cannot be empty if you want to add a new hotstring |
| Triggerstring contains only white characters. Are you sure to continue? | The triggerstring contains only spaces or tabs. Are you sure you want to continue? |
| Triggerstring tips  are now | Triggerstring tips are now |
| Triggerstring tips have been loaded from the following library file to memory: | Triggerstring tips from the following library are now displayed: |
| Triggerstring tips related to the following library file have been unloaded from memory: | Triggerstring tips from the following library are no longer displayed: |
| Unpack the folder v2 from the .zip file and replace the old files in the folder: | Unpack the folder v2 from the .zip file and replace the old files in this folder: |
| warning | Warning |
| Would you like now to add BOM to this file? | Would you like to add the BOM to this file now? |
| yes | Yes |
| You've changed at least one configuration parameter, but didn't yet apply it. | You have changed at least one setting, but you have not applied the change yet. |
| You've left no triggerstring option selected. It is strongly recommended to mark at least "Z". Unless you know what you're doing. | You have not selected any triggerstring option. Unless you know what you are doing, it is strongly recommended to select at least "Reset Recognizer (Z)". |
| Your current screen coordinates have changed. For example you've unplugged your laptop from docking station. Your settings in .ini file will be adjusted accordingly. | The layout of your screens has changed, for example because you have disconnected your laptop from a docking station. The settings in Config.ini will be adjusted accordingly. |
| Your hotstring definition contain one of the following characters: | The last hotstring contains one of the following keys: |
| Your settings, libraries and database are not a part of the .zip file, so they stay unchanged. | Your settings, libraries and database are not part of the .zip file, so they will not be changed. |
| {Up} or {Down} or {Home} or {End} or {PgUp} or {PgDown} | {Up}, {Down}, {Home}, {End}, {PgUp} or {PgDown} |

Texts which were written directly in the source code, or were put together from pieces, are now complete and can be translated:

- Another instance of this application is already running
- could not be read. English texts will be used.
- Do you want to restart {1} now?
- If you answer "Yes", it will also be done automatically in the future.
- The current log file
- The following application was not found or could not be run
- The following definition has been deleted
- The following icon file does not exist in the application folder
- Would you like to download it?
- You have pressed Esc, which cancels editing of the header, but the edit field is not empty. Would you like to save it?
- {1} could not be restarted. Please exit it and start it again, otherwise hotstrings will not work.
- {1} was started before {2}. In this order hotstrings do not work, because each character is recognized twice.

They replace, among others: *doesn't exist in application folder*, *Folder couldn't be created for some reason.*, *The definition*, *The icon file*, *was just deleted from*, *wasn't found or couldn't be run*, *Would you like to download the icon file?*.

## Menus, labels and buttons

| Old text | New text |
| :--- | :--- |
| &Save position of application window | &Save the position of the window |
| (triggerstring, hotstring) definitions | definitions |
| Check if update is available on startup? | Check for updates at startup |
| Choose (.ahk) file containing (triggerstring, hotstring) definitions for import | Choose an .ahk file with definitions to import |
| Choose library file (.csv) for export | Choose a library file (.csv) to export |
| Choose new library file name: | Enter a new name for the library file: |
| Content of current log file (read only) | Content of the current log file (read-only) |
| Conversion of .csv library file into new .ahk file containing dynamic (triggerstring, hotstring) definitions | Converting a .csv library file into a new .ahk file with dynamic definitions |
| Conversion of .csv library file into new .ahk file containing static (triggerstring, hotstring) definitions | Converting a .csv library file into a new .ahk file with static definitions |
| Copy clipboard content into "Enter hotstring" | Copy the content of the clipboard into "Enter hotstring" |
| Copy picture path to Clipboard | Copy the path of the picture to the clipboard |
| Copy picture to Clipboard | Copy the picture to the clipboard |
| Delete selected definition | Delete the selected definition |
| Delete selected library file | Delete the selected library file |
| Download if update is available on startup? | Download available updates at startup |
| Downloading public library files | Downloading public libraries |
| Enable/disable selected definition | Enable/disable the selected definition |
| Events: signalling | Events: signaling |
| F3 or Esc: Close Search hotstrings \| ↓ ↑ → ←: to change position \| Enter: Select definition and close | F3 or Esc: close this window \| ↓ ↑ → ←: change the position \| Enter: select the definition and close |
| Facilitate working with AutoHotkey triggerstring and hotstring concept, with GUI and libraries | Text expander based on AutoHotkey hotstrings, with a graphical user interface and libraries |
| I wish you good work with Hotstrings and DFTBA (Don't Forget to be Awsome)! | Enjoy working with Hotstrings, and DFTBA (Don't Forget To Be Awesome)! |
| If not finite, define tooltip timeout | If yes, set the tooltip timeout |
| If sound is enabled, define it | If the sound is enabled, set it up |
| Max. no. of shown tips | Max. number of displayed tips |
| Open picture in MSPaint and copy to Clipboard | Open the picture in Paint and copy it to the clipboard |
| Rename selected library filename | Rename the selected library file |
| Select executable file | Select an executable file |
| Select picture filename | Select a picture file |
| Shortcuts available for active triggerstring tips: | Keys which work in active triggerstring tips: |
| Show Introduction window after application is restarted? | Show the Introduction window at startup |
| Sound enable | Enable sound |
| Tips are shown after no. of characters | Number of characters after which tips are displayed |
| Tooltip enable | Enable tooltip |
| Visit public libraries webpage | Visit the web page of public libraries |
| Warning, code generated automatically for definitions based on menu, see documentation of Hotstrings application for further details. | Warning: this code was generated automatically from a hotstring menu. For details, see the documentation of Hotstrings. |
| Welcome to Hotstrings application! | Welcome to Hotstrings! |

## Descriptions under ⓘ and longer texts

| Old text | New text |
| :--- | :--- |
| \* (asterisk): An EndChar (e.g. Space, ., or Enter) is not required to trigger the hotstring. For example:<br><br>:\*:j@::jsmith@somedomain.com<br><br>The example above would send its replacement the moment you type the @ character. | \* (asterisk): An EndChar (e.g. Space, ., or Enter) is not required to trigger the hotstring. For example:<br><br>:\*:j@::jsmith@somedomain.com<br><br>This hotstring is triggered as soon as you type the @ character. |
| <br><br>Of course if additional columns are chosen, window will become wider. | Decide which columns are displayed in the list.<br><br>Each additional column makes the window wider. |
| After pressing (F2) you can move up or down in the table by pressing ↑ or ↓ keys.<br><br>If you press Enter key when any row is selected, its content will be automatically loaded to left part of this window.<br><br>Press context key or Shift + F10 to display context menu with additional options:<br>     \* Show library header<br>     \* Edit library header<br><br>     \* Move definition to another library<br>     \* Delete selected definition<br>     \* Enable/disable selected definition | Press F2 to go to the table, then press ↑ or ↓ to move up or down.<br><br>If you press Enter, the selected definition is loaded into the left part of this window.<br><br>Press the context menu key or Shift + F10 to display a menu with additional options:<br>     \* Show library header<br>     \* Edit library header<br><br>     \* Move definition to another library<br>     \* Delete the selected definition<br>     \* Enable/disable the selected definition |
| Amount of definitions in currently selected library to<br>total amount of currently loaded definitions from all libraries. | Number of definitions in the selected library /<br>number of loaded definitions in all libraries. |
| B0: Automatic backspacing is not done to erase the abbreviation you type.<br><br>One may send ← five times via {left 5}. For example, the following hotstring produces "&lt;em&gt;&lt;/em&gt;" and<br>moves the caret 5 places to the left (so that it's between the tags)<br><br>::\*b0:&lt;em&gt;::&lt;/em&gt;{left 5} | B0: The triggerstring you have typed is not erased.<br><br>To move the caret 5 places to the left, use {left 5}.<br>For example, the following hotstring produces "&lt;em&gt;&lt;/em&gt;" and moves the caret between the tags:<br><br>:\*b0:&lt;em&gt;::&lt;/em&gt;{left 5} |
| By default (if option Case-Sensitive (C) or Not-Case-Sensitive (C1) aren't set)<br>case-conforming hotstrings produce their replacement text in all caps<br>if you type the triggerstring in all caps.<br><br>If you type the first letter in caps,<br>the first letter of the replacement will also be capitalized (if it is a letter).<br><br>If you type the case in any other way, the replacement is sent exactly as defined. | This is the default option. The case of the hotstring depends on how you type the triggerstring.<br><br>If you type it in all caps, the hotstring is also written in all caps.<br><br>If you type only its first letter in caps,<br>the first letter of the hotstring is also capitalized (if it is a letter).<br><br>In all other cases the hotstring is written exactly as defined. |
| C1: Do not conform to typed case.<br><br>Use this option to make hotstrings case insensitive<br>and prevent them from conforming to the case of the characters you actually type. | C1: Do not conform to typed case.<br><br>Use this option to make the hotstring case insensitive<br>and to prevent it from conforming to the case of the characters you type. |
| C2: Capitalize each word.<br><br>Use this option to capitalize first letter of each word in hotstring<br>if the first letter in triggerstring is capital.<br>If the first letter is ordinary, the hotstring will conform casing. | C2: Capitalize each word.<br><br>If you type only the first letter of the triggerstring in caps,<br>the first letter of each word in the hotstring is capitalized.<br>If you type the triggerstring in all caps, the hotstring is also written in all caps.<br>In all other cases the hotstring is written exactly as defined. |
| C: Case sensitive:<br><br>When you type a triggerstring,<br>it must exactly match the case defined. | C: Case sensitive.<br><br>The triggerstring has to be typed in exactly the same case as in the definition. |
| Enables convenient definition and use of hotstrings (triggered by shortcuts longer text strings).<br>2022 Copyright  by Maciej Słojewski (🐘). | Lets you define and use hotstrings: long texts triggered by short abbreviations.<br>Copyright 2022 Maciej Słojewski (🐘). |
| Enter hotstring corresponding to the triggerstring.<br><br>Tip: You can use special key names in curved brackets. E.g.: {left 5} will move caret by 5x characters to the left.<br>{Backspace 3} or {BS 3} will remove 3 characters from the end of triggerstring.<br><br>To send an extra space or tab after a replacement, include the space or tab at the end of the replacement<br>but make the last character an accent/backtick (`).<br>For example:<br>:\*:btw::By the way `<br><br>By default (that is, if SendRaw isn't used), the characters ^+!#{} have a special meaning.<br>To send those keys on its own, enclose the name in curly braces.<br>For example: {+}48 600 000. | Enter the hotstring: the text that replaces the triggerstring.<br><br>Tip: You can use special key names in curly brackets. For example, {left 5} moves the caret 5 characters to the left.<br>{Backspace 3} or {BS 3} removes 3 characters.<br><br>Spaces and tabs at the end of the hotstring are removed.<br>To keep them, put an accent/backtick (`) after them.<br><br>The characters ^+!#{} have a special meaning, unless you use the function SendRaw (SR).<br>To write such a character, put it in curly brackets.<br>For example: {+}48 600 000. |
| Enter text of triggerstring.<br><br>Tip1: If you want to change capitalization in abbreviation, use no triggerstring options.<br>E.g. ascii → ASCII.<br><br>Tip2: If you want exchange triggerstring of abbreviation into full phrase,<br>end your triggerstring with "/" and<br>apply Immediate Execute (\*) triggerstring option. | Enter the triggerstring: the abbreviation you want to type.<br><br>Tip 1: To change the case of an abbreviation, do not select any triggerstring option,<br>e.g. ascii → ASCII.<br><br>Tip 2: To replace an abbreviation with its full text,<br>end the triggerstring with "/" and select the option Immediate Execute (\*). |
| If active triggerstring tips are enabled, then it is possible to use keyboard shortcuts<br>to enter one of the triggerstrings from currently displayed list.<br><br>Active triggerstring shortcuts:<br><br>Control + Enter to enter any of the triggerstring tips<br>Control + ↓ or Control + ↑ to move down or up on the list<br> Control + Tab or Control + Shift + Tab to move down or up on the list. | If active triggerstring tips are enabled, you can use keyboard shortcuts<br>to enter one of the triggerstrings from the displayed list.<br><br>Shortcuts:<br><br>Control + Enter: enter the selected triggerstring<br>Control + ↓ or Control + ↑: move down or up in the list<br>Control + Tab or Control + Shift + Tab: move down or up in the list |
| In case you observe some hotstrings aren't pasted from clipboard increase this value.<br>This option is valid for CL and MCL hotstring output functions. | If some hotstrings are not pasted from the clipboard, increase this value.<br>This option applies to the output functions CL and MCL. |
| In order to display graphical user interface (GUI) of the application just press shortcut: Win + Ctrl + H.<br><br>Suggested steps after installation:<br><br>1. Download some libraries (files containing (triggerstring, hotstring) definitions. You can do it from application menu:  → Libraries.<br><br>2. After downloading of libraries restart application to apply the changes. Again, you can do it from application menu: Application → Restart.<br><br>3. Application is preconfigured on the first start. Options available to be configured area available from GUI, application menu → Configuration.<br><br>4. Application runs by default in default mode. If you don't wish to modify configuration,<br>may consider to run it in simplified mode: application menu → Application → Reload → Reload in silent mode. | To open the main window, press the shortcut Win + Ctrl + H.<br><br>Suggested steps after installation:<br><br>1. Download libraries (files with definitions): menu Libraries → Download public libraries.<br><br>2. Answer "Yes" to the question about loading them. The definitions work at once.<br><br>3. The application is ready to use after the first start. Its settings are available in the menu Configuration.<br><br>4. If you do not need the main window, you can run the application in silent mode: menu Application → Reload → Reload in silent mode. |
| It is possible to configure triggerstring tips to be displayed only if some first characters are already entered.<br>E.g. if this parameter is set to 2, the first list appears if 2 or more characters of any existing triggerstring tip are entered. | Triggerstring tips can be displayed only after you have typed a few characters.<br>E.g. if this parameter is set to 2, the list appears after you have typed at least 2 characters of an existing triggerstring. |
| Maximum length of the triggerstring tips list.<br><br>If currently available list is longer, only the specified amount of triggerstring tips is displayed.<br>Please mind that displayed list could be just shorter. | Maximum number of triggerstring tips in the list.<br><br>If more tips are available, only this number of them is displayed.<br>The list can also be shorter. |
| Press the "Test styling" button to get look & feel of selected styling settings below. | Press the button "Test styling" to preview the selected settings below. |
| Remark: this hotkey is operating system wide, so before changing it be sure it's not in conflict with any other system wide hotkey.<br><br>When Hotstrings window exists (it could be minimized) pressing this hotkey copies content of clipboard to "Enter hotstring" field.<br>Thanks to that you can prepare new definition much quicker. | Note: this shortcut works in the whole operating system. Before you change it, make sure that no other application uses the new one.<br><br>If the main window of Hotstrings exists (it may be minimized), this shortcut copies the content of the clipboard to the field "Enter hotstring".<br>In this way you can prepare a new definition much faster. |
| Remark: this hotkey is operating system wide, so before changing it be sure it's not in conflict with any other system wide hotkey.<br><br> When pressed, it undo the very last hotstring. Please note that result of undo depends on cursor position. | Note: this shortcut works in the whole operating system. Before you change it, make sure that no other application uses the new one.<br><br>It undoes the last hotstring. The result depends on the position of the caret. |
| Remark: this hotkey is operating system wide, so before changing it be sure it's not in conflict with any other system wide hotkey.<br><br>It opens Graphical User Interface (GUI) of Hotstrings, even if window is minimized or invisible. | Note: this shortcut works in the whole operating system. Before you change it, make sure that no other application uses the new one.<br><br>It opens the main window of Hotstrings, even if the window is minimized or hidden. |
| Sandbox is used as editing field where you can test<br>any (triggerstring, hotstring) definition, e.g. for testing purposes.<br>This area can be switched on/off and moves when you rescale<br>the main application window. | The sandbox is an edit field in which you can try out your definitions.<br>It can be switched on and off (Ctrl + F6), and it moves when you resize the main window. |
| Select .csv file containing (triggerstring, hotstring) definitions.<br>By default those files are located in C:\\Users\\&lt;UserName&gt;\\Documents folder. | Select the library (.csv file) for the definition.<br>By default library files are located in the folder C:\\Users\\&lt;UserName&gt;\\AppData\\Local\\HotstringsV2\\Libraries. |
| Select from drop down list predefined color (one of 16 HTML colors)<br>or select Custom one and then provide RGB value in HEX format (e.g. FF0000 for red).<br>The selected color will be displayed as background for on-screen menu. | Select one of the 16 predefined HTML colors from the drop-down list,<br>or select "custom" and enter an RGB value in hexadecimal form (e.g. FF0000 for red).<br>The selected color is used as the background of the on-screen menu. |
| Select from drop down list predefined color (one of 16 HTML colors)<br>or select Custom one and then provide RGB value in HEX format (e.g. FF0000 for red).<br>The selected color will be displayed as font color for on-screen menu. | Select one of the 16 predefined HTML colors from the drop-down list,<br>or select "custom" and enter an RGB value in hexadecimal form (e.g. FF0000 for red).<br>The selected color is used as the font color of the on-screen menu. |
| Select from drop down list predefined font type.<br>The selected font type will be used in on screen menu. | Select one of the predefined fonts from the drop-down list.<br>The selected font is used in the on-screen menu. |
| Select from drop down list predefined size of font.<br>The selected font size will be used in on screen menu. | Select one of the predefined font sizes from the drop-down list.<br>The selected size is used in the on-screen menu. |
| Select function, which will be used to show up hotstring.<br><br>Available options:<br><br>SendInput (SI): SendInput is generally the preferred method because of its superior speed and reliability.<br>Under most conditions, SendInput is nearly instantaneous, even when sending long strings.<br>Since SendInput is so fast, it is also more reliable because there is less opportunity for some other window to pop up unexpectedly<br>and intercept the keystrokes. Reliability is further improved by the fact<br>that anything the user types during a SendInput is postponed until afterward.<br><br>Clipboard (CL): hotstring is copied from clipboard.<br>In case of long hotstrings this is the fastest method. The downside of this method is delay<br>required for operating system to paste content into specific window.<br>In order to change value of this delay see "Clipboard Delay (F7)" option in menu.<br><br>Menu and SendInput (MSI): One triggerstring can be used to enter up to 7 hotstrings which are desplayed in form of list (menu).<br>For entering of chosen hotstring again SendInput (SI) is used.<br><br>Menu & Clipboard (MCL): One triggerstring can be used to enter up to 7 hotstrings which are desplayed in form of list (menu).<br>For entering of chosen hotstring Clipboard (CL) is used.<br><br>SenRaw (R): All subsequent characters, including the special characters ^+!#{},<br>to be interpreted literally rather than translating {Enter} to Enter, ^c to Ctrl+C, etc.<br><br>SendPlay (SP): SendPlay's biggest advantage is its ability to "play back" keystrokes and mouse clicks in a broader variety of games<br>than the other modes.<br>For example, a particular game may accept hotstrings only when they have the SendPlay option.<br><br>SendEvent (SE): SendEvent sends keystrokes using the same method as the pre-1.0.43 Send command. | Select the function that will be used to write the hotstring.<br><br>Available options:<br><br>SendInput (SI): This is usually the best method because of its speed and reliability.<br>Under most conditions even long strings are written almost instantly.<br>Because it is so fast, it is less likely that another window appears unexpectedly and intercepts the keystrokes.<br>Anything the user types in the meantime is postponed.<br><br>Clipboard (CL): The hotstring is pasted from the clipboard.<br>This is the fastest method for long hotstrings. Its disadvantage is the delay<br>which the operating system needs to paste the content into some windows.<br>To change this delay, use the menu "Clipboard Delay (F7)".<br><br>Menu & SendInput (MSI): One triggerstring can be used to enter up to 7 hotstrings, which are displayed as a list (menu).<br>The selected hotstring is written with SendInput (SI).<br><br>Menu & Clipboard (MCL): One triggerstring can be used to enter up to 7 hotstrings, which are displayed as a list (menu).<br>The selected hotstring is pasted from the clipboard (CL).<br><br>SendRaw (SR): All characters, including the special characters ^+!#{}, are written literally:<br>{Enter} is not translated to the Enter key, ^c is not translated to Ctrl+C, etc.<br><br>SendPlay (SP): It can "play back" keystrokes in a broader variety of games than the other methods.<br>For example, a particular game may accept hotstrings only if they use SendPlay.<br><br>SendEvent (SE): Sends keystrokes with the same method as the Send command before version 1.0.43 of AutoHotkey. |
| Sound can be emitted each time when event takes place.<br>One can specify sound frequency and duration.<br><br>You may slide the control by the following means:<br><br>1) dragging the bar with the mouse;<br>2) clicking inside the bar's track area with the mouse;<br>3) turning the mouse wheel while the control has focus or<br>4) pressing the following keys while the control has focus: ↑, →, ↓, ←, PgUp, PgDn, Home, and End.<br><br>PgUp / PgDn step: 50 [ms];<br>Interval:         150 [ms];<br>Range:            50 ÷ 2 000 [ms].<br><br>Tip: Recommended time is between 200 to 400 ms.<br><br>PgUp / PgDn step: 50 [ms];<br>Interval:         150 [ms];<br>Range:            50 ÷ 2 000 [ms].<br><br>Tip: Recommended time is between 200 to 400 ms. | A sound can be played each time the event takes place.<br>You can set its frequency and duration.<br><br>You can move the slider in the following ways:<br><br>1) drag the bar with the mouse;<br>2) click inside the track of the bar with the mouse;<br>3) turn the mouse wheel while the control has focus;<br>4) press one of these keys while the control has focus: ↑, →, ↓, ←, PgUp, PgDn, Home or End.<br><br>PgUp / PgDn change the value by 50.<br>Frequency: 37 ÷ 32 767 [Hz].<br>Duration: 50 ÷ 2 000 [ms].<br><br>Tip: The recommended duration is between 200 and 400 ms. |
| Specify where "hotstring menu" should be displayed by default.<br><br>Warning: some applications do not accept "caret" position.<br><br>Then automatically "cursor" position is followed. | Choose where the hotstring menu is displayed.<br><br>Warning: some applications do not report the position of the caret.<br>In such a case the menu is displayed at the cursor. |
| Specify where tooltip should be displayed by default.<br><br>Warning: some applications do not accept "caret" position.<br><br>Then automatically "cursor" position is followed. | Choose where the tooltip is displayed.<br><br>Warning: some applications do not report the position of the caret.<br>In such a case the tooltip is displayed at the cursor. |
| The infinite tooltip stays displayed on a screen till next event is triggered.<br>It's adviced to set finite tooltip.<br><br>You may slide the control by the following means:<br><br>1) dragging the bar with the mouse;<br>2) clicking inside the bar's track area with the mouse;<br>3) turning the mouse wheel while the control has focus or<br>4) pressing the following keys while the control has focus: ↑, →, ↓, ←, PgUp, PgDn, Home, and End.<br><br>PgUp / PgDn step: 500 [ms];<br>Interval:         500 [ms];<br>Range:            1000 ÷ 10 000 [ms]. | A tooltip without a timeout stays on the screen until the next event.<br>It is advisable to set a timeout.<br><br>You can move the slider in the following ways:<br><br>1) drag the bar with the mouse;<br>2) click inside the track of the bar with the mouse;<br>3) turn the mouse wheel while the control has focus;<br>4) press one of these keys while the control has focus: ↑, →, ↓, ←, PgUp, PgDn, Home or End.<br><br>PgUp / PgDn change the value by 500 ms.<br>Range: 500 ÷ 10 000 [ms]. |
| The sorting order let you define how the triggerstring tips list positions are sorted out.<br>There are two options, which can be active on the same time: alphabetically or by length.<br>You can check out the differences by pressing the Tooltip test button. | Decide how triggerstring tips are sorted in the list.<br>There are two options, which can be used at the same time: alphabetically and by length.<br>Press the button "Tooltip test" to see the difference. |
| The triggerstring tips are displayed to help you recognize which triggerstrings are defined or available.<br>They are displayed in form of short list (tooltips).<br><br>You can define styling of triggerstring tips: Menu → Configuration. | Triggerstring tips help you to recognize which triggerstrings are defined.<br>They are displayed as a short list while you are typing.<br><br>Their colors and font can be changed in the menu Configuration → Events: styling. |
| This option let's you to display permanent, "static" window<br>where you can always find up-to-date "triggerstring tips" and "hotstring menus".<br><br>Options are combinations of other "events" options (set in other tabs). | This option displays a permanent, "static" window,<br>in which you can always find the current triggerstring tips and hotstring menus.<br><br>Its appearance depends on the settings in the other tabs. |
| Toggle visibility of all triggerstring tips. Advice: use ScrollLock or CapsLock for that purpose. | Switches triggerstring tips on and off. Tip: use Scroll Lock or Caps Lock for this purpose. |
| When the hotkey fires, its key's native function will not be blocked (hidden from the system). | If this option is selected, the key also keeps its original function: it is not hidden from the operating system. |
| You can add optional (not mandatory) comment to new (triggerstring, hotstring) definition.<br><br>The comment can be max. 96 characters long.<br><br>Tip: Put here link to Wikipedia definition or any other external resource containing reference to entered definition. | You can add an optional comment to the definition.<br><br>The comment can be up to 96 characters long.<br><br>Tip: Put here a link to Wikipedia or to another page which describes the text. |
| You can enable or disable the following tooltip: "Hotstring was triggered! [Shortcut] to undo."<br>If enabled, this tooltip is shown each time when even of displaying hotstring upon triggering it takes place.<br>Next you can set accompanying features like timeout, position and even sound. | You can switch the tooltip of this event on or off:<br>"Hotstring was triggered! [Shortcut] to undo." or "Undid the last hotstring".<br>If it is on, it is displayed each time the event takes place.<br>You can also set its timeout, position and sound. |
| You can enter any hotkey as combination of Shift, Ctrl, Alt modifier and any other keyboard key.<br>If you wish to have hotkey where Win modifier key is applied, use the checkbox separately. | You can enter any combination of Shift, Ctrl and Alt with another key.<br>To add the Windows key, use the separate checkbox. |
| Z: Resets the hotstring recognizer after each triggering of the hotstring.<br><br>In other words, the script will begin waiting for an entirely new hotstring, eliminating from consideration anything you previously typed.<br>This can prevent unwanted triggerings of hotstrings. | Z: Resets the hotstring recognizer each time the hotstring is triggered.<br><br>In other words, the application starts waiting for an entirely new hotstring and ignores everything you have typed before.<br>This can prevent unwanted triggering of hotstrings. |
