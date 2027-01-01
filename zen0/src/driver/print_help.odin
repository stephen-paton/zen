package zen0__driver

import "core:fmt"
import "core:io"

// Prints `HELP_TEXT` to `writer`
print_help :: proc(writer: io.Writer) {
    fmt.wprint(writer, HELP_TEXT, flush = false)
}

// The text saying what zen0 does and how it's run (printed for `--help`)
@(private="file")
HELP_TEXT :: USAGE_LINE + `

Checks a Zen source file, reporting every error it finds.

options:
  --dump-tree  print the file's tree to stdout
  --help       print this help and exit
  --version    print the version and exit
  --           treat every later argument as a file
`
