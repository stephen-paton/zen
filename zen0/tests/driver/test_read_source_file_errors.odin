package zen0__tests__driver

import "base:runtime"
import "core:os"
import "core:path/filepath"
import "core:testing"

import "../../src/driver"
import "../../src/lexer"

@(test)
test_read_source_file_errors :: proc(t: ^testing.T) {
    path := write_temp_source_file(t, "")
    directory := filepath.dir(path)

    // a directory
    expect_file_error(t, directory, driver.FileError_Directory {})

    // a file that doesn't exist
    missing_path, _ := filepath.join({ directory, "missing.zen" })
    defer delete(missing_path)

    expect_file_error(t, missing_path, driver.FileError_Unreadable { error = os.General_Error.Not_Exist })

    // a file just over the limit
    expect_file_error(t, write_too_large_temp_source_file(t), driver.FileError_TooLarge { size = lexer.SOURCE_SIZE_MAX + 1 })
}

// Expects reading the file at `path` to fail with exactly `expected`, before allocating anything
@(private="file")
expect_file_error :: proc(t: ^testing.T, path: string, expected: driver.FileError, loc := #caller_location) {
    src, error := driver.read_source_file(path, runtime.panic_allocator())

    testing.expect_value(t, src, "", loc)
    testing.expect_value(t, error, expected, loc)
}
