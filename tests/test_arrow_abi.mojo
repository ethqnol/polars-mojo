from std.memory import Layout, alloc, dealloc
from std.sys.info import size_of
from std.testing import TestSuite, assert_equal
from molars.arrow_abi import ArrowArray, ArrowSchema
from molars.bridge import MolarsBridge


def test_arrow_schema_size() raises:
    assert_equal(size_of[ArrowSchema](), 72)


def test_arrow_array_size() raises:
    assert_equal(size_of[ArrowArray](), 80)


def test_release_null_safety() raises:
    var dummy_array_alloc = alloc(Layout[ArrowArray](length=1))
    dummy_array_alloc.unsafe_ptr()[].release = None
    MolarsBridge.release_array(dummy_array_alloc.unsafe_ptr())
    dealloc(dummy_array_alloc^)

    var dummy_schema_alloc = alloc(Layout[ArrowSchema](length=1))
    dummy_schema_alloc.unsafe_ptr()[].release = None
    MolarsBridge.release_schema(dummy_schema_alloc.unsafe_ptr())
    dealloc(dummy_schema_alloc^)


def main() raises:
    TestSuite.discover_tests[__functions_in_module()]().run()
