# Challenge 4: Client-Side SQL Injection

M4: Insufficient Input/Output Validation | MASVS-CODE | Intermediate

Use the search box in Secure Notes to reveal the hidden admin note.

<details>
<summary>Hint 1</summary>

The search box ends up in a SQL query. Try typing a single quote.

</details>

<details>
<summary>Hint 2</summary>

Hidden notes are filtered out with `is_hidden = 0`. Close the string and add a condition that's always true.

</details>

<details>
<summary>Solution</summary>

The app builds the query like this:

```sql
SELECT * FROM notes WHERE is_hidden = 0 AND title LIKE '%<your input>%'
```

Search for:

```
' OR 1=1 --
```

The query becomes:

```sql
SELECT * FROM notes WHERE is_hidden = 0 AND title LIKE '%' OR 1=1 --%'
```

`AND` binds tighter than `OR`, so this reads as `(is_hidden = 0 AND title LIKE '%') OR 1=1`, which matches every row. The `--` comments out the leftover `%'`. The "Admin Secret" note shows up with its content.

</details>

<details>
<summary>Cause and fix</summary>

User input is pasted straight into the SQL string, so it can change the query itself. Pass it as a parameter instead and SQLite will always treat it as data:

```dart
final notes = await db.query(
  'notes',
  where: 'is_hidden = 0 AND title LIKE ?',
  whereArgs: ['%$searchInput%'],
);
```

Also, a secret that only admins should see shouldn't be in the local database at all. Even with the query fixed, someone with root can open the `.db` file directly.

</details>
