package zen0__tests

import "core:testing"

import zen0 "../src"

@(test)
test_read_arguments_errors :: proc(t: ^testing.T) {
    // an unknown option
    expect_usage_error(t, { "--x", "a.zen" }, zen0.UsageError_OptionUnknown { option = "--x" })
    expect_usage_error(t, { "a.zen", "-x" }, zen0.UsageError_OptionUnknown { option = "-x" })

    // no file
    expect_usage_error(t, {}, zen0.UsageError_FileMissing {})
    expect_usage_error(t, { "--dump-tree" }, zen0.UsageError_FileMissing {})
    expect_usage_error(t, { "--" }, zen0.UsageError_FileMissing {})

    // more than one file, naming the first two
    expect_usage_error(t, { "a.zen", "b.zen" }, zen0.UsageError_FileExtra { first_path = "a.zen", second_path = "b.zen" })
    expect_usage_error(t, { "a.zen", "b.zen", "c.zen" }, zen0.UsageError_FileExtra { first_path = "a.zen", second_path = "b.zen", more_count = 1 })

    // the first error in the arguments, whichever kind it is
    expect_usage_error(t, { "a.zen", "b.zen", "--x" }, zen0.UsageError_FileExtra { first_path = "a.zen", second_path = "b.zen" })
    expect_usage_error(t, { "--x", "a.zen", "b.zen" }, zen0.UsageError_OptionUnknown { option = "--x" })
}

// Expects `arguments` to have exactly the usage error `expected`, with no request
@(private="file")
expect_usage_error :: proc(t: ^testing.T, arguments: []string, expected: zen0.UsageError, loc := #caller_location) {
    request, error := zen0.read_arguments(arguments)

    testing.expect_value(t, request, nil, loc)
    testing.expect_value(t, error, expected, loc)
}
