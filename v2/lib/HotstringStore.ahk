/*
	Purpose:	Database of definitions d(t, o, h) with import from / export to library files (.csv).
	Notes:	Library file format: options‖triggerstring‖function‖EnDis‖hotstring‖comment
			Duplicated triggerstrings are allowed on purpose: they exist in the current libraries. See Duplicates().
*/
#Requires AutoHotkey v2.0
#Include SQLite.ahk

class T_HotstringStore
{
	static Delimiter := "‖"

	__New(Path)
	{
		this.Db := T_SQLite(Path)
		this.Db.Run("PRAGMA journal_mode=WAL")
		this.Db.Run("PRAGMA foreign_keys=ON")
		if (this.Db.Scalar("PRAGMA user_version") = 0)
			this.Db.Transaction(() => this.CreateSchema())
	}

	Close() => this.Db.Close()

	CreateSchema()
	{
		this.Db.Run("CREATE TABLE IF NOT EXISTS library (id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE COLLATE NOCASE, preamble TEXT NOT NULL DEFAULT '', eol TEXT NOT NULL, final_eol INTEGER NOT NULL DEFAULT 1, layer INTEGER NOT NULL DEFAULT 1)")
		this.Db.Run("CREATE TABLE IF NOT EXISTS definition (id INTEGER PRIMARY KEY, library_id INTEGER NOT NULL REFERENCES library(id) ON DELETE CASCADE, position INTEGER NOT NULL, options TEXT NOT NULL, triggerstring TEXT NOT NULL, trigger_key TEXT NOT NULL, function TEXT NOT NULL, enabled INTEGER NOT NULL, hotstring TEXT NOT NULL, comment TEXT NOT NULL, gap INTEGER NOT NULL DEFAULT 0)")
		this.Db.Run("CREATE INDEX IF NOT EXISTS definition_key ON definition (trigger_key)")
		this.Db.Run("CREATE INDEX IF NOT EXISTS definition_library ON definition (library_id, position)")
		this.Db.Run("PRAGMA user_version=1")
	}

	; - - - - - - - - - - - - - - definitions - - - - - - - - - - - - - -
	Add(Library, Options, Trigger, Fun, Hotstring, Comment := "", Enabled := true)	;returns id of the new definition
	{
		if (Trigger = "")
			throw ValueError("Triggerstring is empty", -1)
		this.CheckFields(Options, Trigger, Fun, Hotstring, Comment)
		local LibId := this.LibraryId(Library)
		this.Db.Run("INSERT INTO definition (library_id, position, options, triggerstring, trigger_key, function, enabled, hotstring, comment) VALUES (?1, (SELECT IFNULL(MAX(position), 0) + 1 FROM definition WHERE library_id = ?1), ?2, ?3, ?4, ?5, ?6, ?7, ?8)"
			, LibId, String(Options), String(Trigger), StrLower(Trigger), String(Fun), Enabled ? 1 : 0, String(Hotstring), String(Comment))
		return this.Db.LastId()
	}

	Update(Id, Options, Trigger, Fun, Hotstring, Comment, Enabled)
	{
		if (Trigger = "")
			throw ValueError("Triggerstring is empty", -1)
		this.CheckFields(Options, Trigger, Fun, Hotstring, Comment)
		this.Db.Run("UPDATE definition SET options=?, triggerstring=?, trigger_key=?, function=?, enabled=?, hotstring=?, comment=? WHERE id=?"
			, String(Options), String(Trigger), StrLower(Trigger), String(Fun), Enabled ? 1 : 0, String(Hotstring), String(Comment), Id)
		if (this.Db.Changes() != 1)
			throw TargetError("Definition does not exist", -1, Id)
	}

	Delete(Id)
	{
		this.Db.Run("DELETE FROM definition WHERE id=?", Id)
		if (this.Db.Changes() != 1)
			throw TargetError("Definition does not exist", -1, Id)
	}

	Find(Trigger)	;not case sensitive, in all libraries
	{
		return this.ToObjects(this.Db.Query("SELECT d.id, l.name, d.options, d.triggerstring, d.function, d.enabled, d.hotstring, d.comment, l.layer FROM definition d JOIN library l ON l.id=d.library_id WHERE d.trigger_key=? ORDER BY d.id", StrLower(Trigger)))
	}

	Tips(Prefix, Limit := 10)	;triggerstring tips: enabled definitions which start with Prefix
	{
		local Key := StrLower(Prefix)
		return this.ToObjects(this.Db.Query("SELECT d.id, l.name, d.options, d.triggerstring, d.function, d.enabled, d.hotstring, d.comment, l.layer FROM definition d JOIN library l ON l.id=d.library_id WHERE d.trigger_key >= ?1 AND d.trigger_key < ?2 AND d.enabled=1 ORDER BY d.trigger_key, d.id LIMIT ?3", Key, Key . Chr(0xFFFF), Limit))
	}

	Definitions(Library)
	{
		return this.ToObjects(this.Db.Query("SELECT d.id, l.name, d.options, d.triggerstring, d.function, d.enabled, d.hotstring, d.comment, l.layer FROM definition d JOIN library l ON l.id=d.library_id WHERE l.name=? ORDER BY d.position", String(Library)))
	}

	Duplicates()	;exactly the same triggerstring more than once in one library: array of [library, triggerstring, count]
	{
		return this.Db.Query("SELECT l.name, d.triggerstring, COUNT(*) FROM definition d JOIN library l ON l.id=d.library_id GROUP BY l.id, d.triggerstring HAVING COUNT(*) > 1 ORDER BY l.name, d.triggerstring")
	}

	Count() => this.Db.Scalar("SELECT COUNT(*) FROM definition")

	; - - - - - - - - - - - - - - libraries - - - - - - - - - - - - - -
	Libraries()
	{
		local Out := [], Row
		for Row in this.Db.Query("SELECT name FROM library ORDER BY name")
			Out.Push(Row[1])
		return Out
	}

	CreateLibrary(Name, Preamble := "", Eol := "`r`n", FinalEol := true, Layer := 1)
	{
		this.Db.Run("INSERT INTO library (name, preamble, eol, final_eol, layer) VALUES (?, ?, ?, ?, ?)", String(Name), Preamble, Eol, FinalEol ? 1 : 0, Layer)
		return this.Db.LastId()
	}

	LibraryId(Name)
	{
		local Id := this.Db.Scalar("SELECT id FROM library WHERE name=?", String(Name))
		if (Id = "")
			throw TargetError("Library does not exist", -1, Name)
		return Id
	}

	; - - - - - - - - - - - - - - import / export - - - - - - - - - - - - - -
	;Existing library of the same name is replaced. File with malformed lines is refused, unless SkipMalformed is set: nothing is lost silently.
	;Returns {Name, Count, Malformed: [{Line, Text, Reason}]}
	ImportCsv(Path, SkipMalformed := false, Layer := 1, Name := "")
	{
		if (Name = "")
			SplitPath(Path, , , , &Name)
		local P := T_HotstringStore.ParseCsv(T_HotstringStore.ReadUtf8(Path))
		if (P.Malformed.Length and !SkipMalformed)
			throw ValueError("Malformed line " P.Malformed[1].Line " (" P.Malformed[1].Reason ")" (P.Malformed.Length > 1 ? " and " P.Malformed.Length - 1 " more" : ""), -1, Path)
		this.Db.Transaction(() => this.ReplaceLibrary(Name, P, Layer))
		return {Name: Name, Count: P.Rows.Length, Malformed: P.Malformed}
	}

	ReplaceLibrary(Name, P, Layer)
	{
		local LibId, Stmt, i, R
		this.Db.Run("DELETE FROM library WHERE name=?", String(Name))
		LibId := this.CreateLibrary(Name, P.Preamble, P.Eol, P.FinalEol, Layer)
		Stmt := this.Db.Prepare("INSERT INTO definition (library_id, position, options, triggerstring, trigger_key, function, enabled, hotstring, comment, gap) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)")
		for i, R in P.Rows
			Stmt.Bind(LibId, i, R[1], R[2], StrLower(R[2]), R[3], R[4] = "En" ? 1 : 0, R[5], R[6], R[7]).Step()
	}

	ExportCsv(Library, Path)	;the old file is replaced only after the new one is completely written
	{
		local Text := this.LibraryToCsv(Library), Tmp := Path ".tmp", F
		F := FileOpen(Tmp, "w", "UTF-8")	;UTF-8 with BOM, required by Hotstrings
		F.Write(Text)
		F.Close()
		FileMove(Tmp, Path, true)
	}

	LibraryToCsv(Library)
	{
		local L := this.Db.Query("SELECT preamble, eol, final_eol FROM library WHERE name=?", String(Library)), Text := "", R, s := T_HotstringStore.Delimiter
		if (!L.Length)
			throw TargetError("Library does not exist", -1, Library)
		for R in this.Db.Query("SELECT d.options, d.triggerstring, d.function, d.enabled, d.hotstring, d.comment, d.gap FROM definition d WHERE d.library_id=? ORDER BY d.position", this.LibraryId(Library))
		{
			Text .= A_Index > 1 ? L[1][2] : ""
			loop R[7]
				Text .= L[1][2]
			Text .= R[1] s R[2] s R[3] s (R[4] ? "En" : "Dis") s R[5] s R[6]
		}
		return L[1][1] Text (Text != "" and L[1][3] ? L[1][2] : "")
	}

	static ReadUtf8(Path)	;file which is not a correct UTF-8 is refused, otherwise its characters would be silently damaged
	{
		local B := FileRead(Path, "RAW")
		if (B.Size and !DllCall("MultiByteToWideChar", "UInt", 65001, "UInt", 8, "Ptr", B, "Int", B.Size, "Ptr", 0, "Int", 0, "Int"))	;8 = MB_ERR_INVALID_CHARS
			throw ValueError("File is not UTF-8", -1, Path)
		return FileRead(Path, "UTF-8")
	}

	static ParseCsv(Text)
	{
		local Out := {Preamble: "", Eol: InStr(Text, "`r`n") ? "`r`n" : "`n", FinalEol: SubStr(Text, -1) = "`n", Rows: [], Malformed: []}
			, Comment := false, Raw, Line, Fields, Reason, Gap := 0	;Gap = empty lines before definition
		loop parse, Text, "`n"
		{
			Raw := A_LoopField, Line := Trim(Raw, " `t`r")
			if (Comment or SubStr(Line, 1, 2) = "/*")
			{
				Comment := SubStr(Line, -2) != "*/"
				if (!Out.Rows.Length)
					Out.Preamble .= Raw "`n"
				else
					Out.Malformed.Push({Line: A_Index, Text: Line, Reason: "comment between definitions"})
				continue
			}
			if (Line = "" or SubStr(Line, 1, 1) = ";" and !InStr(Line, T_HotstringStore.Delimiter))
			{
				if (!Out.Rows.Length)
					Out.Preamble .= Raw "`n"
				else if (Line = "")
					Gap++
				else
					Out.Malformed.Push({Line: A_Index, Text: Line, Reason: "comment between definitions"})
				continue
			}
			Fields := StrSplit(RTrim(Raw, "`r"), T_HotstringStore.Delimiter)
			Reason := Fields.Length != 6 ? Fields.Length " columns instead of 6"
				: Fields[2] = "" ? "empty triggerstring"
				: Fields[4] != "En" and Fields[4] != "Dis" ? "En / Dis is missing" : ""
			if (Reason != "")
				Out.Malformed.Push({Line: A_Index, Text: Line, Reason: Reason})
			else
				Fields.Push(Gap), Out.Rows.Push(Fields), Gap := 0
		}
		return Out
	}

	CheckFields(Fields*)	;such characters would damage the exported file
	{
		local F
		for F in Fields
			if (InStr(F, T_HotstringStore.Delimiter) or InStr(F, "`n") or InStr(F, "`r"))
				throw ValueError("Field contains column separator or end of line", -1, F)
	}

	ToObjects(Rows)
	{
		local Out := [], R
		for R in Rows
			Out.Push({Id: R[1], Library: R[2], Options: R[3], Trigger: R[4], Function: R[5], Enabled: R[6], Hotstring: R[7], Comment: R[8], Layer: R[9]})
		return Out
	}
}
