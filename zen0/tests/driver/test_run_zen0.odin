package zen0__tests__driver

import "core:strings"
import "core:testing"

import "../../src/driver"

@(test)
test_run_zen0 :: proc(t: ^testing.T) {
    // the help and the version, to stdout
    expect_run(t, { "--help" }, 0, HELP, "")
    expect_run(t, { "--version" }, 0, "zen0 0.1.0\n", "")

    // a file without errors, which prints nothing
    expect_run(t, { write_temp_source_file(t, "x := 1\n") }, 0, "", "")

    // the whole dump before the first diagnostic, even with both streams going to the same place (and more diagnostics
    // than a buffer holds)
    path := write_temp_source_file(t, strings.repeat("|> d\n", 100, context.temp_allocator))

    output := strings.builder_make()
    defer strings.builder_destroy(&output)

    exit_code := driver.run_zen0({ "--dump-tree", path }, strings.to_writer(&output), strings.to_writer(&output))
    text := strings.to_string(output)
    eof_line_end := strings.index(text, "_EOF 101:1 \"\"\n") + len("_EOF 101:1 \"\"\n")
    first_error_start := strings.index(text, ": error: ")

    testing.expect_value(t, exit_code, 1)
    testing.expect(t, len(text) - eof_line_end > 4096, "the diagnostics fit in a buffer")
    testing.expect(t, strings.has_prefix(text, "_File 1:1\n"), "the output doesn't start with the dump")
    testing.expect(t, first_error_start > eof_line_end, "a diagnostic comes before the end of the dump")
    testing.expect_value(t, strings.count(text, ": error: "), 100)
}

// What `--help` prints
@(private="file")
HELP :: `usage: zen0 [options] <file.zen>

Checks a Zen source file, reporting every error it finds.

options:
  --dump-tree  print the file's tree to stdout
  --help       print this help and exit
  --version    print the version and exit
  --           treat every later argument as a file
`
