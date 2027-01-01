package zen0__driver

import "core:fmt"
import "core:io"

// Prints `error` to `writer` as an error from zen0 itself, then `USAGE_LINE`
print_usage_error :: proc(writer: io.Writer, error: UsageError) {
    switch variant in error {
        case UsageError_OptionUnknown:
            fmt.wprintf(writer, "zen0: error: unknown option `%s`\n", variant.option, flush = false)
        case UsageError_FileMissing:
            fmt.wprintln(writer, "zen0: error: no file given", flush = false)
        case UsageError_FileExtra:
            if variant.more_count == 0 {
                fmt.wprintf(writer, "zen0: error: more than one file given (`%s` and `%s`)\n", variant.first_path, variant.second_path, flush = false)
            } else {
                fmt.wprintf(writer, "zen0: error: more than one file given (`%s`, `%s` and %d more)\n", variant.first_path, variant.second_path, variant.more_count, flush = false)
            }
    }

    fmt.wprintln(writer, USAGE_LINE, flush = false)
}
