package zen0

import "core:fmt"
import "core:os"

// Runs the compiler on the file named by the first argument (for now, it only says it would)
main :: proc() {
    if len(os.args) < 2 {
        fmt.eprintln("usage: zen <file.zen>")
        os.exit(1)
    }

    fmt.println("zen: would compile", os.args[1])
}
