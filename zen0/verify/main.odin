package zen0__verify

import "core:os"

// Runs every step zen0 must pass, then exits with the exit code `run_verify` returns
main :: proc() {
    os.exit(run_verify(os.args[1:]))
}
