package zen0__tests__driver

import "core:fmt"
import "core:io"
import "core:path/filepath"
import "core:strings"
import "core:testing"

import "../../src/driver"

@(test)
test_run_zen0_errors :: proc(t: ^testing.T) {
    // a usage error, then the usage line, with exit code 2
    expect_run(t, { "--x" }, 2, "", "zen0: error: unknown option `--x`\nusage: zen0 [options] <file.zen>\n")
    expect_run(t, {}, 2, "", "zen0: error: no file given\nusage: zen0 [options] <file.zen>\n")
    expect_run(t, { "a.zen", "b.zen" }, 2, "", "zen0: error: more than one file given (`a.zen` and `b.zen`)\nusage: zen0 [options] <file.zen>\n")
    expect_run(t, { "a.zen", "b.zen", "c.zen", "d.zen" }, 2, "", "zen0: error: more than one file given (`a.zen`, `b.zen` and 2 more)\nusage: zen0 [options] <file.zen>\n")

    // a file that can't be compiled, as an error about the whole file, with exit code 1
    path := write_temp_source_file(t, "x := 0b2\n")
    directory := filepath.dir(path)

    expect_run(t, { directory }, 1, "", fmt.tprintf("%s: error: can't read the file (it's a directory)\n", directory))

    missing_path, _ := filepath.join({ directory, "missing.zen" })
    defer delete(missing_path)

    expect_run(t, { missing_path }, 1, "", fmt.tprintf("%s: error: can't read the file (file does not exist)\n", missing_path))

    large_path := write_too_large_temp_source_file(t)

    expect_run(t, { large_path }, 1, "", fmt.tprintf("%s: error: file is over the 128 MiB limit (134217729 bytes)\n", large_path))

    // a file that isn't valid UTF-8, as an error at its first invalid sequence, with exit code 1
    byte_path := write_temp_source_file(t, "s := \"\xff\"\n")

    expect_run(t, { byte_path }, 1, "", fmt.tprintf("%s:1:7: error: file isn't valid UTF-8 (byte 0xFF)\n    s := \"�\"\n          ^\n", byte_path))

    surrogate_path := write_temp_source_file(t, "x := 1\n\té := \"\xed\xa0\x80\"\n")

    expect_run(t, { surrogate_path }, 1, "", fmt.tprintf("%s:2:8: error: file isn't valid UTF-8 (byte 0xED)\n    \té := \"���\"\n    \t      ^\n", surrogate_path))

    // stdout that can't be written, reported on stderr, with exit code 1
    stderr := strings.builder_make()
    defer strings.builder_destroy(&stderr)

    exit_code := driver.run_zen0({ "--version" }, FAILING_WRITER, strings.to_writer(&stderr))
    testing.expect_value(t, exit_code, 1)
    testing.expect_value(t, strings.to_string(stderr), "zen0: error: can't write to stdout\n")

    // a failed write doesn't hide a failure the run already had
    strings.builder_reset(&stderr)
    exit_code = driver.run_zen0({ "--dump-tree", path }, FAILING_WRITER, strings.to_writer(&stderr))
    testing.expect_value(t, exit_code, 1)
    testing.expect_value(t, strings.to_string(stderr), fmt.tprintf("%s:1:8: error: `2` isn't a binary digit\n    x := 0b2\n           ^\nzen0: error: can't write to stdout\n", path))

    stdout := strings.builder_make()
    defer strings.builder_destroy(&stdout)

    exit_code = driver.run_zen0({ "--x" }, strings.to_writer(&stdout), FAILING_WRITER)
    testing.expect_value(t, exit_code, 2)
    testing.expect_value(t, strings.to_string(stdout), "")

    // the failing writer offers only writing
    testing.expect_value(t, io.query(FAILING_WRITER), io.Stream_Mode_Set { .Write, .Query })
}
