---
title: DataFrame API
sidebar_label: DataFrame API
---

# DataFrame API Reference

`DataFrame` represents an in-memory tabular dataset backed by an Apache Arrow `StructArray`. Memory buffers are owned by Rust and managed in Mojo via RAII release callbacks.

```mojo
from molars import DataFrame
```

## Definition

```mojo
struct DataFrame(Movable, Writable):
    var _table: ManagedArrowTable
    var _col_names: List[String]
    var _col_formats: List[String]
```

### Traits

- **`Movable`**: Enables move constructor semantics without copying underlying memory.
- **`Writable`**: Formats the table for terminal output via `print(df)` or custom writers.

---

## Constructors

### `read_csv`

```mojo
@staticmethod
def read_csv(path: String, try_parse_dates: Bool = False) raises -> DataFrame
```

Reads a CSV file into a `DataFrame` using the Polars multithreaded reader. Set `try_parse_dates=True` to automatically parse ISO-8601 date and datetime strings into native `Date` (`tdD`) and `Datetime` (`ts*`) columns.

- **Parameters**:
  - `path` (`String`): Path to the CSV file.
  - `try_parse_dates` (`Bool`): Automatically parse date/datetime columns when `True` (default `False`).
- **Returns**: `DataFrame` containing the parsed columns.
- **Raises**: `Error` if the file cannot be opened, contains invalid UTF-8 in the path, or cannot be parsed.

```mojo
var df = DataFrame.read_csv("data.csv")
var dated_df = DataFrame.read_csv("events.csv", try_parse_dates=True)
```

---

### `read_parquet`

```mojo
@staticmethod
def read_parquet(path: String) raises -> DataFrame
```

Reads an Apache Parquet file into a `DataFrame`.

- **Parameters**:
  - `path` (`String`): Path to the Parquet file.
- **Returns**: `DataFrame` containing the parsed columns.
- **Raises**: `Error` if the file is missing or Parquet metadata is corrupt.

```mojo
var df = DataFrame.read_parquet("data.parquet")
```

---

### `sql`

```mojo
@staticmethod
def sql(query: String, table_name: String, file_path: String) raises -> DataFrame
```

Executes a SQL query against a dataset using the Polars `SQLContext` query engine. Supports joins, aggregations, filtering, and sorting before ingesting results into Mojo.

- **Parameters**:
  - `query` (`String`): SQL query string (e.g. `"SELECT id, AVG(val) FROM t GROUP BY id"`).
  - `table_name` (`String`): Identifier used in the `FROM` clause.
  - `file_path` (`String`): Path to the backing CSV or Parquet file.
- **Returns**: `DataFrame` containing query results.
- **Raises**: `Error` on syntax error, query planner failure, or file read error.

```mojo
var df = DataFrame.sql(
    "SELECT name, score FROM students WHERE score >= 80 ORDER BY score DESC",
    "students",
    "tests/sample.csv"
)
```

---

## Dimensions and Metadata

### `num_rows` / `height`

```mojo
def num_rows(self) -> Int
def height(self) -> Int
```

Returns the number of rows in the table.

### `num_cols` / `width`

```mojo
def num_cols(self) -> Int
def width(self) -> Int
```

Returns the number of columns in the table.

### `shape`

```mojo
def shape(self) -> Tuple[Int, Int]
```

Returns table dimensions as a `(rows, columns)` tuple.

```mojo
var shape = df.shape()
print("Rows:", shape[0], "Columns:", shape[1])
```

### `column_names`

```mojo
def column_names(self) -> List[String]
```

Returns an ordered list of column names.

### `column_index`

```mojo
def column_index(self, name: String) raises -> Int
```

Returns the zero-based index of a column. Raises `Error` if the column name does not exist.

---

## Column Access

Columns can be retrieved by name or index. Both methods return a zero-copy `Series` view over the Arrow buffers.

### `column`

```mojo
def column(self, name: String) raises -> Series
def column(self, idx: Int) raises -> Series
```

### Subscript Operator (`__getitem__`)

```mojo
def __getitem__(self, name: String) raises -> Series
def __getitem__(self, idx: Int) raises -> Series
```

```mojo
var by_name = df["price"]
var by_idx = df[0]
```

---

## Writers and Exporters

### `write_csv`

```mojo
def write_csv(self, path: String) raises
```

Writes the DataFrame to a CSV file on disk.

```mojo
df.write_csv("output.csv")
```

### `write_parquet`

```mojo
def write_parquet(self, path: String) raises
```

Writes the DataFrame to an Apache Parquet file on disk.

```mojo
df.write_parquet("output.parquet")
```

---

## In-Memory Construction & Stacking

### `DataFrameBuilder`

Construct a `DataFrame` directly in memory from Mojo columns without writing temporary files to disk:

```mojo
from molars import DataFrameBuilder

var builder = DataFrameBuilder()
var ids: List[Int64] = [1, 2, 3]
var names: List[String] = ["Alice", "Bob", "Charlie"]
var scores: List[Float64] = [95.5, 82.0, 78.5]
var active: List[Bool] = [True, False, True]

builder.add_column("id", ids)
builder.add_column("name", names)
builder.add_column("score", scores)
builder.add_column("active", active)
var df = builder^.build()
```

Supported column types for `add_column` and `with_column`: `List[Float64]`, `List[Float32]`, `List[Int64]`, `List[Int32]`, `List[Bool]`, `BooleanSeries`, and `List[String]`. Each overload also accepts an optional third `valid: List[Bool]` validity mask (`True` = valid, `False` = null).

### `with_column`

Adds a new column or replaces an existing column of the same name, returning a new `DataFrame`:

```mojo
var df2 = df.with_column("adjusted_score", df["score"] * 1.05)
var df3 = df2.with_column("is_high", df["score"] > 85.0)
```

### `vstack` and `hstack`

```mojo
def vstack(self, other: DataFrame) raises -> DataFrame
def hstack(self, other: DataFrame) raises -> DataFrame
```

Stacks two DataFrames vertically (matching schemas) or horizontally (matching heights).

---

## Table Slicing & Projection

### `head` and `tail`

```mojo
def head(self, n: Int = 5) raises -> DataFrame
def tail(self, n: Int = 5) raises -> DataFrame
```

Returns the first or last `n` rows of the DataFrame as a new DataFrame view.

```mojo
var first_five = df.head(5)
var last_two = df.tail(2)
```

### `select` and `drop`

```mojo
def select(self, columns: List[String]) raises -> DataFrame
def drop(self, columns: List[String]) raises -> DataFrame
```

Selects a subset of columns or drops specific columns, returning a new projected DataFrame.

```mojo
var sub_df = df.select(["name", "score"])
var no_counts = df.drop(["count"])
```

### `rename`

```mojo
def rename(self, old_name: String, new_name: String) raises -> DataFrame
```

Renames a column, returning a new DataFrame with the updated column name.

```mojo
var renamed = df.rename("score", "rating")
```

---

## Filtering, Sorting, Joins & Null Remediation

### `filter`

```mojo
def filter(self, mask: BooleanSeries) raises -> DataFrame
def filter(self, mask: List[Bool]) raises -> DataFrame
```

Filters rows using a `BooleanSeries` (produced by `Series` comparison operators or `is_null()` / `is_not_null()`) or a `List[Bool]`.

```mojo
var top = df.filter((df["score"] > 85.0) & (df["count"] <= 40))
```

### `sort`

```mojo
def sort(self, by: String, descending: Bool = False, nulls_last: Bool = False) raises -> DataFrame
def sort(self, by: List[String], descending: Bool = False, nulls_last: Bool = False) raises -> DataFrame
def sort(self, by: List[String], descending: List[Bool], nulls_last: Bool = False) raises -> DataFrame
```

Sorts the DataFrame by one or more columns with optional per-column direction and `nulls_last` ordering.

```mojo
var ordered = df.sort(["dept", "score"], [False, True], nulls_last=True)
```

### `join`

```mojo
def join(self, other: DataFrame, on: String = "", how: String = "inner") raises -> DataFrame
def join(self, other: DataFrame, *, left_on: String, right_on: String, how: String = "inner") raises -> DataFrame
def join(self, other: DataFrame, on: List[String], how: String = "inner") raises -> DataFrame
def join(self, other: DataFrame, *, left_on: List[String], right_on: List[String], how: String = "inner") raises -> DataFrame
```

Joins two in-memory DataFrames. Supported `how` strategies: `"inner"`, `"left"`, `"right"`, `"full"` (or `"outer"`), `"semi"`, `"anti"`, and `"cross"`.

```mojo
var merged = left.join(right, on="id", how="left")
var matched = left.join(right, left_on="user_id", right_on="id", how="inner")
```

### `drop_nulls`, `fill_null`, and `fill_null_strategy`

```mojo
def drop_nulls(self) raises -> DataFrame
def drop_nulls(self, subset: String) raises -> DataFrame
def drop_nulls(self, subset: List[String]) raises -> DataFrame

def fill_null(self, column: String, value: Float64) raises -> DataFrame
def fill_null(self, column: String, value: Int64) raises -> DataFrame
def fill_null(self, column: String, value: String) raises -> DataFrame
def fill_null_strategy(self, strategy: String, column: String = "") raises -> DataFrame
```

Drops rows with null values (across all columns or a subset) or replaces nulls with a scalar value or strategy (`"forward"`, `"backward"`, `"min"`, `"max"`, `"mean"`, `"zero"`, `"one"`).

```mojo
var clean = df.drop_nulls("score")
var filled = df.fill_null("score", 0.0)
var ffilled = df.fill_null_strategy("forward", "score")
```

---

## GroupBy & Aggregations

`DataFrame` provides high-performance grouping and aggregations backed by Polars' parallel multithreaded groupby engine:

### Methods

```mojo
def group_by(self, keys: List[String]) -> GroupBy
def group_by(self, key: String) -> GroupBy
def group_by(self, keys: String, aggs: String) raises -> DataFrame

# Aliases
def groupby(self, keys: List[String]) -> GroupBy
def groupby(self, key: String) -> GroupBy
def groupby(self, keys: String, aggs: String) raises -> DataFrame
```

### `GroupBy` Object

```mojo
def agg(self, aggs_csv: String) raises -> DataFrame
def sum(self, cols_csv: String) raises -> DataFrame
def mean(self, cols_csv: String) raises -> DataFrame
def count(self) raises -> DataFrame
```

### Supported Aggregations
- `sum`: Column sum
- `mean` or `avg`: Arithmetic mean
- `min`: Minimum value
- `max`: Maximum value
- `count`: Group row count
- `std`: Sample standard deviation
- `var`: Sample variance
- `first`: First group value
- `last`: Last group value

Aggregation specifications can also assign custom column aliases using `col:op:alias`:

```mojo
# Fluent aggregation with custom aliases
var grp = df.group_by(["dept"]).agg("sales:sum:total_sales,sales:mean,rating:mean")

# Quick aggregation shortcuts
var sum_df = df.group_by("dept").sum("sales,bonus")
var avg_df = df.group_by("dept").mean("rating")
var count_df = df.group_by("dept").count()

# One-liner convenience
var res = df.group_by("dept", "sales:sum,rating:mean")
```

---

## Display & Terminal Output

`DataFrame` implements Mojo's `Writable` trait. Calling `print(df)` outputs the shape, column names, Arrow data types, and a preview of up to 5 rows:

```
shape: (5, 4)
id | name | score | count
i64 | str | f64 | i64
---+---+---+---
1 | Alice | 95.5 | 10
2 | Bob | 82.0 | 20
3 | Charlie | 88.5 | 30
4 | David | 79.0 | 40
5 | Eve | 90.5 | 50
```
