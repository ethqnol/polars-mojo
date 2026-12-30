from std.ffi import CStringSpan, c_char, external_call
from std.memory import ImmPointer, Layout, MutPointer, alloc, dealloc
from molars.arrow_abi import ArrowArray, ArrowSchema


struct MolarsBridge:
    @staticmethod
    @inline(.always)
    def read_csv(
        path: String,
        array: MutPointer[ArrowArray, _],
        schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var path_copy = path + "\0"
        var ret = external_call["molars_read_csv", Int32](
            path_copy.unsafe_ptr(),
            array,
            schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_read_csv failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def read_parquet(
        path: String,
        array: MutPointer[ArrowArray, _],
        schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var path_copy = path + "\0"
        var ret = external_call["molars_read_parquet", Int32](
            path_copy.unsafe_ptr(),
            array,
            schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_read_parquet failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def sql_query(
        query: String,
        table_name: String,
        file_path: String,
        array: MutPointer[ArrowArray, _],
        schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var q_copy = query + "\0"
        var t_copy = table_name + "\0"
        var f_copy = file_path + "\0"
        var ret = external_call["molars_sql_query", Int32](
            q_copy.unsafe_ptr(),
            t_copy.unsafe_ptr(),
            f_copy.unsafe_ptr(),
            array,
            schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_sql_query failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def write_csv(
        array: ImmPointer[ArrowArray, _],
        schema: ImmPointer[ArrowSchema, _],
        path: String,
    ) raises -> Int32:
        var path_copy = path + "\0"
        var ret = external_call["molars_write_csv", Int32](
            array,
            schema,
            path_copy.unsafe_ptr(),
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_write_csv failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def write_parquet(
        array: ImmPointer[ArrowArray, _],
        schema: ImmPointer[ArrowSchema, _],
        path: String,
    ) raises -> Int32:
        var path_copy = path + "\0"
        var ret = external_call["molars_write_parquet", Int32](
            array,
            schema,
            path_copy.unsafe_ptr(),
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_write_parquet failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def slice_df(
        array: ImmPointer[ArrowArray, _],
        schema: ImmPointer[ArrowSchema, _],
        offset: Int64,
        length: Int,
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var ret = external_call["molars_slice", Int32](
            array,
            schema,
            offset,
            length,
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_slice failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def select_columns(
        array: ImmPointer[ArrowArray, _],
        schema: ImmPointer[ArrowSchema, _],
        col_names_csv: String,
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var cols_copy = col_names_csv + "\0"
        var ret = external_call["molars_select_columns", Int32](
            array,
            schema,
            cols_copy.unsafe_ptr(),
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_select_columns failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def drop_columns(
        array: ImmPointer[ArrowArray, _],
        schema: ImmPointer[ArrowSchema, _],
        col_names_csv: String,
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var cols_copy = col_names_csv + "\0"
        var ret = external_call["molars_drop_columns", Int32](
            array,
            schema,
            cols_copy.unsafe_ptr(),
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_drop_columns failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def rename_column(
        array: ImmPointer[ArrowArray, _],
        schema: ImmPointer[ArrowSchema, _],
        old_name: String,
        new_name: String,
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var old_copy = old_name + "\0"
        var new_copy = new_name + "\0"
        var ret = external_call["molars_rename_column", Int32](
            array,
            schema,
            old_copy.unsafe_ptr(),
            new_copy.unsafe_ptr(),
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_rename_column failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def groupby_agg(
        array: ImmPointer[ArrowArray, _],
        schema: ImmPointer[ArrowSchema, _],
        keys_csv: String,
        aggs_csv: String,
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var keys_copy = keys_csv + "\0"
        var aggs_copy = aggs_csv + "\0"
        var ret = external_call["molars_groupby_agg", Int32](
            array,
            schema,
            keys_copy.unsafe_ptr(),
            aggs_copy.unsafe_ptr(),
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_groupby_agg failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def read_csv_ex(
        path: String,
        try_parse_dates: Bool,
        array: MutPointer[ArrowArray, _],
        schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var path_copy = path + "\0"
        var parse_dates = Int32(1) if try_parse_dates else Int32(0)
        var ret = external_call["molars_read_csv_ex", Int32](
            path_copy.unsafe_ptr(),
            parse_dates,
            array,
            schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_read_csv_ex failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def filter_df[
        mask_origin: ImmOrigin = ImmStaticOrigin
    ](
        array: ImmPointer[ArrowArray, _],
        schema: ImmPointer[ArrowSchema, _],
        mask_ptr: Optional[ImmPointer[UInt8, mask_origin]],
        mask_len: Int,
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var ret = external_call["molars_filter", Int32](
            array,
            schema,
            mask_ptr,
            mask_len,
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_filter failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def sort_df(
        array: ImmPointer[ArrowArray, _],
        schema: ImmPointer[ArrowSchema, _],
        by_csv: String,
        descending_csv: String,
        nulls_last: Bool,
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var by_copy = by_csv + "\0"
        var desc_copy = descending_csv + "\0"
        var nl = Int32(1) if nulls_last else Int32(0)
        var ret = external_call["molars_sort", Int32](
            array,
            schema,
            by_copy.unsafe_ptr(),
            desc_copy.unsafe_ptr(),
            nl,
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_sort failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def join_df(
        left_array: ImmPointer[ArrowArray, _],
        left_schema: ImmPointer[ArrowSchema, _],
        right_array: ImmPointer[ArrowArray, _],
        right_schema: ImmPointer[ArrowSchema, _],
        left_on_csv: String,
        right_on_csv: String,
        how: String,
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var lon_copy = left_on_csv + "\0"
        var ron_copy = right_on_csv + "\0"
        var how_copy = how + "\0"
        var ret = external_call["molars_join", Int32](
            left_array,
            left_schema,
            right_array,
            right_schema,
            lon_copy.unsafe_ptr(),
            ron_copy.unsafe_ptr(),
            how_copy.unsafe_ptr(),
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_join failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def drop_nulls(
        array: ImmPointer[ArrowArray, _],
        schema: ImmPointer[ArrowSchema, _],
        subset_csv: String,
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var sub_copy = subset_csv + "\0"
        var ret = external_call["molars_drop_nulls", Int32](
            array,
            schema,
            sub_copy.unsafe_ptr(),
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_drop_nulls failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def fill_null_float64(
        array: ImmPointer[ArrowArray, _],
        schema: ImmPointer[ArrowSchema, _],
        col_name: String,
        value: Float64,
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var col_copy = col_name + "\0"
        var ret = external_call["molars_fill_null_float64", Int32](
            array,
            schema,
            col_copy.unsafe_ptr(),
            value,
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_fill_null_float64 failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def fill_null_int64(
        array: ImmPointer[ArrowArray, _],
        schema: ImmPointer[ArrowSchema, _],
        col_name: String,
        value: Int64,
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var col_copy = col_name + "\0"
        var ret = external_call["molars_fill_null_int64", Int32](
            array,
            schema,
            col_copy.unsafe_ptr(),
            value,
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_fill_null_int64 failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def fill_null_str(
        array: ImmPointer[ArrowArray, _],
        schema: ImmPointer[ArrowSchema, _],
        col_name: String,
        value: String,
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var col_copy = col_name + "\0"
        var val_copy = value + "\0"
        var ret = external_call["molars_fill_null_str", Int32](
            array,
            schema,
            col_copy.unsafe_ptr(),
            val_copy.unsafe_ptr(),
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_fill_null_str failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def fill_null_strategy(
        array: ImmPointer[ArrowArray, _],
        schema: ImmPointer[ArrowSchema, _],
        col_name: String,
        strategy: String,
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var col_copy = col_name + "\0"
        var strat_copy = strategy + "\0"
        var ret = external_call["molars_fill_null_strategy", Int32](
            array,
            schema,
            col_copy.unsafe_ptr(),
            strat_copy.unsafe_ptr(),
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_fill_null_strategy failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def with_column_f64[
        arr_origin: ImmOrigin = ImmStaticOrigin,
        sch_origin: ImmOrigin = ImmStaticOrigin,
        data_origin: ImmOrigin = ImmStaticOrigin,
        valid_origin: ImmOrigin = ImmStaticOrigin,
    ](
        array: Optional[ImmPointer[ArrowArray, arr_origin]],
        schema: Optional[ImmPointer[ArrowSchema, sch_origin]],
        col_name: String,
        data_ptr: Optional[ImmPointer[Float64, data_origin]],
        length: Int,
        valid_ptr: Optional[ImmPointer[UInt8, valid_origin]],
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var name_copy = col_name + "\0"
        var ret = external_call["molars_with_column_f64", Int32](
            array,
            schema,
            name_copy.unsafe_ptr(),
            data_ptr,
            length,
            valid_ptr,
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_with_column_f64 failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def with_column_f32[
        arr_origin: ImmOrigin = ImmStaticOrigin,
        sch_origin: ImmOrigin = ImmStaticOrigin,
        data_origin: ImmOrigin = ImmStaticOrigin,
        valid_origin: ImmOrigin = ImmStaticOrigin,
    ](
        array: Optional[ImmPointer[ArrowArray, arr_origin]],
        schema: Optional[ImmPointer[ArrowSchema, sch_origin]],
        col_name: String,
        data_ptr: Optional[ImmPointer[Float32, data_origin]],
        length: Int,
        valid_ptr: Optional[ImmPointer[UInt8, valid_origin]],
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var name_copy = col_name + "\0"
        var ret = external_call["molars_with_column_f32", Int32](
            array,
            schema,
            name_copy.unsafe_ptr(),
            data_ptr,
            length,
            valid_ptr,
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_with_column_f32 failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def with_column_i64[
        arr_origin: ImmOrigin = ImmStaticOrigin,
        sch_origin: ImmOrigin = ImmStaticOrigin,
        data_origin: ImmOrigin = ImmStaticOrigin,
        valid_origin: ImmOrigin = ImmStaticOrigin,
    ](
        array: Optional[ImmPointer[ArrowArray, arr_origin]],
        schema: Optional[ImmPointer[ArrowSchema, sch_origin]],
        col_name: String,
        data_ptr: Optional[ImmPointer[Int64, data_origin]],
        length: Int,
        valid_ptr: Optional[ImmPointer[UInt8, valid_origin]],
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var name_copy = col_name + "\0"
        var ret = external_call["molars_with_column_i64", Int32](
            array,
            schema,
            name_copy.unsafe_ptr(),
            data_ptr,
            length,
            valid_ptr,
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_with_column_i64 failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def with_column_i32[
        arr_origin: ImmOrigin = ImmStaticOrigin,
        sch_origin: ImmOrigin = ImmStaticOrigin,
        data_origin: ImmOrigin = ImmStaticOrigin,
        valid_origin: ImmOrigin = ImmStaticOrigin,
    ](
        array: Optional[ImmPointer[ArrowArray, arr_origin]],
        schema: Optional[ImmPointer[ArrowSchema, sch_origin]],
        col_name: String,
        data_ptr: Optional[ImmPointer[Int32, data_origin]],
        length: Int,
        valid_ptr: Optional[ImmPointer[UInt8, valid_origin]],
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var name_copy = col_name + "\0"
        var ret = external_call["molars_with_column_i32", Int32](
            array,
            schema,
            name_copy.unsafe_ptr(),
            data_ptr,
            length,
            valid_ptr,
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_with_column_i32 failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def with_column_bool[
        arr_origin: ImmOrigin = ImmStaticOrigin,
        sch_origin: ImmOrigin = ImmStaticOrigin,
        data_origin: ImmOrigin = ImmStaticOrigin,
        valid_origin: ImmOrigin = ImmStaticOrigin,
    ](
        array: Optional[ImmPointer[ArrowArray, arr_origin]],
        schema: Optional[ImmPointer[ArrowSchema, sch_origin]],
        col_name: String,
        data_ptr: Optional[ImmPointer[UInt8, data_origin]],
        length: Int,
        valid_ptr: Optional[ImmPointer[UInt8, valid_origin]],
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var name_copy = col_name + "\0"
        var ret = external_call["molars_with_column_bool", Int32](
            array,
            schema,
            name_copy.unsafe_ptr(),
            data_ptr,
            length,
            valid_ptr,
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_with_column_bool failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def with_column_str[
        arr_origin: ImmOrigin = ImmStaticOrigin,
        sch_origin: ImmOrigin = ImmStaticOrigin,
        bytes_origin: ImmOrigin = ImmStaticOrigin,
        offsets_origin: ImmOrigin = ImmStaticOrigin,
        valid_origin: ImmOrigin = ImmStaticOrigin,
    ](
        array: Optional[ImmPointer[ArrowArray, arr_origin]],
        schema: Optional[ImmPointer[ArrowSchema, sch_origin]],
        col_name: String,
        bytes_ptr: Optional[ImmPointer[UInt8, bytes_origin]],
        bytes_len: Int,
        offsets_ptr: Optional[ImmPointer[Int64, offsets_origin]],
        length: Int,
        valid_ptr: Optional[ImmPointer[UInt8, valid_origin]],
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var name_copy = col_name + "\0"
        var ret = external_call["molars_with_column_str", Int32](
            array,
            schema,
            name_copy.unsafe_ptr(),
            bytes_ptr,
            bytes_len,
            offsets_ptr,
            length,
            valid_ptr,
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_with_column_str failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def vstack_df(
        left_array: ImmPointer[ArrowArray, _],
        left_schema: ImmPointer[ArrowSchema, _],
        right_array: ImmPointer[ArrowArray, _],
        right_schema: ImmPointer[ArrowSchema, _],
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var ret = external_call["molars_vstack", Int32](
            left_array,
            left_schema,
            right_array,
            right_schema,
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_vstack failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def hstack_df(
        left_array: ImmPointer[ArrowArray, _],
        left_schema: ImmPointer[ArrowSchema, _],
        right_array: ImmPointer[ArrowArray, _],
        right_schema: ImmPointer[ArrowSchema, _],
        out_array: MutPointer[ArrowArray, _],
        out_schema: MutPointer[ArrowSchema, _],
    ) raises -> Int32:
        var ret = external_call["molars_hstack", Int32](
            left_array,
            left_schema,
            right_array,
            right_schema,
            out_array,
            out_schema,
        )
        if ret != 0:
            var err = MolarsBridge.get_last_error()
            raise Error(t"molars_hstack failed (code {ret}): {err}")
        return ret

    @staticmethod
    @inline(.always)
    def release_array(array: MutPointer[ArrowArray, _]):
        _ = external_call["molars_release_array", NoneType](array)

    @staticmethod
    @inline(.always)
    def release_schema(schema: MutPointer[ArrowSchema, _]):
        _ = external_call["molars_release_schema", NoneType](schema)

    @staticmethod
    def get_last_error() -> String:
        var buf_alloc = alloc(Layout[c_char](length=1024))
        var buf = buf_alloc.unsafe_ptr()
        var n = external_call["molars_get_last_error", Int32](buf, 1024)
        var res = String("Unknown error")
        if n > 0:
            res = String(CStringSpan(unsafe_from_ptr=buf))
        dealloc(buf_alloc^)
        return res
