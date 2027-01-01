package zen0

import "core:os"

// Runs zen0 as the command line asks, then exits with the exit code `run_zen0` returns
main :: proc() {
    os.exit(run_zen0(os.args[1:], os.to_writer(os.stdout), os.to_writer(os.stderr)))
}
