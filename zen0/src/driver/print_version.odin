package zen0__driver

import "core:fmt"
import "core:io"

// Prints `ZEN0_VERSION` to `writer` as zen0's version line (with `ZEN0_COMMIT` as build metadata, if it's set)
print_version :: proc(writer: io.Writer) {
    if ZEN0_COMMIT == "" {
        fmt.wprintf(writer, "zen0 %s\n", ZEN0_VERSION, flush = false)
    } else {
        fmt.wprintf(writer, "zen0 %s+%s\n", ZEN0_VERSION, ZEN0_COMMIT, flush = false)
    }
}

// The version of zen0 (in SemVer form)
@(private="file")
ZEN0_VERSION :: "0.1.0"

// The commit zen0 was built from (empty unless set with `-define:ZEN0_COMMIT=<hash>`)
@(private="file")
ZEN0_COMMIT :: #config(ZEN0_COMMIT, "")
