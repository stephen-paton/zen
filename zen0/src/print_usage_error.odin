package zen0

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
            fmt.wprintf(writer, "zen0: error: more than one file given (`%s`)\n", variant.path, flush = false)
    }

    fmt.wprintln(writer, USAGE_LINE, flush = false)
}
