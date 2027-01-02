package zen0__tests__driver

import "core:testing"

import "../../src/driver"

@(test)
test_read_arguments :: proc(t: ^testing.T) {
    expect_request(t, { "a.zen" }, driver.Request_Compile { path = "a.zen" })

    // an option anywhere among the arguments
    expect_request(t, { "--dump-tree", "a.zen" }, driver.Request_Compile { path = "a.zen", is_tree_dumped = true })
    expect_request(t, { "a.zen", "--dump-tree" }, driver.Request_Compile { path = "a.zen", is_tree_dumped = true })

    // a repeated option, which does nothing more
    expect_request(t, { "--dump-tree", "a.zen", "--dump-tree" }, driver.Request_Compile { path = "a.zen", is_tree_dumped = true })
    expect_request(t, { "--help", "--help" }, driver.Request_Help {})

    // `--help` wins over everything, then `--version`
    expect_request(t, { "--help" }, driver.Request_Help {})
    expect_request(t, { "--version" }, driver.Request_Version {})
    expect_request(t, { "--version", "--help" }, driver.Request_Help {})
    expect_request(t, { "a.zen", "b.zen", "--x", "--help" }, driver.Request_Help {})
    expect_request(t, { "a.zen", "b.zen", "--x", "--version" }, driver.Request_Version {})

    // `--` makes every later argument a file, even one that looks like an option
    expect_request(t, { "--", "--help" }, driver.Request_Compile { path = "--help" })
    expect_request(t, { "--", "--" }, driver.Request_Compile { path = "--" })
    expect_request(t, { "--dump-tree", "--", "-a.zen" }, driver.Request_Compile { path = "-a.zen", is_tree_dumped = true })

    // a lone `-` is a file
    expect_request(t, { "-" }, driver.Request_Compile { path = "-" })
}

// Expects `arguments` to ask for exactly `expected`, with no usage error
@(private="file")
expect_request :: proc(t: ^testing.T, arguments: []string, expected: driver.Request, loc := #caller_location) {
    request, error := driver.read_arguments(arguments)

    testing.expect_value(t, request, expected, loc)
    testing.expect_value(t, error, nil, loc)
}
