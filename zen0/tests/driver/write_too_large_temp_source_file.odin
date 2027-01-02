package zen0__tests__driver

import "core:os"
import "core:testing"

import "../../src/lexer"

// Writes a file one byte over `SOURCE_SIZE_MAX` to a new temporary directory and returns its path (both removed when
// the test ends)
//
// Its size is set without writing its bytes
write_too_large_temp_source_file :: proc(t: ^testing.T) -> (path: string) {
    path = write_temp_source_file(t, "")

    file, open_error := os.open(path, { .Write })

    if open_error != nil { testing.fail_now(t, "can't open the temporary source file") }

    truncate_error := os.truncate(file, lexer.SOURCE_SIZE_MAX + 1)
    os.close(file)

    if truncate_error != nil { testing.fail_now(t, "can't size the temporary source file") }

    return
}
