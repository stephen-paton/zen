package zen0__tests__driver

import "core:strings"
import "core:testing"

import "../../src/driver"

@(test)
test_print_version :: proc(t: ^testing.T) {
    // the version alone, with no commit given to the build
    output := strings.builder_make()
    defer strings.builder_destroy(&output)

    driver.print_version(strings.to_writer(&output))

    testing.expect_value(t, strings.to_string(output), "zen0 0.1.0\n")
}
