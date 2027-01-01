package zen0__driver

import "core:os"

import "../lexer"

// Reads the whole file at `path` (allocated with `allocator`, and owned by the caller)
//
// A directory, or a file over `SOURCE_SIZE_MAX` bytes, is rejected before anything is read, and nothing is left to free
// when it returns an error
read_source_file :: proc(path: string, allocator := context.allocator) -> (src: string, error: FileError) {
    if os.is_dir(path) { return "", FileError_Directory {} }

    file, open_error := os.open(path)

    if open_error != nil { return "", FileError_Unreadable { error = open_error } }

    defer os.close(file)

    size, size_error := os.file_size(file)

    if size_error != nil { return "", FileError_Unreadable { error = size_error } }

    if size > lexer.SOURCE_SIZE_MAX { return "", FileError_TooLarge { size = size } }

    data, read_error := os.read_entire_file(file, allocator)

    if read_error != nil {
        delete(data, allocator)

        return "", FileError_Unreadable { error = read_error }
    }

    // the file grew after its size was found
    if len(data) > lexer.SOURCE_SIZE_MAX {
        delete(data, allocator)

        return "", FileError_TooLarge { size = i64(len(data)) }
    }

    src = string(data)

    return
}
