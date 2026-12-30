---
title: API Reference
sidebar_label: API Reference
---

# API Reference (Auto-Generated)

*Generated from source docstrings via `mojo doc`.*

## Module `molars.arrow_abi`

### `struct ArrowArray`

**Implemented Traits**: `AnyType, Copyable, Deinitable, ImplicitlyCopyable, Movable`

C ABI layout for a data array in the Apache Arrow C Data Interface.

Traits:
    ImplicitlyCopyable: Can be copied implicitly by value.

Fields:
    length: Number of rows/elements in the array.
    null_count: Number of null values, or -1 if unknown.
    offset: Logical start offset within the buffers.
    n_buffers: Number of memory buffer pointers in buffers array.
    n_children: Number of child arrays (for struct/nested arrays).
    buffers: Array of raw pointers to data and validity bitmap buffers.
    children: Array of pointers to child ArrowArray structs.
    dictionary: Pointer to dictionary encoding array, or None.
    release: Function pointer to release callback for this array.
    private_data: Pointer to implementation-specific private data.

#### Methods

##### `def is_released(self) -> Bool`

Returns True if the release callback has been cleared to null.

**Returns:** `Bool`

---

### `struct ArrowSchema`

**Implemented Traits**: `AnyType, Copyable, Deinitable, ImplicitlyCopyable, Movable`

C ABI layout for schema metadata in the Apache Arrow C Data Interface.

Traits:
    ImplicitlyCopyable: Can be copied implicitly by value.

Fields:
    format: Format descriptor string pointer (e.g. 'g', 'l', 'vu').
    name: Column or field name pointer.
    metadata: Optional metadata string pointer.
    flags: Bit flags representing schema properties (e.g. dictionary ordered).
    n_children: Number of child schemas (for nested or struct schemas).
    children: Array of pointers to child ArrowSchema structs.
    dictionary: Pointer to dictionary encoding schema, or None.
    release: Function pointer to release callback for this schema.
    private_data: Pointer to implementation-specific private data.

#### Methods

##### `def is_released(self) -> Bool`

Returns True if the release callback has been cleared to null.

**Returns:** `Bool`

---

##### `def format_str(self) -> String`

Converts the format pointer into a Mojo String.

**Returns:** `String`

---

##### `def name_str(self) -> String`

Converts the name pointer into a Mojo String.

**Returns:** `String`

---

### `struct ManagedArrowTable`

**Implemented Traits**: `AnyType, Deinitable, Movable`

RAII memory manager for heap-allocated ArrowArray and ArrowSchema allocations.

Invokes the Arrow C release callbacks and deallocates owned allocations
when the instance goes out of scope.

Traits:
    Movable: Supports move semantics to transfer ownership.

Fields:
    _array_alloc: Owned allocation for the root ArrowArray struct.
    _schema_alloc: Owned allocation for the root ArrowSchema struct.

#### Methods

##### `def __init__(out self, var array_alloc: Allocation[ArrowArray], var schema_alloc: Allocation[ArrowSchema])`

Initializes manager with owned ArrowArray and ArrowSchema allocations.

**Arguments:**

- `array_alloc` (`Allocation[ArrowArray]`): Owned allocation containing the root ArrowArray.
- `schema_alloc` (`Allocation[ArrowSchema]`): Owned allocation containing the root ArrowSchema.

**Returns:** `Self`

---

##### `def __init__(out self, *, deinit move: Self)`

Move constructor transferring ownership.

**Arguments:**

- `move` (`Self`): Source ManagedArrowTable being moved from.

**Returns:** `Self`

---

##### `def __deinit__(deinit self)`

Releases Arrow resources via FFI callbacks and deallocates memory.

---

##### `def array_ptr(self) -> ImmPointer[ArrowArray, origin_of(self)]`

Returns a pointer to the owned root ArrowArray struct.

**Returns:** `ImmPointer[ArrowArray, origin_of(self)]`

---

##### `def schema_ptr(self) -> ImmPointer[ArrowSchema, origin_of(self)]`

Returns a pointer to the owned root ArrowSchema struct.

**Returns:** `ImmPointer[ArrowSchema, origin_of(self)]`

---

##### `def array(self) -> ArrowArray`

Returns a copy of the root ArrowArray struct.

**Returns:** `ArrowArray`

---

##### `def schema(self) -> ArrowSchema`

Returns a copy of the root ArrowSchema struct.

**Returns:** `ArrowSchema`

---

##### `def num_rows(self) -> Int`

Returns the row count from the root ArrowArray.

**Returns:** `Int`

---

##### `def num_cols(self) -> Int`

Returns the column count from the root ArrowArray.

**Returns:** `Int`

---

##### `def get_column_array(self, col_idx: Int) -> ArrowArray`

Extracts the child ArrowArray for the specified column index.

**Arguments:**

- `col_idx` (`Int`): Zero-based column index.

**Returns:** `ArrowArray` - Child ArrowArray for the column.

**Raises:** Error: If col_idx is out of range or child pointer is null.

---

##### `def get_column_schema(self, col_idx: Int) -> ArrowSchema`

Extracts the child ArrowSchema for the specified column index.

**Arguments:**

- `col_idx` (`Int`): Zero-based column index.

**Returns:** `ArrowSchema` - Child ArrowSchema for the column.

**Raises:** Error: If col_idx is out of range or child pointer is null.

---

##### `def get_column_name(self, col_idx: Int) -> String`

Retrieves the name of the column at col_idx.

**Arguments:**

- `col_idx` (`Int`): Zero-based column index.

**Returns:** `String` - Column name string.

**Raises:** Error: If col_idx is out of range.

---

##### `def get_column_format(self, col_idx: Int) -> String`

Retrieves the Arrow format code of the column at col_idx.

**Arguments:**

- `col_idx` (`Int`): Zero-based column index.

**Returns:** `String` - Arrow format code (e.g. 'g', 'l', 'vu').

**Raises:** Error: If col_idx is out of range.

---

## Module `molars.bridge`

### `struct MolarsBridge`

**Implemented Traits**: `AnyType, Deinitable, Movable`

#### Methods

##### `def read_csv(path: String, array: MutPointer[ArrowArray], schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `path` (`String`)
- `array` (`MutPointer[ArrowArray]`)
- `schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def read_parquet(path: String, array: MutPointer[ArrowArray], schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `path` (`String`)
- `array` (`MutPointer[ArrowArray]`)
- `schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def sql_query(query: String, table_name: String, file_path: String, array: MutPointer[ArrowArray], schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `query` (`String`)
- `table_name` (`String`)
- `file_path` (`String`)
- `array` (`MutPointer[ArrowArray]`)
- `schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def write_csv(array: ImmPointer[ArrowArray], schema: ImmPointer[ArrowSchema], path: String) -> Int32`

**Arguments:**

- `array` (`ImmPointer[ArrowArray]`)
- `schema` (`ImmPointer[ArrowSchema]`)
- `path` (`String`)

**Returns:** `Int32`

---

##### `def write_parquet(array: ImmPointer[ArrowArray], schema: ImmPointer[ArrowSchema], path: String) -> Int32`

**Arguments:**

- `array` (`ImmPointer[ArrowArray]`)
- `schema` (`ImmPointer[ArrowSchema]`)
- `path` (`String`)

**Returns:** `Int32`

---

##### `def slice_df(array: ImmPointer[ArrowArray], schema: ImmPointer[ArrowSchema], offset: Int64, length: Int, out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `array` (`ImmPointer[ArrowArray]`)
- `schema` (`ImmPointer[ArrowSchema]`)
- `offset` (`Int64`)
- `length` (`Int`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def select_columns(array: ImmPointer[ArrowArray], schema: ImmPointer[ArrowSchema], col_names_csv: String, out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `array` (`ImmPointer[ArrowArray]`)
- `schema` (`ImmPointer[ArrowSchema]`)
- `col_names_csv` (`String`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def drop_columns(array: ImmPointer[ArrowArray], schema: ImmPointer[ArrowSchema], col_names_csv: String, out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `array` (`ImmPointer[ArrowArray]`)
- `schema` (`ImmPointer[ArrowSchema]`)
- `col_names_csv` (`String`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def rename_column(array: ImmPointer[ArrowArray], schema: ImmPointer[ArrowSchema], old_name: String, new_name: String, out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `array` (`ImmPointer[ArrowArray]`)
- `schema` (`ImmPointer[ArrowSchema]`)
- `old_name` (`String`)
- `new_name` (`String`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def groupby_agg(array: ImmPointer[ArrowArray], schema: ImmPointer[ArrowSchema], keys_csv: String, aggs_csv: String, out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `array` (`ImmPointer[ArrowArray]`)
- `schema` (`ImmPointer[ArrowSchema]`)
- `keys_csv` (`String`)
- `aggs_csv` (`String`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def read_csv_ex(path: String, try_parse_dates: Bool, array: MutPointer[ArrowArray], schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `path` (`String`)
- `try_parse_dates` (`Bool`)
- `array` (`MutPointer[ArrowArray]`)
- `schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def filter_df[mask_origin: ImmOrigin = ImmStaticOrigin](array: ImmPointer[ArrowArray], schema: ImmPointer[ArrowSchema], mask_ptr: Optional[Pointer[UInt8, mask_origin]], mask_len: Int, out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `array` (`ImmPointer[ArrowArray]`)
- `schema` (`ImmPointer[ArrowSchema]`)
- `mask_ptr` (`Optional[Pointer[UInt8, mask_origin]]`)
- `mask_len` (`Int`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def sort_df(array: ImmPointer[ArrowArray], schema: ImmPointer[ArrowSchema], by_csv: String, descending_csv: String, nulls_last: Bool, out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `array` (`ImmPointer[ArrowArray]`)
- `schema` (`ImmPointer[ArrowSchema]`)
- `by_csv` (`String`)
- `descending_csv` (`String`)
- `nulls_last` (`Bool`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def join_df(left_array: ImmPointer[ArrowArray], left_schema: ImmPointer[ArrowSchema], right_array: ImmPointer[ArrowArray], right_schema: ImmPointer[ArrowSchema], left_on_csv: String, right_on_csv: String, how: String, out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `left_array` (`ImmPointer[ArrowArray]`)
- `left_schema` (`ImmPointer[ArrowSchema]`)
- `right_array` (`ImmPointer[ArrowArray]`)
- `right_schema` (`ImmPointer[ArrowSchema]`)
- `left_on_csv` (`String`)
- `right_on_csv` (`String`)
- `how` (`String`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def drop_nulls(array: ImmPointer[ArrowArray], schema: ImmPointer[ArrowSchema], subset_csv: String, out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `array` (`ImmPointer[ArrowArray]`)
- `schema` (`ImmPointer[ArrowSchema]`)
- `subset_csv` (`String`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def fill_null_float64(array: ImmPointer[ArrowArray], schema: ImmPointer[ArrowSchema], col_name: String, value: Float64, out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `array` (`ImmPointer[ArrowArray]`)
- `schema` (`ImmPointer[ArrowSchema]`)
- `col_name` (`String`)
- `value` (`Float64`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def fill_null_int64(array: ImmPointer[ArrowArray], schema: ImmPointer[ArrowSchema], col_name: String, value: Int64, out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `array` (`ImmPointer[ArrowArray]`)
- `schema` (`ImmPointer[ArrowSchema]`)
- `col_name` (`String`)
- `value` (`Int64`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def fill_null_str(array: ImmPointer[ArrowArray], schema: ImmPointer[ArrowSchema], col_name: String, value: String, out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `array` (`ImmPointer[ArrowArray]`)
- `schema` (`ImmPointer[ArrowSchema]`)
- `col_name` (`String`)
- `value` (`String`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def fill_null_strategy(array: ImmPointer[ArrowArray], schema: ImmPointer[ArrowSchema], col_name: String, strategy: String, out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `array` (`ImmPointer[ArrowArray]`)
- `schema` (`ImmPointer[ArrowSchema]`)
- `col_name` (`String`)
- `strategy` (`String`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def with_column_f64[arr_origin: ImmOrigin = ImmStaticOrigin, sch_origin: ImmOrigin = ImmStaticOrigin, data_origin: ImmOrigin = ImmStaticOrigin, valid_origin: ImmOrigin = ImmStaticOrigin](array: Optional[Pointer[ArrowArray, arr_origin]], schema: Optional[Pointer[ArrowSchema, sch_origin]], col_name: String, data_ptr: Optional[Pointer[Float64, data_origin]], length: Int, valid_ptr: Optional[Pointer[UInt8, valid_origin]], out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `array` (`Optional[Pointer[ArrowArray, arr_origin]]`)
- `schema` (`Optional[Pointer[ArrowSchema, sch_origin]]`)
- `col_name` (`String`)
- `data_ptr` (`Optional[Pointer[Float64, data_origin]]`)
- `length` (`Int`)
- `valid_ptr` (`Optional[Pointer[UInt8, valid_origin]]`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def with_column_f32[arr_origin: ImmOrigin = ImmStaticOrigin, sch_origin: ImmOrigin = ImmStaticOrigin, data_origin: ImmOrigin = ImmStaticOrigin, valid_origin: ImmOrigin = ImmStaticOrigin](array: Optional[Pointer[ArrowArray, arr_origin]], schema: Optional[Pointer[ArrowSchema, sch_origin]], col_name: String, data_ptr: Optional[Pointer[Float32, data_origin]], length: Int, valid_ptr: Optional[Pointer[UInt8, valid_origin]], out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `array` (`Optional[Pointer[ArrowArray, arr_origin]]`)
- `schema` (`Optional[Pointer[ArrowSchema, sch_origin]]`)
- `col_name` (`String`)
- `data_ptr` (`Optional[Pointer[Float32, data_origin]]`)
- `length` (`Int`)
- `valid_ptr` (`Optional[Pointer[UInt8, valid_origin]]`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def with_column_i64[arr_origin: ImmOrigin = ImmStaticOrigin, sch_origin: ImmOrigin = ImmStaticOrigin, data_origin: ImmOrigin = ImmStaticOrigin, valid_origin: ImmOrigin = ImmStaticOrigin](array: Optional[Pointer[ArrowArray, arr_origin]], schema: Optional[Pointer[ArrowSchema, sch_origin]], col_name: String, data_ptr: Optional[Pointer[Int64, data_origin]], length: Int, valid_ptr: Optional[Pointer[UInt8, valid_origin]], out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `array` (`Optional[Pointer[ArrowArray, arr_origin]]`)
- `schema` (`Optional[Pointer[ArrowSchema, sch_origin]]`)
- `col_name` (`String`)
- `data_ptr` (`Optional[Pointer[Int64, data_origin]]`)
- `length` (`Int`)
- `valid_ptr` (`Optional[Pointer[UInt8, valid_origin]]`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def with_column_i32[arr_origin: ImmOrigin = ImmStaticOrigin, sch_origin: ImmOrigin = ImmStaticOrigin, data_origin: ImmOrigin = ImmStaticOrigin, valid_origin: ImmOrigin = ImmStaticOrigin](array: Optional[Pointer[ArrowArray, arr_origin]], schema: Optional[Pointer[ArrowSchema, sch_origin]], col_name: String, data_ptr: Optional[Pointer[Int32, data_origin]], length: Int, valid_ptr: Optional[Pointer[UInt8, valid_origin]], out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `array` (`Optional[Pointer[ArrowArray, arr_origin]]`)
- `schema` (`Optional[Pointer[ArrowSchema, sch_origin]]`)
- `col_name` (`String`)
- `data_ptr` (`Optional[Pointer[Int32, data_origin]]`)
- `length` (`Int`)
- `valid_ptr` (`Optional[Pointer[UInt8, valid_origin]]`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def with_column_bool[arr_origin: ImmOrigin = ImmStaticOrigin, sch_origin: ImmOrigin = ImmStaticOrigin, data_origin: ImmOrigin = ImmStaticOrigin, valid_origin: ImmOrigin = ImmStaticOrigin](array: Optional[Pointer[ArrowArray, arr_origin]], schema: Optional[Pointer[ArrowSchema, sch_origin]], col_name: String, data_ptr: Optional[Pointer[UInt8, data_origin]], length: Int, valid_ptr: Optional[Pointer[UInt8, valid_origin]], out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `array` (`Optional[Pointer[ArrowArray, arr_origin]]`)
- `schema` (`Optional[Pointer[ArrowSchema, sch_origin]]`)
- `col_name` (`String`)
- `data_ptr` (`Optional[Pointer[UInt8, data_origin]]`)
- `length` (`Int`)
- `valid_ptr` (`Optional[Pointer[UInt8, valid_origin]]`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def with_column_str[arr_origin: ImmOrigin = ImmStaticOrigin, sch_origin: ImmOrigin = ImmStaticOrigin, bytes_origin: ImmOrigin = ImmStaticOrigin, offsets_origin: ImmOrigin = ImmStaticOrigin, valid_origin: ImmOrigin = ImmStaticOrigin](array: Optional[Pointer[ArrowArray, arr_origin]], schema: Optional[Pointer[ArrowSchema, sch_origin]], col_name: String, bytes_ptr: Optional[Pointer[UInt8, bytes_origin]], bytes_len: Int, offsets_ptr: Optional[Pointer[Int64, offsets_origin]], length: Int, valid_ptr: Optional[Pointer[UInt8, valid_origin]], out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `array` (`Optional[Pointer[ArrowArray, arr_origin]]`)
- `schema` (`Optional[Pointer[ArrowSchema, sch_origin]]`)
- `col_name` (`String`)
- `bytes_ptr` (`Optional[Pointer[UInt8, bytes_origin]]`)
- `bytes_len` (`Int`)
- `offsets_ptr` (`Optional[Pointer[Int64, offsets_origin]]`)
- `length` (`Int`)
- `valid_ptr` (`Optional[Pointer[UInt8, valid_origin]]`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def vstack_df(left_array: ImmPointer[ArrowArray], left_schema: ImmPointer[ArrowSchema], right_array: ImmPointer[ArrowArray], right_schema: ImmPointer[ArrowSchema], out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `left_array` (`ImmPointer[ArrowArray]`)
- `left_schema` (`ImmPointer[ArrowSchema]`)
- `right_array` (`ImmPointer[ArrowArray]`)
- `right_schema` (`ImmPointer[ArrowSchema]`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def hstack_df(left_array: ImmPointer[ArrowArray], left_schema: ImmPointer[ArrowSchema], right_array: ImmPointer[ArrowArray], right_schema: ImmPointer[ArrowSchema], out_array: MutPointer[ArrowArray], out_schema: MutPointer[ArrowSchema]) -> Int32`

**Arguments:**

- `left_array` (`ImmPointer[ArrowArray]`)
- `left_schema` (`ImmPointer[ArrowSchema]`)
- `right_array` (`ImmPointer[ArrowArray]`)
- `right_schema` (`ImmPointer[ArrowSchema]`)
- `out_array` (`MutPointer[ArrowArray]`)
- `out_schema` (`MutPointer[ArrowSchema]`)

**Returns:** `Int32`

---

##### `def release_array(array: MutPointer[ArrowArray])`

**Arguments:**

- `array` (`MutPointer[ArrowArray]`)

---

##### `def release_schema(schema: MutPointer[ArrowSchema])`

**Arguments:**

- `schema` (`MutPointer[ArrowSchema]`)

---

##### `def get_last_error() -> String`

**Returns:** `String`

---

## Module `molars.dataframe`

### `struct BooleanSeries`

**Implemented Traits**: `AnyType, Copyable, Deinitable, Movable, Sized, Writable`

A boolean mask / column supporting element-wise logical operations and DataFrame filtering.

#### Methods

##### `def __init__(out self, var data: List[Bool], name: String = "")`

**Arguments:**

- `data` (`List[Bool]`)
- `name` (`String`)

**Returns:** `Self`

---

##### `def __init__(out self, *, copy: Self)`

**Arguments:**

- `copy` (`Self`)

**Returns:** `Self`

---

##### `def __init__(out self, *, deinit move: Self)`

**Arguments:**

- `move` (`Self`)

**Returns:** `Self`

---

##### `def __getitem__(self, idx: Int) -> Bool`

**Arguments:**

- `idx` (`Int`)

**Returns:** `Bool`

---

##### `def __invert__(self) -> Self`

**Returns:** `Self`

---

##### `def __and__(self, other: Self) -> Self`

**Arguments:**

- `other` (`Self`)

**Returns:** `Self`

---

##### `def __or__(self, other: Self) -> Self`

**Arguments:**

- `other` (`Self`)

**Returns:** `Self`

---

##### `def __xor__(self, other: Self) -> Self`

**Arguments:**

- `other` (`Self`)

**Returns:** `Self`

---

##### `def __len__(self) -> Int`

**Returns:** `Int`

---

##### `def len(self) -> Int`

**Returns:** `Int`

---

##### `def count_true(self) -> Int`

**Returns:** `Int`

---

##### `def sum(self) -> Int`

**Returns:** `Int`

---

##### `def count_false(self) -> Int`

**Returns:** `Int`

---

##### `def any(self) -> Bool`

**Returns:** `Bool`

---

##### `def all(self) -> Bool`

**Returns:** `Bool`

---

##### `def to_list(self) -> List[Bool]`

**Returns:** `List[Bool]`

---

##### `def write_to(self, mut writer: T)`

**Arguments:**

- `writer` (`T`)

---

### `struct DataFrame`

**Implemented Traits**: `AnyType, Deinitable, Movable, Writable`

An in-memory columnar table backed by an Apache Arrow StructArray.

Traits:
    Movable: Supports move lifecycle semantics.
    Writable: Implements terminal pretty-printing via write_to.

Fields:
    _table: RAII manager for underlying ArrowArray and ArrowSchema pointers.
    _col_names: Ordered list of column names.
    _col_formats: Ordered list of Arrow format type codes for each column.

#### Methods

##### `def __init__(out self, *, deinit move: Self)`

**Arguments:**

- `move` (`Self`)

**Returns:** `Self`

---

##### `def __init__(out self, var table: ManagedArrowTable)`

**Arguments:**

- `table` (`ManagedArrowTable`)

**Returns:** `Self`

---

##### `def __getitem__(self, name: String) -> Series`

Subscript indexing operator to retrieve a column by name.

**Arguments:**

- `name` (`String`): Column name.

**Returns:** `Series` - Series view over the column's Arrow buffers.

**Raises:** Error: If the column name does not exist.

---

##### `def __getitem__(self, idx: Int) -> Series`

Subscript indexing operator to retrieve a column by index.

**Arguments:**

- `idx` (`Int`): Zero-based column index.

**Returns:** `Series` - Series view over the column's Arrow buffers.

**Raises:** Error: If index is out of bounds.

---

##### `def read_csv(path: String, try_parse_dates: Bool = False) -> Self`

Reads a CSV file into a DataFrame using the Polars multithreaded reader.

**Arguments:**

- `path` (`String`): Filesystem path to the CSV file.
- `try_parse_dates` (`Bool`): Automatically parse ISO date/datetime strings when True.

**Returns:** `Self` - DataFrame populated with columns exported via the Arrow C Data Interface.

**Raises:** Error: If the file path is invalid, parsing fails, or allocation fails.

---

##### `def read_parquet(path: String) -> Self`

Reads an Apache Parquet file into a DataFrame using the Polars reader.

**Arguments:**

- `path` (`String`): Filesystem path to the Parquet file.

**Returns:** `Self` - DataFrame populated with columns exported via the Arrow C Data Interface.

**Raises:** Error: If the file cannot be opened, metadata is corrupted, or parsing fails.

---

##### `def sql(query: String, table_name: String, file_path: String) -> Self`

Executes a SQL query against a dataset using the Polars SQLContext engine.

Registers the dataset as a LazyFrame, applies query optimizations, and
collects the result into an Arrow table.

**Arguments:**

- `query` (`String`): SQL query string (e.g. "SELECT col_a, AVG(col_b) FROM tbl GROUP BY col_a").
- `table_name` (`String`): Table identifier to reference in the FROM clause.
- `file_path` (`String`): Filesystem path to the source CSV or Parquet file.

**Returns:** `Self` - DataFrame containing query results.

**Raises:** Error: On invalid SQL syntax, plan execution error, or read failure.

---

##### `def num_rows(self) -> Int`

Returns the number of rows in the table.

**Returns:** `Int` - Total row count as an Int.

---

##### `def height(self) -> Int`

Returns the number of rows in the table.

**Returns:** `Int` - Total row count as an Int.

---

##### `def num_cols(self) -> Int`

Returns the number of columns in the table.

**Returns:** `Int` - Total column count as an Int.

---

##### `def width(self) -> Int`

Returns the number of columns in the table.

**Returns:** `Int` - Total column count as an Int.

---

##### `def shape(self) -> Tuple[Int, Int]`

Returns table dimensions as a (height, width) tuple.

**Returns:** `Tuple[Int, Int]` - Tuple containing (num_rows, num_cols).

---

##### `def column_names(self) -> List[String]`

Returns the ordered list of column names in the table.

**Returns:** `List[String]` - List of column name strings.

---

##### `def column_index(self, name: String) -> Int`

Finds the zero-based column index for a given column name.

**Arguments:**

- `name` (`String`): Column name to search for.

**Returns:** `Int` - Zero-based integer column index.

**Raises:** Error: If no column matches the provided name.

---

##### `def column(self, name: String) -> Series`

Extracts a column Series by name with zero memory copies.

**Arguments:**

- `name` (`String`): Column name to look up.

**Returns:** `Series` - Series view over the column's Arrow buffers.

**Raises:** Error: If the column name is not found.

---

##### `def column(self, idx: Int) -> Series`

Extracts a column Series by index with zero memory copies.

**Arguments:**

- `idx` (`Int`): Zero-based column index.

**Returns:** `Series` - Series view over the column's Arrow buffers.

**Raises:** Error: If the index is out of range [0, num_cols - 1].

---

##### `def write_csv(self, path: String)`

Writes the DataFrame to a CSV file.

**Arguments:**

- `path` (`String`): Target filesystem path for the CSV output.

**Raises:** Error: If writing to the file fails.

---

##### `def write_parquet(self, path: String)`

Writes the DataFrame to an Apache Parquet file.

**Arguments:**

- `path` (`String`): Target filesystem path for the Parquet output.

**Raises:** Error: If writing to the file fails.

---

##### `def head(self, n: Int = Int(5)) -> Self`

Returns the first n rows of the DataFrame.

**Arguments:**

- `n` (`Int`): Number of rows to return (default 5).

**Returns:** `Self` - A new DataFrame containing the sliced rows.

---

##### `def tail(self, n: Int = Int(5)) -> Self`

Returns the last n rows of the DataFrame.

**Arguments:**

- `n` (`Int`): Number of rows to return (default 5).

**Returns:** `Self` - A new DataFrame containing the sliced rows.

---

##### `def select(self, columns: List[String]) -> Self`

Projects a subset of columns from the DataFrame.

**Arguments:**

- `columns` (`List[String]`): List of column names to select.

**Returns:** `Self` - A new DataFrame containing only the selected columns.

---

##### `def drop(self, columns: List[String]) -> Self`

Returns a DataFrame without the specified columns.

**Arguments:**

- `columns` (`List[String]`): List of column names to exclude.

**Returns:** `Self` - A new DataFrame without the specified columns.

---

##### `def rename(self, old_name: String, new_name: String) -> Self`

Renames a column in the DataFrame.

**Arguments:**

- `old_name` (`String`): Existing column name.
- `new_name` (`String`): New column name.

**Returns:** `Self` - A new DataFrame with the column renamed.

---

##### `def filter(self, mask: List[Bool]) -> Self`

Filters DataFrame rows using a boolean mask list.

**Arguments:**

- `mask` (`List[Bool]`)

**Returns:** `Self`

---

##### `def filter(self, mask: BooleanSeries) -> Self`

Filters DataFrame rows using a BooleanSeries mask.

**Arguments:**

- `mask` (`BooleanSeries`)

**Returns:** `Self`

---

##### `def sort(self, by: String, descending: Bool = False, nulls_last: Bool = False) -> Self`

Sorts the DataFrame by one or more comma-separated column names.

**Arguments:**

- `by` (`String`)
- `descending` (`Bool`)
- `nulls_last` (`Bool`)

**Returns:** `Self`

---

##### `def sort(self, by: List[String], descending: Bool = False, nulls_last: Bool = False) -> Self`

Sorts the DataFrame by a list of columns with a shared sort direction.

**Arguments:**

- `by` (`List[String]`)
- `descending` (`Bool`)
- `nulls_last` (`Bool`)

**Returns:** `Self`

---

##### `def sort(self, by: List[String], descending: List[Bool], nulls_last: Bool = False) -> Self`

Sorts the DataFrame by a list of columns with per-column sort directions.

**Arguments:**

- `by` (`List[String]`)
- `descending` (`List[Bool]`)
- `nulls_last` (`Bool`)

**Returns:** `Self`

---

##### `def join(self, other: Self, on: String = "", how: String = "inner") -> Self`

Joins this DataFrame with another DataFrame on shared column name(s).

**Arguments:**

- `other` (`Self`)
- `on` (`String`)
- `how` (`String`)

**Returns:** `Self`

---

##### `def join(self, other: Self, *, left_on: String, right_on: String, how: String = "inner") -> Self`

Joins this DataFrame with another DataFrame on distinct left/right column names.

**Arguments:**

- `other` (`Self`)
- `left_on` (`String`)
- `right_on` (`String`)
- `how` (`String`)

**Returns:** `Self`

---

##### `def join(self, other: Self, on: List[String], how: String = "inner") -> Self`

Joins this DataFrame with another DataFrame on a list of shared column names.

**Arguments:**

- `other` (`Self`)
- `on` (`List[String]`)
- `how` (`String`)

**Returns:** `Self`

---

##### `def join(self, other: Self, *, left_on: List[String], right_on: List[String], how: String = "inner") -> Self`

Joins this DataFrame with another DataFrame on lists of left and right column names.

**Arguments:**

- `other` (`Self`)
- `left_on` (`List[String]`)
- `right_on` (`List[String]`)
- `how` (`String`)

**Returns:** `Self`

---

##### `def drop_nulls(self) -> Self`

Drops rows containing any null values across all columns.

**Returns:** `Self`

---

##### `def drop_nulls(self, subset: String) -> Self`

Drops rows containing null values in the specified comma-separated columns.

**Arguments:**

- `subset` (`String`)

**Returns:** `Self`

---

##### `def drop_nulls(self, subset: List[String]) -> Self`

Drops rows containing null values in the specified list of columns.

**Arguments:**

- `subset` (`List[String]`)

**Returns:** `Self`

---

##### `def fill_null(self, column: String, value: Float64) -> Self`

Fills null values in a numeric column with a Float64 scalar.

**Arguments:**

- `column` (`String`)
- `value` (`Float64`)

**Returns:** `Self`

---

##### `def fill_null(self, column: String, value: Int64) -> Self`

Fills null values in an integer column with an Int64 scalar.

**Arguments:**

- `column` (`String`)
- `value` (`Int64`)

**Returns:** `Self`

---

##### `def fill_null(self, column: String, value: String) -> Self`

Fills null values in a string column with a String scalar.

**Arguments:**

- `column` (`String`)
- `value` (`String`)

**Returns:** `Self`

---

##### `def fill_null_strategy(self, strategy: String, column: String = "") -> Self`

Fills null values using a named strategy ('forward', 'backward', 'min', 'max', 'mean', 'zero', 'one').

**Arguments:**

- `strategy` (`String`)
- `column` (`String`)

**Returns:** `Self`

---

##### `def with_column(self, name: String, values: List[Float64]) -> Self`

Returns a new DataFrame with a Float64 column added or replaced.

**Arguments:**

- `name` (`String`)
- `values` (`List[Float64]`)

**Returns:** `Self`

---

##### `def with_column(self, name: String, values: List[Float64], valid: List[Bool]) -> Self`

Returns a new DataFrame with a nullable Float64 column added or replaced.

**Arguments:**

- `name` (`String`)
- `values` (`List[Float64]`)
- `valid` (`List[Bool]`)

**Returns:** `Self`

---

##### `def with_column(self, name: String, values: List[Float32]) -> Self`

Returns a new DataFrame with a Float32 column added or replaced.

**Arguments:**

- `name` (`String`)
- `values` (`List[Float32]`)

**Returns:** `Self`

---

##### `def with_column(self, name: String, values: List[Float32], valid: List[Bool]) -> Self`

Returns a new DataFrame with a nullable Float32 column added or replaced.

**Arguments:**

- `name` (`String`)
- `values` (`List[Float32]`)
- `valid` (`List[Bool]`)

**Returns:** `Self`

---

##### `def with_column(self, name: String, values: List[Int64]) -> Self`

Returns a new DataFrame with an Int64 column added or replaced.

**Arguments:**

- `name` (`String`)
- `values` (`List[Int64]`)

**Returns:** `Self`

---

##### `def with_column(self, name: String, values: List[Int64], valid: List[Bool]) -> Self`

Returns a new DataFrame with a nullable Int64 column added or replaced.

**Arguments:**

- `name` (`String`)
- `values` (`List[Int64]`)
- `valid` (`List[Bool]`)

**Returns:** `Self`

---

##### `def with_column(self, name: String, values: List[Int32]) -> Self`

Returns a new DataFrame with an Int32 column added or replaced.

**Arguments:**

- `name` (`String`)
- `values` (`List[Int32]`)

**Returns:** `Self`

---

##### `def with_column(self, name: String, values: List[Int32], valid: List[Bool]) -> Self`

Returns a new DataFrame with a nullable Int32 column added or replaced.

**Arguments:**

- `name` (`String`)
- `values` (`List[Int32]`)
- `valid` (`List[Bool]`)

**Returns:** `Self`

---

##### `def with_column(self, name: String, values: List[Bool]) -> Self`

Returns a new DataFrame with a Bool column added or replaced.

**Arguments:**

- `name` (`String`)
- `values` (`List[Bool]`)

**Returns:** `Self`

---

##### `def with_column(self, name: String, values: List[Bool], valid: List[Bool]) -> Self`

Returns a new DataFrame with a nullable Bool column added or replaced.

**Arguments:**

- `name` (`String`)
- `values` (`List[Bool]`)
- `valid` (`List[Bool]`)

**Returns:** `Self`

---

##### `def with_column(self, name: String, values: BooleanSeries) -> Self`

Returns a new DataFrame with a Bool column from a BooleanSeries.

**Arguments:**

- `name` (`String`)
- `values` (`BooleanSeries`)

**Returns:** `Self`

---

##### `def with_column(self, name: String, values: BooleanSeries, valid: List[Bool]) -> Self`

Returns a new DataFrame with a nullable Bool column from a BooleanSeries.

**Arguments:**

- `name` (`String`)
- `values` (`BooleanSeries`)
- `valid` (`List[Bool]`)

**Returns:** `Self`

---

##### `def with_column(self, name: String, values: List[String]) -> Self`

Returns a new DataFrame with a String column added or replaced.

**Arguments:**

- `name` (`String`)
- `values` (`List[String]`)

**Returns:** `Self`

---

##### `def with_column(self, name: String, values: List[String], valid: List[Bool]) -> Self`

Returns a new DataFrame with a nullable String column added or replaced.

**Arguments:**

- `name` (`String`)
- `values` (`List[String]`)
- `valid` (`List[Bool]`)

**Returns:** `Self`

---

##### `def vstack(self, other: Self) -> Self`

Vertically stacks another DataFrame with matching schema below this one.

**Arguments:**

- `other` (`Self`)

**Returns:** `Self`

---

##### `def hstack(self, other: Self) -> Self`

Horizontally stacks another DataFrame with matching height beside this one.

**Arguments:**

- `other` (`Self`)

**Returns:** `Self`

---

##### `def group_by(self, keys: List[String]) -> GroupBy[origin_of(self)]`

Groups the DataFrame by the specified column names.

**Arguments:**

- `keys` (`List[String]`): List of column names to group by.

**Returns:** `GroupBy[origin_of(self)]` - A GroupBy object to perform aggregations.

---

##### `def group_by(self, key: String) -> GroupBy[origin_of(self)]`

Groups the DataFrame by a single column name or comma-separated column names.

**Arguments:**

- `key` (`String`): Column name or comma-separated column names to group by.

**Returns:** `GroupBy[origin_of(self)]` - A GroupBy object to perform aggregations.

---

##### `def group_by(self, keys: String, aggs: String) -> Self`

Directly groups and aggregates the DataFrame.

**Arguments:**

- `keys` (`String`): Grouping column names (comma-separated).
- `aggs` (`String`): Aggregation specifications (comma-separated, e.g. 'sales:sum,rating:mean').

**Returns:** `Self` - An aggregated DataFrame.

---

##### `def groupby(self, keys: List[String]) -> GroupBy[origin_of(self)]`

Alias for group_by.

**Arguments:**

- `keys` (`List[String]`)

**Returns:** `GroupBy[origin_of(self)]`

---

##### `def groupby(self, key: String) -> GroupBy[origin_of(self)]`

Alias for group_by.

**Arguments:**

- `key` (`String`)

**Returns:** `GroupBy[origin_of(self)]`

---

##### `def groupby(self, keys: String, aggs: String) -> Self`

Alias for group_by.

**Arguments:**

- `keys` (`String`)
- `aggs` (`String`)

**Returns:** `Self`

---

##### `def write_to(self, mut writer: T)`

Formats the DataFrame as an aligned ASCII preview table for terminal output.

**Arguments:**

- `writer` (`T`): Output stream receiving formatted characters.

---

### `struct DataFrameBuilder`

**Implemented Traits**: `AnyType, Deinitable, Movable`

Incrementally constructs a Polars-backed DataFrame in memory from Mojo columns.

#### Methods

##### `def __init__(out self)`

Creates an empty DataFrameBuilder.

**Returns:** `Self`

---

##### `def __init__(out self, *, deinit move: Self)`

Move constructor transferring ownership of the buffered DataFrame.

**Arguments:**

- `move` (`Self`)

**Returns:** `Self`

---

##### `def add_column(mut self, name: String, values: List[Float64])`

Adds or replaces a Float64 column.

**Arguments:**

- `name` (`String`)
- `values` (`List[Float64]`)

---

##### `def add_column(mut self, name: String, values: List[Float64], valid: List[Bool])`

Adds or replaces a nullable Float64 column.

**Arguments:**

- `name` (`String`)
- `values` (`List[Float64]`)
- `valid` (`List[Bool]`)

---

##### `def add_column(mut self, name: String, values: List[Float32])`

Adds or replaces a Float32 column.

**Arguments:**

- `name` (`String`)
- `values` (`List[Float32]`)

---

##### `def add_column(mut self, name: String, values: List[Float32], valid: List[Bool])`

Adds or replaces a nullable Float32 column.

**Arguments:**

- `name` (`String`)
- `values` (`List[Float32]`)
- `valid` (`List[Bool]`)

---

##### `def add_column(mut self, name: String, values: List[Int64])`

Adds or replaces an Int64 column.

**Arguments:**

- `name` (`String`)
- `values` (`List[Int64]`)

---

##### `def add_column(mut self, name: String, values: List[Int64], valid: List[Bool])`

Adds or replaces a nullable Int64 column.

**Arguments:**

- `name` (`String`)
- `values` (`List[Int64]`)
- `valid` (`List[Bool]`)

---

##### `def add_column(mut self, name: String, values: List[Int32])`

Adds or replaces an Int32 column.

**Arguments:**

- `name` (`String`)
- `values` (`List[Int32]`)

---

##### `def add_column(mut self, name: String, values: List[Int32], valid: List[Bool])`

Adds or replaces a nullable Int32 column.

**Arguments:**

- `name` (`String`)
- `values` (`List[Int32]`)
- `valid` (`List[Bool]`)

---

##### `def add_column(mut self, name: String, values: List[Bool])`

Adds or replaces a Bool column.

**Arguments:**

- `name` (`String`)
- `values` (`List[Bool]`)

---

##### `def add_column(mut self, name: String, values: List[Bool], valid: List[Bool])`

Adds or replaces a nullable Bool column.

**Arguments:**

- `name` (`String`)
- `values` (`List[Bool]`)
- `valid` (`List[Bool]`)

---

##### `def add_column(mut self, name: String, values: BooleanSeries)`

Adds or replaces a Bool column from a BooleanSeries.

**Arguments:**

- `name` (`String`)
- `values` (`BooleanSeries`)

---

##### `def add_column(mut self, name: String, values: BooleanSeries, valid: List[Bool])`

Adds or replaces a nullable Bool column from a BooleanSeries.

**Arguments:**

- `name` (`String`)
- `values` (`BooleanSeries`)
- `valid` (`List[Bool]`)

---

##### `def add_column(mut self, name: String, values: List[String])`

Adds or replaces a String column.

**Arguments:**

- `name` (`String`)
- `values` (`List[String]`)

---

##### `def add_column(mut self, name: String, values: List[String], valid: List[Bool])`

Adds or replaces a nullable String column.

**Arguments:**

- `name` (`String`)
- `values` (`List[String]`)
- `valid` (`List[Bool]`)

---

##### `def build(deinit self) -> DataFrame`

Finalizes and returns the constructed DataFrame.

**Returns:** `DataFrame`

**Raises:** Error: If no columns have been added.

---

### `struct GroupBy`

**Implemented Traits**: `AnyType, Copyable, Deinitable, Movable`

An intermediate groupby grouping object.

Allows executing aggregations over grouped columns using Polars' multithreaded engine.

#### Methods

##### `def agg(self, aggs_csv: String) -> DataFrame`

Applies aggregations to the grouped DataFrame.

**Arguments:**

- `aggs_csv` (`String`): Comma-separated list of aggregations in 'col:op' or 'col:op:alias' format.
         Supported operations: 'sum', 'mean', 'avg', 'min', 'max', 'count', 'std', 'var', 'first', 'last'.

**Returns:** `DataFrame` - An aggregated DataFrame.

---

##### `def sum(self, cols_csv: String) -> DataFrame`

Computes sum for specified columns in the group.

**Arguments:**

- `cols_csv` (`String`)

**Returns:** `DataFrame`

---

##### `def mean(self, cols_csv: String) -> DataFrame`

Computes mean for specified columns in the group.

**Arguments:**

- `cols_csv` (`String`)

**Returns:** `DataFrame`

---

##### `def count(self) -> DataFrame`

Counts rows per group using the first key column.

**Returns:** `DataFrame`

---

### `struct Series`

**Implemented Traits**: `AnyType, Copyable, Deinitable, Movable`

A zero-copy typed view over a single Apache Arrow array.

Provides direct buffer pointer access and hardware-accelerated SIMD
reductions over numeric and string Arrow columns.

Traits:
    Copyable: Supports deep copying of Series metadata.
    Movable: Supports move semantics.

Fields:
    name: Name of the column.
    format: Arrow format string descriptor (e.g. 'g' for f64, 'l' for i64, 'vu' for StringView).
    length: Number of rows in the series.
    null_count: Number of null values in the column.
    n_buffers: Number of backing memory buffers.
    buffers: Pointer array to underlying Arrow buffers.

#### Methods

##### `def __lt__(self, scalar: Float64) -> BooleanSeries`

**Arguments:**

- `scalar` (`Float64`)

**Returns:** `BooleanSeries`

---

##### `def __lt__(self, scalar: Int) -> BooleanSeries`

**Arguments:**

- `scalar` (`Int`)

**Returns:** `BooleanSeries`

---

##### `def __lt__(self, other: Self) -> BooleanSeries`

**Arguments:**

- `other` (`Self`)

**Returns:** `BooleanSeries`

---

##### `def __le__(self, scalar: Float64) -> BooleanSeries`

**Arguments:**

- `scalar` (`Float64`)

**Returns:** `BooleanSeries`

---

##### `def __le__(self, scalar: Int) -> BooleanSeries`

**Arguments:**

- `scalar` (`Int`)

**Returns:** `BooleanSeries`

---

##### `def __le__(self, other: Self) -> BooleanSeries`

**Arguments:**

- `other` (`Self`)

**Returns:** `BooleanSeries`

---

##### `def __eq__(self, scalar: Float64) -> BooleanSeries`

**Arguments:**

- `scalar` (`Float64`)

**Returns:** `BooleanSeries`

---

##### `def __eq__(self, scalar: Int) -> BooleanSeries`

**Arguments:**

- `scalar` (`Int`)

**Returns:** `BooleanSeries`

---

##### `def __eq__(self, scalar: String) -> BooleanSeries`

**Arguments:**

- `scalar` (`String`)

**Returns:** `BooleanSeries`

---

##### `def __eq__(self, other: Self) -> BooleanSeries`

**Arguments:**

- `other` (`Self`)

**Returns:** `BooleanSeries`

---

##### `def __ne__(self, scalar: Float64) -> BooleanSeries`

**Arguments:**

- `scalar` (`Float64`)

**Returns:** `BooleanSeries`

---

##### `def __ne__(self, scalar: Int) -> BooleanSeries`

**Arguments:**

- `scalar` (`Int`)

**Returns:** `BooleanSeries`

---

##### `def __ne__(self, scalar: String) -> BooleanSeries`

**Arguments:**

- `scalar` (`String`)

**Returns:** `BooleanSeries`

---

##### `def __ne__(self, other: Self) -> BooleanSeries`

**Arguments:**

- `other` (`Self`)

**Returns:** `BooleanSeries`

---

##### `def __gt__(self, scalar: Float64) -> BooleanSeries`

**Arguments:**

- `scalar` (`Float64`)

**Returns:** `BooleanSeries`

---

##### `def __gt__(self, scalar: Int) -> BooleanSeries`

**Arguments:**

- `scalar` (`Int`)

**Returns:** `BooleanSeries`

---

##### `def __gt__(self, other: Self) -> BooleanSeries`

**Arguments:**

- `other` (`Self`)

**Returns:** `BooleanSeries`

---

##### `def __ge__(self, scalar: Float64) -> BooleanSeries`

**Arguments:**

- `scalar` (`Float64`)

**Returns:** `BooleanSeries`

---

##### `def __ge__(self, scalar: Int) -> BooleanSeries`

**Arguments:**

- `scalar` (`Int`)

**Returns:** `BooleanSeries`

---

##### `def __ge__(self, other: Self) -> BooleanSeries`

**Arguments:**

- `other` (`Self`)

**Returns:** `BooleanSeries`

---

##### `def __add__(self, other: Self) -> List[Float64]`

Element-wise addition with another Series.

**Arguments:**

- `other` (`Self`)

**Returns:** `List[Float64]`

---

##### `def __add__(self, scalar: Float64) -> List[Float64]`

Scalar addition broadcasting across the Series.

**Arguments:**

- `scalar` (`Float64`)

**Returns:** `List[Float64]`

---

##### `def __sub__(self, other: Self) -> List[Float64]`

Element-wise subtraction with another Series.

**Arguments:**

- `other` (`Self`)

**Returns:** `List[Float64]`

---

##### `def __sub__(self, scalar: Float64) -> List[Float64]`

Scalar subtraction broadcasting across the Series.

**Arguments:**

- `scalar` (`Float64`)

**Returns:** `List[Float64]`

---

##### `def __mul__(self, other: Self) -> List[Float64]`

Element-wise multiplication with another Series.

**Arguments:**

- `other` (`Self`)

**Returns:** `List[Float64]`

---

##### `def __mul__(self, scalar: Float64) -> List[Float64]`

Scalar multiplication broadcasting across the Series.

**Arguments:**

- `scalar` (`Float64`)

**Returns:** `List[Float64]`

---

##### `def __truediv__(self, other: Self) -> List[Float64]`

Element-wise division with another Series.

**Arguments:**

- `other` (`Self`)

**Returns:** `List[Float64]`

---

##### `def __truediv__(self, scalar: Float64) -> List[Float64]`

Scalar division broadcasting across the Series.

**Arguments:**

- `scalar` (`Float64`)

**Returns:** `List[Float64]`

---

##### `def __radd__(self, scalar: Float64) -> List[Float64]`

**Arguments:**

- `scalar` (`Float64`)

**Returns:** `List[Float64]`

---

##### `def __rmul__(self, scalar: Float64) -> List[Float64]`

**Arguments:**

- `scalar` (`Float64`)

**Returns:** `List[Float64]`

---

##### `def len(self) -> Int`

Returns the number of elements in the series.

**Returns:** `Int` - Row count as an Int.

---

##### `def as_float64_ptr(self) -> MutPointer[Float64, MutUntrackedOrigin]`

Returns a typed pointer to the underlying Float64 buffer.

**Returns:** `MutPointer[Float64, MutUntrackedOrigin]` - Pointer to contiguous 64-bit float array.

**Raises:** Error: If the series format is not 'g' (Float64).

---

##### `def as_float32_ptr(self) -> MutPointer[Float32, MutUntrackedOrigin]`

Returns a typed pointer to the underlying Float32 buffer.

**Returns:** `MutPointer[Float32, MutUntrackedOrigin]` - Pointer to contiguous 32-bit float array.

**Raises:** Error: If the series format is not 'f' (Float32).

---

##### `def as_int64_ptr(self) -> MutPointer[Int64, MutUntrackedOrigin]`

Returns a typed pointer to the underlying Int64 buffer.

**Returns:** `MutPointer[Int64, MutUntrackedOrigin]` - Pointer to contiguous 64-bit signed integer array.

**Raises:** Error: If the series format is not 'l' (Int64).

---

##### `def as_int32_ptr(self) -> MutPointer[Int32, MutUntrackedOrigin]`

Returns a typed pointer to the underlying Int32 buffer.

**Returns:** `MutPointer[Int32, MutUntrackedOrigin]` - Pointer to contiguous 32-bit signed integer array.

**Raises:** Error: If the series format is not 'i' (Int32).

---

##### `def get_float64(self, idx: Int) -> Float64`

Returns the Float64 scalar at the specified row index.

**Arguments:**

- `idx` (`Int`): Zero-based row index.

**Returns:** `Float64` - Float64 value at index.

**Raises:** Error: If the series is not Float64 or index is invalid.

---

##### `def get_float32(self, idx: Int) -> Float32`

Returns the Float32 scalar at the specified row index.

**Arguments:**

- `idx` (`Int`): Zero-based row index.

**Returns:** `Float32` - Float32 value at index.

**Raises:** Error: If the series is not Float32 or index is invalid.

---

##### `def get_int64(self, idx: Int) -> Int64`

Returns the Int64 scalar at the specified row index.

**Arguments:**

- `idx` (`Int`): Zero-based row index.

**Returns:** `Int64` - Int64 value at index.

**Raises:** Error: If the series is not Int64 or index is invalid.

---

##### `def get_int32(self, idx: Int) -> Int32`

Returns the Int32 scalar at the specified row index.

**Arguments:**

- `idx` (`Int`): Zero-based row index.

**Returns:** `Int32` - Int32 value at index.

**Raises:** Error: If the series is not Int32 or index is invalid.

---

##### `def get_string(self, idx: Int) -> String`

Returns the string at the specified row index.

Supports Utf8 ('u'), LargeUtf8 ('U'), and Arrow StringView ('vu').

**Arguments:**

- `idx` (`Int`): Zero-based row index.

**Returns:** `String` - Decoded UTF-8 string.

**Raises:** Error: If the series is not a string column format.

---

##### `def get_as_string(self, idx: Int) -> String`

Formats the value at index as a string across all supported data types.

**Arguments:**

- `idx` (`Int`): Zero-based row index.

**Returns:** `String` - String representation of the element.

---

##### `def is_null(self, idx: Int) -> Bool`

Returns True if the element at idx is null in the Arrow validity bitmap.

**Arguments:**

- `idx` (`Int`)

**Returns:** `Bool`

---

##### `def is_null(self) -> BooleanSeries`

Returns a BooleanSeries mask where True indicates a null value.

**Returns:** `BooleanSeries`

---

##### `def is_valid(self, idx: Int) -> Bool`

Returns True if the element at idx is non-null.

**Arguments:**

- `idx` (`Int`)

**Returns:** `Bool`

---

##### `def count_nulls(self) -> Int`

Returns the number of null elements in the Series.

**Returns:** `Int`

---

##### `def has_nulls(self) -> Bool`

Returns True if the Series contains one or more null values.

**Returns:** `Bool`

---

##### `def is_not_null(self) -> BooleanSeries`

Returns a BooleanSeries mask where True indicates a non-null value.

**Returns:** `BooleanSeries`

---

##### `def fill_null(self, value: Float64) -> List[Float64]`

Materializes the numeric Series as List[Float64] with nulls replaced by value.

**Arguments:**

- `value` (`Float64`)

**Returns:** `List[Float64]`

---

##### `def fill_null_int64(self, value: Int64) -> List[Int64]`

Materializes an integer/temporal Series as List[Int64] with nulls replaced by value.

**Arguments:**

- `value` (`Int64`)

**Returns:** `List[Int64]`

---

##### `def fill_null_string(self, value: String) -> List[String]`

Materializes a string Series as List[String] with nulls replaced by value.

**Arguments:**

- `value` (`String`)

**Returns:** `List[String]`

---

##### `def get_bool(self, idx: Int) -> Bool`

Returns the Bool scalar at the specified row index for a Boolean ('b') Series.

**Arguments:**

- `idx` (`Int`)

**Returns:** `Bool`

---

##### `def to_bool_series(self) -> BooleanSeries`

Converts a Boolean ('b') Series into a BooleanSeries (nulls become False).

**Returns:** `BooleanSeries`

---

##### `def is_date(self) -> Bool`

**Returns:** `Bool`

---

##### `def is_datetime(self) -> Bool`

**Returns:** `Bool`

---

##### `def is_duration(self) -> Bool`

**Returns:** `Bool`

---

##### `def is_temporal(self) -> Bool`

**Returns:** `Bool`

---

##### `def temporal_unit(self) -> String`

Returns the temporal unit string ('d', 's', 'ms', 'us', 'ns').

**Returns:** `String`

---

##### `def as_date32_ptr(self) -> MutPointer[Int32, MutUntrackedOrigin]`

Returns a typed pointer to the underlying Date32 ('tdD') Int32 buffer.

**Returns:** `MutPointer[Int32, MutUntrackedOrigin]`

---

##### `def as_timestamp_ptr(self) -> MutPointer[Int64, MutUntrackedOrigin]`

Returns a typed pointer to the underlying Timestamp ('ts*') Int64 buffer.

**Returns:** `MutPointer[Int64, MutUntrackedOrigin]`

---

##### `def as_duration_ptr(self) -> MutPointer[Int64, MutUntrackedOrigin]`

Returns a typed pointer to the underlying Duration ('tD*') Int64 buffer.

**Returns:** `MutPointer[Int64, MutUntrackedOrigin]`

---

##### `def get_date_days(self, idx: Int) -> Int32`

Returns days since Unix epoch (1970-01-01) for a Date32 element.

**Arguments:**

- `idx` (`Int`)

**Returns:** `Int32`

---

##### `def get_date_iso(self, idx: Int) -> String`

Formats a Date32 element as an ISO-8601 date string ('YYYY-MM-DD' or 'null').

**Arguments:**

- `idx` (`Int`)

**Returns:** `String`

---

##### `def get_timestamp(self, idx: Int) -> Int64`

Returns the raw integer timestamp ticks for a Datetime element.

**Arguments:**

- `idx` (`Int`)

**Returns:** `Int64`

---

##### `def get_datetime_iso(self, idx: Int) -> String`

Formats a Datetime element as an ISO-8601 datetime string (or 'null').

**Arguments:**

- `idx` (`Int`)

**Returns:** `String`

---

##### `def get_duration(self, idx: Int) -> Int64`

Returns the raw integer duration ticks for a Duration element.

**Arguments:**

- `idx` (`Int`)

**Returns:** `Int64`

---

##### `def get_duration_string(self, idx: Int) -> String`

Formats a Duration element with its time unit (e.g. '5000ms' or 'null').

**Arguments:**

- `idx` (`Int`)

**Returns:** `String`

---

##### `def sum_float64(self) -> Float64`

Computes the sum of all elements using SIMD vector loads.

**Returns:** `Float64` - Total sum as Float64.

**Raises:** Error: If the series format is not Float64 ('g').

---

##### `def sum_int64(self) -> Int64`

Computes the sum of all elements using SIMD vector loads.

**Returns:** `Int64` - Total sum as Int64.

**Raises:** Error: If the series format is not Int64 ('l').

---

##### `def mean_float64(self) -> Float64`

Computes the arithmetic mean of the series.

**Returns:** `Float64` - Arithmetic mean as Float64, or 0.0 if empty.

**Raises:** Error: If the series format is not Float64 ('g').

---

##### `def mean_int64(self) -> Float64`

Computes the arithmetic mean of the series.

**Returns:** `Float64` - Arithmetic mean as Float64, or 0.0 if empty.

**Raises:** Error: If the series format is not Int64 ('l').

---

##### `def get_float(self, idx: Int) -> Float64`

Returns the element at idx as a Float64 scalar.

**Arguments:**

- `idx` (`Int`): Zero-based row index.

**Returns:** `Float64` - Float64 scalar.

**Raises:** Error: If the format is not convertible to Float64.

---

##### `def sum_float32(self) -> Float32`

Computes the sum of all elements using SIMD vector loads for Float32.

**Returns:** `Float32`

---

##### `def sum_int32(self) -> Int32`

Computes the sum of all elements using SIMD vector loads for Int32.

**Returns:** `Int32`

---

##### `def mean_float32(self) -> Float32`

Computes the arithmetic mean for Float32 series.

**Returns:** `Float32`

---

##### `def mean_int32(self) -> Float64`

Computes the arithmetic mean for Int32 series.

**Returns:** `Float64`

---

##### `def min_float64(self) -> Float64`

Computes the minimum value in the Series using SIMD.

**Returns:** `Float64`

---

##### `def max_float64(self) -> Float64`

Computes the maximum value in the Series using SIMD.

**Returns:** `Float64`

---

##### `def min_int64(self) -> Int64`

Computes the minimum value in the Series using SIMD.

**Returns:** `Int64`

---

##### `def max_int64(self) -> Int64`

Computes the maximum value in the Series using SIMD.

**Returns:** `Int64`

---

##### `def min_float32(self) -> Float32`

Computes the minimum value in the Float32 Series using SIMD.

**Returns:** `Float32`

---

##### `def max_float32(self) -> Float32`

Computes the maximum value in the Float32 Series using SIMD.

**Returns:** `Float32`

---

##### `def min_int32(self) -> Int32`

Computes the minimum value in the Int32 Series using SIMD.

**Returns:** `Int32`

---

##### `def max_int32(self) -> Int32`

Computes the maximum value in the Int32 Series using SIMD.

**Returns:** `Int32`

---

##### `def var_float64(self, ddof: Int = Int(1)) -> Float64`

Computes sample variance of the Float64 Series using SIMD.

**Arguments:**

- `ddof` (`Int`)

**Returns:** `Float64`

---

##### `def std_float64(self, ddof: Int = Int(1)) -> Float64`

Computes standard deviation of the Float64 Series using SIMD.

**Arguments:**

- `ddof` (`Int`)

**Returns:** `Float64`

---

##### `def sum(self) -> Float64`

Dynamically computes the sum across any numeric Series type.

**Returns:** `Float64`

---

##### `def mean(self) -> Float64`

Dynamically computes the mean across any numeric Series type.

**Returns:** `Float64`

---

##### `def min(self) -> Float64`

Dynamically computes the min across any numeric Series type.

**Returns:** `Float64`

---

##### `def max(self) -> Float64`

Dynamically computes the max across any numeric Series type.

**Returns:** `Float64`

---

##### `def var(self, ddof: Int = Int(1)) -> Float64`

Dynamically computes variance across Float64 series.

**Arguments:**

- `ddof` (`Int`)

**Returns:** `Float64`

---

##### `def std(self, ddof: Int = Int(1)) -> Float64`

Dynamically computes standard deviation across Float64 series.

**Arguments:**

- `ddof` (`Int`)

**Returns:** `Float64`

---

##### `def apply_float64[Func: def(Float64) raises -> Float64](self, func: Func) -> List[Float64]`

Applies a function or closure element-wise over the Float64 Series.

**Arguments:**

- `func` (`Func`): A function or closure mapping Float64 -> Float64 (can raise).

**Returns:** `List[Float64]` - A List[Float64] containing the transformed values.

---

##### `def apply_int64[Func: def(Int64) raises -> Int64](self, func: Func) -> List[Int64]`

Applies a function or closure element-wise over the Int64 Series.

**Arguments:**

- `func` (`Func`): A function or closure mapping Int64 -> Int64 (can raise).

**Returns:** `List[Int64]` - A List[Int64] containing the transformed values.

---

##### `def apply[Func: def(Float64) raises -> Float64](self, func: Func) -> List[Float64]`

Dynamically applies a function or closure element-wise over numeric column values.

Converts non-Float64 numeric types to Float64 dynamically.

**Arguments:**

- `func` (`Func`): A function or closure mapping Float64 -> Float64 (can raise).

**Returns:** `List[Float64]` - A List[Float64] containing the transformed values.

---

##### `def str_contains(self, substr: String) -> BooleanSeries`

Returns a BooleanSeries checking whether each string contains substr.

**Arguments:**

- `substr` (`String`)

**Returns:** `BooleanSeries`

---

##### `def str_starts_with(self, prefix: String) -> BooleanSeries`

Returns a BooleanSeries checking whether each string starts with prefix.

**Arguments:**

- `prefix` (`String`)

**Returns:** `BooleanSeries`

---

##### `def str_ends_with(self, suffix: String) -> BooleanSeries`

Returns a BooleanSeries checking whether each string ends with suffix.

**Arguments:**

- `suffix` (`String`)

**Returns:** `BooleanSeries`

---
