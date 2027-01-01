package zen0__driver

import "core:fmt"
import "core:io"
import "core:os"

import "../lexer"

// Prints `error` to `writer` as an error about the file at `path` as a whole (so with no line, column or source line)
print_file_error :: proc(writer: io.Writer, path: string, error: FileError) {
    switch variant in error {
        case FileError_Directory:
            fmt.wprintf(writer, "%s: error: can't read the file (it's a directory)\n", path, flush = false)
        case FileError_TooLarge:
            fmt.wprintf(writer, "%s: error: file is over the %d MiB limit (%d bytes)\n", path, lexer.SOURCE_SIZE_MAX >> 20, variant.size, flush = false)
        case FileError_Unreadable:
            fmt.wprintf(writer, "%s: error: can't read the file (%s)\n", path, os.error_string(variant.error), flush = false)
    }
}
