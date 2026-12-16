package zen0

import "core:fmt"
import "core:os"

main :: proc() {
    if len(os.args) < 2 {
        fmt.eprintln("usage: zen <file.zen>")
        os.exit(1)
    }

    fmt.println("zen: would compile", os.args[1])
}
