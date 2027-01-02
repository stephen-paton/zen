package zen0__tests__driver

import "core:os"
import "core:path/filepath"
import "core:testing"

// Writes `src` to a file in a new temporary directory and returns its path (both removed when the test ends)
write_temp_source_file :: proc(t: ^testing.T, src: string) -> (path: string) {
    directory, directory_error := os.make_directory_temp("", "zen0_test_*", context.allocator)

    if directory_error != nil { testing.fail_now(t, "can't make a temporary directory") }

    defer delete(directory)

    held_path := new(string)
    held_path^, _ = filepath.join({ directory, "main.zen" })
    testing.cleanup(t, remove_temp_source_file, held_path)

    if os.write_entire_file(held_path^, src) != nil { testing.fail_now(t, "can't write a temporary source file") }

    path = held_path^

    return
}

// Removes the file whose path `held_path` points at, with its directory, then frees that path
@(private="file")
remove_temp_source_file :: proc(held_path: rawptr) {
    path := (^string)(held_path)

    os.remove_all(os.dir(path^))

    delete(path^)
    free(path)
}
