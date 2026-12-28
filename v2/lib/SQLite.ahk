/*
	Purpose:	Thin SQLite wrapper. Uses winsqlite3.dll, which is a part of Windows 10 / 11, so no additional file is necessary.
	Notes:	Values are always bound as parameters, never glued into SQL text.
*/
#Requires AutoHotkey v2.0
#DllLoad winsqlite3.dll

class T_SQLite
{
	Handle := 0

	__New(Path)
	{
		local Buf := Buffer(StrPut(Path, "UTF-8")), h := 0
		StrPut(Path, Buf, "UTF-8")
		local rc := DllCall("winsqlite3\sqlite3_open_v2", "Ptr", Buf, "Ptr*", &h, "Int", 0x6, "Ptr", 0, "Int")	;0x6 = read / write + create
		this.Handle := h
		if (rc != 0)
		{
			local Msg := this.ErrMsg()
			this.Close()
			throw Error("SQLite open: " Msg, -1, Path)
		}
		DllCall("winsqlite3\sqlite3_busy_timeout", "Ptr", h, "Int", 3000)	;several instances may share one file
	}

	__Delete() => this.Close()

	Close()
	{
		if (this.Handle)
			DllCall("winsqlite3\sqlite3_close_v2", "Ptr", this.Handle)
		this.Handle := 0
	}

	ErrMsg() => this.Handle ? StrGet(DllCall("winsqlite3\sqlite3_errmsg16", "Ptr", this.Handle, "Ptr"), "UTF-16") : "no connection"

	Prepare(Sql) => T_SQLiteStmt(this, Sql)

	Query(Sql, Params*)	;returns array of rows, each row is an array of columns
	{
		local Stmt := this.Prepare(Sql), Rows := []
		Stmt.Bind(Params*)
		while (Stmt.Step())
			Rows.Push(Stmt.Row())
		return Rows
	}

	Run(Sql, Params*)
	{
		local Stmt := this.Prepare(Sql)
		Stmt.Bind(Params*)
		while (Stmt.Step())
			continue
	}

	Scalar(Sql, Params*)
	{
		local Rows := this.Query(Sql, Params*)
		return Rows.Length ? Rows[1][1] : ""
	}

	LastId() => DllCall("winsqlite3\sqlite3_last_insert_rowid", "Ptr", this.Handle, "Int64")

	Changes() => DllCall("winsqlite3\sqlite3_changes", "Ptr", this.Handle, "Int")

	Transaction(Fn)	;all or nothing
	{
		local Result
		this.Run("BEGIN IMMEDIATE")
		try
			Result := Fn()
		catch as e
		{
			this.Run("ROLLBACK")
			throw e
		}
		this.Run("COMMIT")
		return Result
	}
}

class T_SQLiteStmt
{
	Handle := 0

	__New(Db, Sql)
	{
		local h := 0
		this.Db := Db
		if (DllCall("winsqlite3\sqlite3_prepare16_v2", "Ptr", Db.Handle, "WStr", Sql, "Int", -1, "Ptr*", &h, "Ptr", 0, "Int") != 0)
			throw Error("SQLite prepare: " Db.ErrMsg(), -1, Sql)
		this.Handle := h
	}

	__Delete()
	{
		if (this.Handle)
			DllCall("winsqlite3\sqlite3_finalize", "Ptr", this.Handle)
		this.Handle := 0
	}

	Bind(Params*)
	{
		local i, v, rc
		DllCall("winsqlite3\sqlite3_reset", "Ptr", this.Handle)
		for i, v in Params
		{
			if (v is Integer)
				rc := DllCall("winsqlite3\sqlite3_bind_int64", "Ptr", this.Handle, "Int", i, "Int64", v, "Int")
			else
				rc := DllCall("winsqlite3\sqlite3_bind_text16", "Ptr", this.Handle, "Int", i, "WStr", v, "Int", StrLen(v) * 2, "Ptr", -1, "Int")	;-1 = SQLITE_TRANSIENT
			if (rc != 0)
				throw Error("SQLite bind: " this.Db.ErrMsg(), -1, i)
		}
		return this
	}

	Step()	;true: row is available, false: finished
	{
		local rc := DllCall("winsqlite3\sqlite3_step", "Ptr", this.Handle, "Int")
		if (rc = 100)
			return true
		if (rc = 101)
			return false
		throw Error("SQLite step: " this.Db.ErrMsg(), -1)
	}

	Row()
	{
		local Out := []
		loop DllCall("winsqlite3\sqlite3_column_count", "Ptr", this.Handle, "Int")
		{
			local c := A_Index - 1
			if (DllCall("winsqlite3\sqlite3_column_type", "Ptr", this.Handle, "Int", c, "Int") = 1)
				Out.Push(DllCall("winsqlite3\sqlite3_column_int64", "Ptr", this.Handle, "Int", c, "Int64"))
			else
			{
				local p := DllCall("winsqlite3\sqlite3_column_text16", "Ptr", this.Handle, "Int", c, "Ptr")
				Out.Push(p ? StrGet(p, "UTF-16") : "")
			}
		}
		return Out
	}
}
