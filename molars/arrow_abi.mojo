from std.ffi import c_char, CStringSpan, external_call
from std.memory import Allocation, ImmPointer, Layout, MutPointer, alloc, dealloc


@fieldwise_init
struct ArrowSchema(ImplicitlyCopyable):
    """C ABI layout for schema metadata in the Apache Arrow C Data Interface.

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
    """

    var format: Optional[MutPointer[c_char, MutUntrackedOrigin]]
    var name: Optional[MutPointer[c_char, MutUntrackedOrigin]]
    var metadata: Optional[MutPointer[c_char, MutUntrackedOrigin]]
    var flags: Int64
    var n_children: Int64
    var children: Optional[
        MutPointer[
            Optional[MutPointer[ArrowSchema, MutUntrackedOrigin]],
            MutUntrackedOrigin,
        ]
    ]
    var dictionary: Optional[MutPointer[ArrowSchema, MutUntrackedOrigin]]
    var release: Optional[MutPointer[NoneType, MutUntrackedOrigin]]
    var private_data: Optional[MutPointer[NoneType, MutUntrackedOrigin]]

    def is_released(self) -> Bool:
        """Returns True if the release callback has been cleared to null."""
        return self.release is None

    def format_str(self) -> String:
        """Converts the format pointer into a Mojo String."""
        guard case .some(ptr) = self.format else:
            return ""
        return String(CStringSpan(unsafe_from_ptr=ptr))

    def name_str(self) -> String:
        """Converts the name pointer into a Mojo String."""
        guard case .some(ptr) = self.name else:
            return ""
        return String(CStringSpan(unsafe_from_ptr=ptr))


@fieldwise_init
struct ArrowArray(ImplicitlyCopyable):
    """C ABI layout for a data array in the Apache Arrow C Data Interface.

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
    """

    var length: Int64
    var null_count: Int64
    var offset: Int64
    var n_buffers: Int64
    var n_children: Int64
    var buffers: Optional[
        MutPointer[
            Optional[MutPointer[NoneType, MutUntrackedOrigin]],
            MutUntrackedOrigin,
        ]
    ]
    var children: Optional[
        MutPointer[
            Optional[MutPointer[ArrowArray, MutUntrackedOrigin]],
            MutUntrackedOrigin,
        ]
    ]
    var dictionary: Optional[MutPointer[ArrowArray, MutUntrackedOrigin]]
    var release: Optional[MutPointer[NoneType, MutUntrackedOrigin]]
    var private_data: Optional[MutPointer[NoneType, MutUntrackedOrigin]]

    def is_released(self) -> Bool:
        """Returns True if the release callback has been cleared to null."""
        return self.release is None


struct ManagedArrowTable(Movable):
    """RAII memory manager for heap-allocated ArrowArray and ArrowSchema allocations.

    Invokes the Arrow C release callbacks and deallocates owned allocations
    when the instance goes out of scope.

    Traits:
        Movable: Supports move semantics to transfer ownership.

    Fields:
        _array_alloc: Owned allocation for the root ArrowArray struct.
        _schema_alloc: Owned allocation for the root ArrowSchema struct.
    """

    var _array_alloc: Allocation[ArrowArray]
    var _schema_alloc: Allocation[ArrowSchema]

    def __init__(
        out self,
        var array_alloc: Allocation[ArrowArray],
        var schema_alloc: Allocation[ArrowSchema],
    ):
        """Initializes manager with owned ArrowArray and ArrowSchema allocations.

        Args:
            array_alloc: Owned allocation containing the root ArrowArray.
            schema_alloc: Owned allocation containing the root ArrowSchema.
        """
        self._array_alloc = array_alloc^
        self._schema_alloc = schema_alloc^

    def __init__(out self, *, deinit move: Self):
        """Move constructor transferring ownership.

        Args:
            move: Source ManagedArrowTable being moved from.
        """
        self._array_alloc = move._array_alloc^
        self._schema_alloc = move._schema_alloc^

    def __deinit__(deinit self):
        """Releases Arrow resources via FFI callbacks and deallocates memory."""
        _ = external_call["molars_release_array", NoneType](
            self._array_alloc.unsafe_ptr()
        )
        _ = external_call["molars_release_schema", NoneType](
            self._schema_alloc.unsafe_ptr()
        )
        dealloc(self._array_alloc^)
        dealloc(self._schema_alloc^)

    def array_ptr(self) -> ImmPointer[ArrowArray, origin_of(self)]:
        """Returns a pointer to the owned root ArrowArray struct."""
        return self._array_alloc.unsafe_ptr().unsafe_origin_cast[origin_of(self)]()

    def schema_ptr(self) -> ImmPointer[ArrowSchema, origin_of(self)]:
        """Returns a pointer to the owned root ArrowSchema struct."""
        return self._schema_alloc.unsafe_ptr().unsafe_origin_cast[origin_of(self)]()

    def array(self) -> ArrowArray:
        """Returns a copy of the root ArrowArray struct."""
        return self._array_alloc.unsafe_ptr()[]

    def schema(self) -> ArrowSchema:
        """Returns a copy of the root ArrowSchema struct."""
        return self._schema_alloc.unsafe_ptr()[]

    def num_rows(self) -> Int:
        """Returns the row count from the root ArrowArray."""
        return Int(self._array_alloc.unsafe_ptr()[].length)

    def num_cols(self) -> Int:
        """Returns the column count from the root ArrowArray."""
        return Int(self._array_alloc.unsafe_ptr()[].n_children)

    def get_column_array(self, col_idx: Int) raises -> ArrowArray:
        """Extracts the child ArrowArray for the specified column index.

        Args:
            col_idx: Zero-based column index.

        Returns:
            Child ArrowArray for the column.

        Raises:
            Error: If col_idx is out of range or child pointer is null.
        """
        if col_idx < 0 or col_idx >= self.num_cols():
            raise Error("Column index out of bounds")
        guard case .some(children) = self._array_alloc.unsafe_ptr()[].children else:
            raise Error("ArrowArray children pointer is null")
        guard case .some(child_ptr) = children[unsafe_offset=col_idx] else:
            raise Error(t"ArrowArray child pointer at index {col_idx} is null")
        return child_ptr[]

    def get_column_schema(self, col_idx: Int) raises -> ArrowSchema:
        """Extracts the child ArrowSchema for the specified column index.

        Args:
            col_idx: Zero-based column index.

        Returns:
            Child ArrowSchema for the column.

        Raises:
            Error: If col_idx is out of range or child pointer is null.
        """
        if col_idx < 0 or col_idx >= self.num_cols():
            raise Error("Column index out of bounds")
        guard case .some(children) = self._schema_alloc.unsafe_ptr()[].children else:
            raise Error("ArrowSchema children pointer is null")
        guard case .some(child_ptr) = children[unsafe_offset=col_idx] else:
            raise Error(t"ArrowSchema child pointer at index {col_idx} is null")
        return child_ptr[]

    def get_column_name(self, col_idx: Int) raises -> String:
        """Retrieves the name of the column at col_idx.

        Args:
            col_idx: Zero-based column index.

        Returns:
            Column name string.

        Raises:
            Error: If col_idx is out of range.
        """
        var col_schema = self.get_column_schema(col_idx)
        return col_schema.name_str()

    def get_column_format(self, col_idx: Int) raises -> String:
        """Retrieves the Arrow format code of the column at col_idx.

        Args:
            col_idx: Zero-based column index.

        Returns:
            Arrow format code (e.g. 'g', 'l', 'vu').

        Raises:
            Error: If col_idx is out of range.
        """
        var col_schema = self.get_column_schema(col_idx)
        return col_schema.format_str()
