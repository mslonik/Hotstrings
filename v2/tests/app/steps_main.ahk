;Main window, large (HS3) and small (HS4). Words of the user: "Make the main GUI bigger. Each field for entering hotstring should be separated by at least 2 pixels from the next one. Align accordingly all other controls."
SetControlDelay(-1), Step("main window", F_GUIInit)
Box(Hwnd)
{
	local X, Y, W, H
	WinGetPos(&X, &Y, &W, &H, Hwnd)
	return {L: X, T: Y, R: X + W, B: Y + H, W: W, H: H}
}
Build(Font, Size)	;both windows from the beginning, as after a start with another font
{
	global
	c_FontType := Font, c_FontSize := Size, F_GuiHS3_Create(), F_HS3_DefineConstants(), F_GuiHS3_DetermineConstraints(), F_GuiHS4_Create(), F_GuiHS4_DetermineConstraints(), V1_Gui("HS3: Menu", "HSMenu"), V1_Gui("HS4: Menu", "HSMenu")
	V1_Gui("HS3: +MinSize" HS3MinWidth "x" HS3MinHeight), V1_Gui("HS3: Show", "AutoSize"), Sleep(100), F_KeepOnScreen(HS3GuiHwnd), ini_WhichGui := "HS3", F_UpdateSelHotLibDDL()
}
Fields(Suffix, What)
{
	global
	local n, A, B, Bottom, Two := 0
	loop 7
	{
		n := A_Index + 1, A := Box(IdEdit%n%%Suffix%), Expect(IsShown(IdEdit%n%%Suffix%), 1, What ": field " A_Index)
		if (n > 2)
			Expect(A.T - Bottom >= 2, 1, What ": gap over field " A_Index " is " A.T - Bottom " px"), Expect(A.L " " A.R " " A.H, B.L " " B.R " " B.H, What ": field " A_Index " has the same place and size")
		B := A, Bottom := A.B
	}
	A := Box(IdText5%Suffix%), Expect(A.T - Bottom >= 2, 1, What ": comment is under the fields"), Two := SendMessage(0xBA, 0, 0, IdEdit2%Suffix%)	;EM_GETLINECOUNT: only to be sure that it is an edit field
	return B.H
}
Overlaps(Hwnd, What)	;no visible control covers another one
{
	local List := [], c, a, b, A1, B1, n
	for c in WinGetControlsHwnd(Hwnd)
		if (IsShown(c) and !(WinGetClass(c) = "Button" and (WinGetStyle(c) & 0xF) = 7) and WinGetClass(c) != "SysHeader32" and WinGetClass(c) != "Edit" or IsShown(c) and WinGetClass(c) = "Edit" and DllCall("GetParent", "Ptr", c, "Ptr") = Hwnd)	;7 = frame around the options
			A1 := Box(c), A1.Name := WinGetClass(c) " [" SubStr(ControlGetText(c), 1, 25) "]", List.Push(A1)
	for n, a in List
		loop List.Length - n
			if (b := List[n + A_Index], !(InStr(a.Name b.Name, "ⓘ") and Min(a.B, b.B) - Max(a.T, b.T) <= 9))	;empty space around the sign ⓘ, which is higher than the text
				Expect(Min(a.R, b.R) - Max(a.L, b.L) > 1 and Min(a.B, b.B) - Max(a.T, b.T) > 1, 0, What ": " a.Name " and " b.Name " overlap by " Min(a.R, b.R) - Max(a.L, b.L) " x " Min(a.B, b.B) - Max(a.T, b.T))
	return List.Length
}
Inside(Hwnd, What)	;nothing is cut by the edge of the window
{
	local c, P := Buffer(8, 0), R := Buffer(16, 0), X, Y, A
	DllCall("ClientToScreen", "Ptr", Hwnd, "Ptr", P), DllCall("GetClientRect", "Ptr", Hwnd, "Ptr", R), X := NumGet(P, 0, "Int") + NumGet(R, 8, "Int"), Y := NumGet(P, 4, "Int") + NumGet(R, 12, "Int")
	for c in WinGetControlsHwnd(Hwnd)
		if (IsShown(c))
			A := Box(c), Expect(A.B <= Y and A.R <= X, 1, What ": " WinGetClass(c) " [" SubStr(ControlGetText(c), 1, 25) "] ends at " A.R " x " A.B ", window at " X " x " Y)
}
OnScreen(Hwnd, What)
{
	local L, T, R, B, A := Box(Hwnd)
	MonitorGetWorkArea(1, &L, &T, &R, &B), Expect(A.T >= T and A.B <= B + 12 and A.L >= L - 12 and A.R <= R + 12, 1, What ": window " A.L "," A.T " - " A.R "," A.B ", screen " L "," T " - " R "," B)	;12: invisible frame of windows
}
BothWindows(Font, Size)
{
	global
	local OldFont := c_FontType, OldSize := c_FontSize, What := Font " " Size, H, Line
	Build(Font, Size), H := Fields("", "large, " What), Overlaps(HS3GuiHwnd, "large, " What), Inside(HS3GuiHwnd, "large, " What), OnScreen(HS3GuiHwnd, "large, " What)
	Expect(Abs(Box(IdButton5).B - Box(IdEdit10).B) < 5, 1, "large, " What ": sandbox and the middle button end at the same height"), Expect(Abs(Box(IdButton2).B - Box(IdEdit10).B) < 12, 1, "large, " What ": buttons " Box(IdButton2).B ", sandbox " Box(IdEdit10).B)
	F_ToggleRightColumn(), Sleep(100), Fields("b", "small, " What), Overlaps(HS4GuiHwnd, "small, " What), Inside(HS4GuiHwnd, "small, " What), OnScreen(HS4GuiHwnd, "small, " What), Expect(Box(IdButton5b).B - Box(IdEdit10b).B < 12, 1, "small, " What ": middle button"), F_ToggleRightColumn(), Sleep(60)
	c_FontType := OldFont, c_FontSize := OldSize
	return "height of a field " H " px"
}
for T_Item in [["Consolas", 10], ["Calibri", 10], ["Verdana", 8], ["Arial", 9], ["Courier", 10]]
	Step("layout, " T_Item[1] " " T_Item[2], ((p) => BothWindows(p*)).Bind(T_Item))
TwoLines()	;the font of the user, screen 1920 x 1080 with the scale 150%: both lines of a field are visible in the large window
{
	global
	Build("Consolas", 10), Expect(Box(IdEdit2).H >= 2 * c_HofText * A_ScreenDPI / 96, 1, "height " Box(IdEdit2).H ", line " c_HofText * A_ScreenDPI / 96)
}
Step("two lines in each field", TwoLines)
FieldHeights()	;the height depends on the screen: from two lines to one line, the gap stays
{
	global
	local Two := c_HofHotstring, One := c_HofEdit, H, Work
	Expect(Two > One, 1), Expect(F_FieldHeight(200, 150, 2000), Two, "high screen"), Expect(F_FieldHeight(200, 150, 300), One, "very low screen")
	for Work in [560, 600, 640, 680, 720]
		H := F_FieldHeight(200, 150, Work), Expect(H >= One and H <= Two, 1, "screen " Work ": " H), Expect(H = One or 200 + 7 * H + 6 * c_FieldGap + 150 <= Work, 1, "screen " Work ": fits, " H)
}
Step("height of the fields", FieldHeights)
SavedPosition()	;of the user: 955 x 548 at 751, 415. The window was smaller then
{
	global
	local R := Buffer(16, 0)
	Build("Consolas", 10), ini_WhichGui := "HS3", ini_HS3GuiMaximized := false, ini_HS3WindoPos := {X: 751, Y: 415, W: 955, H: 548}, f_MainGUIresizing := true, F_GUIInit(), Sleep(100), WinMove(751, 415, , , HS3GuiHwnd), F_KeepOnScreen(HS3GuiHwnd)
	OnScreen(HS3GuiHwnd, "saved position"), DllCall("GetClientRect", "Ptr", HS3GuiHwnd, "Ptr", R), Expect(Round(NumGet(R, 12, "Int") * 96 / A_ScreenDPI) >= HS3MinHeight - 1, 1, "height " NumGet(R, 12, "Int") " px, minimum " HS3MinHeight), Fields("", "saved position"), Overlaps(HS3GuiHwnd, "saved position"), Inside(HS3GuiHwnd, "saved position")
}
Step("saved position and size", SavedPosition)
WithoutSandbox()
{
	global
	Build("Consolas", 10), F_ToggleSandbox(), Sleep(80), Overlaps(HS3GuiHwnd, "large, no sandbox"), Inside(HS3GuiHwnd, "large, no sandbox"), F_ToggleRightColumn(), Sleep(80), Overlaps(HS4GuiHwnd, "small, no sandbox"), Inside(HS4GuiHwnd, "small, no sandbox"), F_ToggleSandbox(), Sleep(80), Overlaps(HS4GuiHwnd, "small, sandbox again"), Inside(HS4GuiHwnd, "small, sandbox again"), OnScreen(HS4GuiHwnd, "small, sandbox again"), F_ToggleRightColumn(), Sleep(60)
}
Step("without the sandbox", WithoutSandbox)
Bigger()	;the window is resized by the user
{
	global
	Build("Consolas", 10), WinMove(0, 0, 1700, 1060, HS3GuiHwnd), Sleep(150), Fields("", "resized"), Overlaps(HS3GuiHwnd, "resized"), Inside(HS3GuiHwnd, "resized")
}
Step("resized window", Bigger)
