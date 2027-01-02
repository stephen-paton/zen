package zen0__tests__driver

import "core:strings"
import "core:testing"

import "../../src/driver"

// Expects zen0, run as `arguments` ask, to return `expected_exit_code` and write exactly `expected_stdout` and
// `expected_stderr`
expect_run :: proc(t: ^testing.T, arguments: []string, expected_exit_code: int, expected_stdout: string, expected_stderr: string, loc := #caller_location) {
    stdout := strings.builder_make()
    defer strings.builder_destroy(&stdout)

    stderr := strings.builder_make()
    defer strings.builder_destroy(&stderr)

    exit_code := driver.run_zen0(arguments, strings.to_writer(&stdout), strings.to_writer(&stderr))

    testing.expect_value(t, exit_code, expected_exit_code, loc)
    testing.expect_value(t, strings.to_string(stdout), expected_stdout, loc)
    testing.expect_value(t, strings.to_string(stderr), expected_stderr, loc)
}
