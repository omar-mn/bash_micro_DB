# Bash Database Management System

A small command-line database management system built with **Bash scripting**.

The project uses directories and plain text files to represent databases, tables, columns, and rows.  
It provides a simple interactive menu system using Bash `select`.

---

## Project Overview

The application is organized as a hierarchy of interactive menus:

```text
main.sh
│
├── Create-DB
│   └── Enter database name
│       ├── Validate name
│       ├── Check if DB already exists
│       └── Create DB directory
│
├── Delete-DB
│   └── Enter database name
│       ├── Check if DB exists
│       └── Delete DB directory
│
├── List-DB
│   └── Display all databases
│
├── Connect-to-DB
│   └── Enter database name
│       │
│       └── table.sh
│           │
│           ├── Create-table
│           │   ├── Enter table name
│           │   ├── Validate name
│           │   ├── Check if table exists
│           │   ├── Enter column names
│           │   ├── Check for repeated columns
│           │   └── Create table file
│           │
│           ├── Delete-table
│           │   ├── Enter table name
│           │   ├── Check if table exists
│           │   └── Delete table file
│           │
│           ├── List-tables
│           │   └── Display all tables in the current DB
│           │
│           ├── Edit-table
│           │   └── row.sh
│           │       │
│           │       ├── Insert
│           │       │   ├── Enter row values
│           │       │   ├── Validate number of values
│           │       │   ├── Generate row ID
│           │       │   └── Insert row
│           │       │
│           │       ├── Delete-row
│           │       │   ├── Enter row ID
│           │       │   └── Delete matching row
│           │       │
│           │       ├── Edit-value
│           │       │   ├── Enter <value>:<replacement>
│           │       │   └── Replace the value
│           │       │
│           │       └── Get-back
│           │           └── Exit table editing
│           │
│           ├── Select-query
│           │   └── Display the table content
│           │
│           └── Get-back
│               └── Exit the current database
│
└── Exit
    └── Terminate the application
```

### Data Representation

The application maps database concepts to the file system:

```text
DB/
├── database_1/
│   ├── table_1
│   └── table_2
│
└── database_2/
    └── table_1
```

Each table is stored as a plain text file.

The first line represents the column names.  
Rows are stored underneath it as comma-separated values.

Example:

```text
id,first_name,last_name
1,John,Doe
2,Jane,Smith
```

---

# Files

## 1. `global.sh`

`global.sh` contains shared helper functions and ANSI color variables used by the other scripts.

It is loaded with:

```bash
source ./global.sh
```

### `db_exist()`

```bash
db_exist() {
    db_name=$1
    ...
}
```

Checks whether a database directory exists inside `./DB`.

**Parameter:**
- `db_name` - name of the database to check

**Returns:**
- `true` if the database exists
- `false` otherwise

Used mainly by `main.sh` before creating, deleting, or connecting to a database.

---

### `table_exist()`

```bash
table_exist() {
    db_name=$1
    table_name=$2
    ...
}
```

Checks whether a table exists inside a specific database directory.

**Parameters:**
- `db_name` - database name
- `table_name` - table name

**Returns:**
- `true` if the table exists
- `false` otherwise

Used by `table.sh` before creating, deleting, editing, or querying a table.

---

### `start_letter()`

```bash
start_letter() {
    name=$1
    ...
}
```

Validates that the first character of a name is a lowercase English letter (`a-z`).

**Parameter:**
- `name` - database or table name

**Returns:**
- `true` if the name starts with a lowercase letter
- `false` otherwise

This is used when creating databases and tables.

---

### `is_repeated_columns()`

```bash
is_repeated_columns() {
    name=$1[@]
    columns=("${!name}")
    ...
}
```

Checks whether the supplied column names contain duplicates.

The function compares every column against the columns that come after it.

**Parameter:**
- An array of column names

**Returns:**
- `true` if a duplicate column name is found
- `false` if all column names are unique

---

### Color Variables

`global.sh` also defines ANSI escape-code variables such as:

```bash
${BRed}
${BGreen}
${BBlue}
${UGreen}
${Color_Off}
```

These are used to format terminal output, especially success and error messages.

---

# 2. `main.sh`

`main.sh` is the entry point of the application.

It loads `global.sh`, defines the database-level operations, and starts the main menu.

```bash
source ./global.sh
```

---

## `options()`

Displays the main database management menu.

Available options:

```text
Create-DB
Delete-DB
List-DB
Connect-to-DB
Exit
```

It uses Bash `select` to let the user choose an action.

Depending on the selected option, it calls the corresponding function.

For example:

```text
Create-DB       -> create_db()
Delete-DB       -> delete_db()
Connect-to-DB   -> connect_to_db()
```

---

## `create_db()`

Creates a new database.

### Flow

1. Ask the user for the database name.
2. Validate the first character using `start_letter()`.
3. Check whether the database already exists using `db_exist()`.
4. Create a directory under `./DB/`.
5. Return to the main menu.

Example structure after creation:

```text
DB/
└── my_database/
```

---

## `delete_db()`

Deletes an existing database.

### Flow

1. Ask for the database name.
2. Check existence using `db_exist()`.
3. Remove the database directory with `rm -rf`.
4. Return to the main menu.

---

## `connect_to_db()`

Connects to an existing database.

### Flow

1. Ask for the database name.
2. Check whether it exists.
3. Execute `table.sh` and pass the database name as an argument.
4. `table.sh` becomes responsible for table-level operations.

Example:

```bash
./table.sh my_database
```

---

# 3. `table.sh`

`table.sh` manages tables inside a selected database.

The database name is received from `main.sh`:

```bash
db_name=$1
```

It then provides the table-level menu.

---

## `options()`

Displays the table management menu:

```text
Create-table
Delete-table
List-tables
Edit-table
Select-query
Get-back
```

Each option calls a specific function.

---

## `create_table()`

Creates a new table inside the current database.

### Flow

1. Ask for the table name.
2. Validate the first character with `start_letter()`.
3. Check whether the table already exists with `table_exist()`.
4. Ask for the column names.
5. Convert the space-separated input into comma-separated fields.
6. Add `id` as the first column.
7. Check for duplicate columns using `is_repeated_columns()`.
8. Create the table file and write the column names.

Example input:

```text
first_name last_name email
```

Stored as:

```text
id,first_name,last_name,email
```

---

## `delete_table()`

Deletes a table from the current database.

### Flow

1. Ask for the table name.
2. Check whether the table exists.
3. Remove the corresponding table file.
4. Return to the table menu.

---

## `edit_table()`

Opens the row-management menu for a selected table.

### Flow

1. Ask for the table name.
2. Check whether the table exists.
3. Execute the row-management script and pass both the database and table names.

The row operations are handled by `row.sh`.

Conceptually:

```bash
./row.sh <db_name> <table_name>
```

---

## `select_query()`

Displays the contents of a selected table.

### Flow

1. Ask for the table name.
2. Check whether the table exists.
3. Read the table header.
4. Ask which columns should be displayed.
5. Display the table using `csvlook`.

The current implementation displays the complete table content with:

```bash
cat ./DB/$db_name/$table_name | csvlook
```

So the entered column selection is currently only used for the prompt and is not applied as an actual column filter.

---

# 4. `row.sh`

`row.sh` handles row-level operations for a selected table.

It receives:

```bash
db_name=$1
table_name=$2
```

The row management menu contains:

```text
Insert
Delete-row
Edit-value
Get-back
```

---

## `options()`

Displays the row-management menu and routes the user to the appropriate operation.

---

## `insert()`

Inserts a new row into the current table.

### Flow

1. Read values from the user.
2. Convert the entered values into comma-separated data.
3. Read the table columns.
4. Compare the number of entered values with the number of table columns.
5. Find the current highest row ID.
6. Generate the next ID.
7. Append the new row to the table file.

Example:

```text
id,first_name,last_name
1,John,Doe
2,Jane,Smith
```

When inserting another row, the function calculates the next ID and appends it.

---

## `delete_row()`

Deletes a row by its ID.

### Flow

1. Ask for the row ID.
2. Search for a matching line.
3. If found, remove the line with `sed -i`.
4. Otherwise, display an error message.

Example:

```text
enter raw id you want to delete: 2
```

This removes the row containing the specified ID.

---

## `edit_value()`

Replaces a value inside the table.

The user provides the value in this form:

```text
<value>:<replacement>
```

Example:

```text
John:Ahmed
```

The function:

1. Splits the input around `:`.
2. Extracts the original value.
3. Extracts the replacement value.
4. Searches the table for the original value.
5. Replaces the value using `sed`.

---

## `Get-back`

Exits the current row-management context and returns control to the previous script.

The option uses:

```bash
exit
```

---

# Execution Flow

The application starts from:

```bash
./main.sh
```

From there, the execution flow is:

```text
main.sh
   │
   ├── Database Management
   │
   └── Connect-to-DB
          │
          ▼
      table.sh
          │
          ├── Table Management
          │
          └── Edit-table
                 │
                 ▼
              row.sh
                 │
                 └── Row Management
```

Shared validation and helper functions are provided by:

```text
global.sh
```

So the overall structure is:

```text
main.sh
   ├── global.sh
   └── table.sh
          ├── global.sh
          └── row.sh
                 └── global.sh
```

---

# Requirements

The project requires a Bash environment and the following command-line utilities used by the scripts:

- `bash`
- `ls`
- `grep`
- `mkdir`
- `rm`
- `sed`
- `awk`
- `head`
- `cat`
- `sort`
- `csvlook`

`csvlook` is used to display table data in a formatted table.

---

# Running the Project

Make sure the scripts are executable:

```bash
chmod +x main.sh table.sh row.sh global.sh
```

Then create the database storage directory if it does not already exist:

```bash
mkdir -p DB
```

Run the application:

```bash
./main.sh
```

---

# Notes

This project is a lightweight educational implementation of database concepts using Bash and the Linux file system rather than a real DBMS.

The implementation focuses on:

- Bash functions
- Arrays
- Conditional statements
- Loops
- `case`
- `select`
- File and directory manipulation
- Text processing with Unix utilities
- Passing arguments between shell scripts
- Basic data validation

The commented-out `Add-column` and `Delete-column` options in `row.sh` are not part of the current implemented functionality.
