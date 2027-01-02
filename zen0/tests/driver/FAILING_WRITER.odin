package zen0__tests__driver

import "core:io"

// A writer whose every write fails (with `.Unknown`)
FAILING_WRITER :: io.Writer { procedure = fail_every_write }

// Fails each write to `FAILING_WRITER` with `.Unknown`, as a stream that offers only writing
@(private="file")
fail_every_write :: proc(data: rawptr, mode: io.Stream_Mode, p: []byte, offset: i64, whence: io.Seek_From) -> (n: i64, err: io.Error) {
    #partial switch mode {
        case .Write:
            err = .Unknown
        case .Query:
            n, err = io.query_utility({ .Write, .Query })
        case:
            err = .Unsupported
    }

    return
}
