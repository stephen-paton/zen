package zen0__tests

import "core:strings"
import "core:testing"

import zen0 "../src"

@(test)
test_print_version :: proc(t: ^testing.T) {
    // the version alone, with no commit given to the build
    output := strings.builder_make()
    defer strings.builder_destroy(&output)

    zen0.print_version(strings.to_writer(&output))

    testing.expect_value(t, strings.to_string(output), "zen0 0.1.0\n")
}
