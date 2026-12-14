---
title: Overview
sidebar_label: Overview
slug: /
---

# molars Documentation

`molars` provides high-performance, native Mojo bindings for Polars via the Apache Arrow C Data Interface. It enables Mojo applications to ingest CSV and Parquet files, execute optimized SQL queries, filter, sort, and join in-memory tables, perform parallel multithreaded group-bys, evaluate vectorized SIMD calculations, and export tabular data with zero memory copies between the Rust engine and Mojo.

## Features

- **Zero-Copy Arrow ABI**: Reads data directly into Arrow `StructArray` buffers with validity bitmaps and RAII release callbacks, without serialization or Python runtime overhead.
- **File Ingestion & Export**: Multithreaded CSV (with optional `try_parse_dates`) and Parquet ingestion (`read_csv`, `read_parquet`) and serializing back to disk (`write_csv`, `write_parquet`) powered by Polars.
- **Table Slicing & Projections**: Fast row slicing (`head`, `tail`) and column projection, deletion, and renaming (`select`, `drop`, `rename`).
- **In-Memory Table Operations**: Boolean mask filtering (`filter`), multi-column sorting (`sort`), and in-memory joins (`join`: `inner`, `left`, `right`, `full`, `semi`, `anti`, `cross`).
- **Null & Boolean Support**: `BooleanSeries`, Series comparison operators (`>`, `>=`, `<`, `<=`, `==`, `!=`, string predicates), Arrow validity bitmap inspection (`is_null`, `is_not_null`, `count_nulls`), and null handling (`drop_nulls`, `fill_null`, `fill_null_strategy`).
- **Temporal Types**: Native Arrow `Date` (`tdD`), `Datetime` (`tss:`/`tsm:`/`tsu:`/`tsn:`), and `Duration` (`tDs`/`tDm`/`tDu`/`tDn`) support with ISO-8601 formatters and optional `try_parse_dates=True` in `read_csv`.
- **Parallel GroupBy & Aggregations**: Multithreaded grouping engine (`group_by`, `groupby`) supporting `agg`, `sum`, `mean`, `count`, and multi-aggregation strings with column aliasing (`col:op:alias`).
- **SQL Queries**: Run SQL statements with joins, aggregations, and filters via the Polars `SQLContext` query engine.
- **SIMD Reductions**: Vectorized column reductions (`sum`, `mean`, `min`, `max`, `var`, `std`) dynamically dispatched or specialized for Float64, Float32, Int64, and Int32 using Mojo's hardware vector primitives.
- **Vectorized Arithmetic & Broadcasting**: Element-wise series operations (`+`, `-`, `*`, `/`) and scalar broadcasting accelerated by SIMD vectorization.
- **Zero-Cost UDF Closures (`apply`)**: Apply arbitrary pure Mojo functions and stateful closures element-wise directly across contiguous Arrow buffers without FFI overhead.
- **String Support**: Comprehensive zero-copy decoding for 32-bit Utf8 (`u`), 64-bit LargeUtf8 (`U`), and Arrow StringView (`vu`).

## Scope & Limitations (v0.2.0)

`molars` provides an extensive foundation for high-performance tabular compute in Mojo:

- **Supported**: `DataFrame.read_csv` (with `try_parse_dates`), `DataFrame.read_parquet`, `DataFrame.write_csv`, `DataFrame.write_parquet`, `DataFrame.sql`, row slicing (`head`, `tail`), column projections (`select`, `drop`, `rename`), in-memory `filter`, `sort`, `join`, null handling (`drop_nulls`, `fill_null`, `fill_null_strategy`), `BooleanSeries` & comparison operators, temporal types (`Date`, `Datetime`, `Duration`), parallel groupby aggregations (`group_by`, `groupby`, `agg`, `sum`, `mean`, `count`), dynamic & type-specific SIMD reductions, SIMD element-wise arithmetic & scalar broadcasting, element-wise UDF closures (`apply`, `apply_float64`, `apply_int64`), and low-level Arrow C ABI structs.
- **Not yet supported**: Fluent expression DSL (`col(...)`), nested types (`List`, `Struct`, `Map`), and out-of-core streaming execution.

## Documentation Index

- [Getting Started](./getting-started.md): Installation, compilation, and an end-to-end tutorial.
- [DataFrame API](./dataframe.md): Loading files, filtering, sorting, joins, null handling, GroupBy aggregations, and terminal display.
- [Series API & SIMD](./series.md): Pointer access, scalar indexing, comparisons, `BooleanSeries`, temporal types, SIMD reductions, arithmetic, and UDF closures.
- [SQL Engine](./sql.md): Querying CSV and Parquet files using Polars SQL.
- [Arrow C Data Interface](./arrow-abi.md): Memory lifecycle, ABI structs, and type mappings.
- [Architecture & Memory](./architecture.md): System design, FFI boundary, and zero-copy data flow.
- [API Reference](./api-reference.md): Auto-generated API documentation from `mojo doc`.

