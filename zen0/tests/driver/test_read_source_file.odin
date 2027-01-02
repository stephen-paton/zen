package zen0__tests__driver

import "core:testing"

import "../../src/driver"

@(test)
test_read_source_file :: proc(t: ^testing.T) {
    // every byte, as it is in the file
    path := write_temp_source_file(t, "x := 1\r\ny := \"ä\"\n")

    src, error := driver.read_source_file(path)
    defer delete(src)

    testing.expect_value(t, src, "x := 1\r\ny := \"ä\"\n")
    testing.expect_value(t, error, nil)
}
