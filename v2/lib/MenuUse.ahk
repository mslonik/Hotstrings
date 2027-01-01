/*
	Purpose:	How often each position of a menu with hotstrings was chosen, and the order of positions which follows from it.
	Notes:	The numbers are kept in the database, next to definitions. Definitions and library files do not change. Used by src\MenuOrder.ahk.
*/
#Requires AutoHotkey v2.0

class T_MenuUse
{
	__New(Db)
	{
		this.Db := Db
		this.Db.Run("CREATE TABLE IF NOT EXISTS menu_use (triggerstring TEXT NOT NULL, hotstring TEXT NOT NULL, times INTEGER NOT NULL, PRIMARY KEY (triggerstring, hotstring))")
	}

	Add(Trigger, Item)	;this position was chosen
	{
		this.Db.Run("INSERT OR IGNORE INTO menu_use (triggerstring, hotstring, times) VALUES (?, ?, 0)", String(Trigger), String(Item))
		this.Db.Run("UPDATE menu_use SET times=times + 1 WHERE triggerstring=? AND hotstring=?", String(Trigger), String(Item))
	}

	Times(Trigger)	;position -> how many times it was chosen
	{
		local Row := "", Out := Map()
		for Row in this.Db.Query("SELECT hotstring, times FROM menu_use WHERE triggerstring=?", String(Trigger))
			Out[String(Row[1])] := Row[2]
		return Out
	}

	static Sort(Items, Times)	;the most often chosen first; the same number: the order of the definition
	{
		local Out := [], Item := "", n := 0, Place := 0
		for Item in Items
		{
			n := Times.Get(Item, 0), Place := Out.Length + 1
			while (Place > 1 and Times.Get(Out[Place - 1], 0) < n)
				Place--
			Out.InsertAt(Place, Item)
		}
		return Out
	}
}
