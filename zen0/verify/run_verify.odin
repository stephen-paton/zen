package zen0__verify

import "core:fmt"
import "core:os"
import "core:strings"

// Runs each of `STEPS` in turn from the `zen0` folder (printing its command first), stopping at the first that fails
//
// Returns 0 if every step passed, 1 if one failed or couldn't run (or `build` couldn't be made), and 2 if the usage is
// wrong (any `arguments` at all)
run_verify :: proc(arguments: []string) -> (exit_code: int) {
    defer free_all(context.temp_allocator)

    if len(arguments) > 0 {
        fmt.eprintfln("verify: error: unexpected argument `%s`", arguments[0])
        fmt.eprintln(USAGE_LINE)

        exit_code = 2

        return
    }

    zen0_directory := os.dir(strings.trim_right(#directory, "/"))
    build_directory := strings.concatenate({ zen0_directory, "/build" }, context.temp_allocator)

    if error := os.make_directory(build_directory); error != nil && !(error == .Exist && os.is_dir(build_directory)) {
        fmt.eprintfln("verify: error: can't make `build` (%s)", os.error_string(error))

        exit_code = 1

        return
    }

    for step in STEPS {
        command := strings.join(step, " ", context.temp_allocator)

        fmt.printfln("verify: %s", command)

        step_exit_code, error := run_command(step, zen0_directory)

        if error != nil {
            fmt.eprintfln("verify: error: can't run step (%s): %s", os.error_string(error), command)

            exit_code = 1

            return
        }

        if step_exit_code != 0 {
            fmt.eprintfln("verify: error: step failed (exit code %d): %s", step_exit_code, command)

            exit_code = 1

            return
        }
    }

    fmt.println("verify: every step passed")

    return
}

// The line saying how verify is run (it follows the usage error)
@(private="file")
USAGE_LINE :: "usage: odin run verify"

// The steps zen0 must pass, in the order `run_verify` runs them (each a command, with the program first)
@(private="file")
STEPS :: [][]string {
    { "odin", "check", "verify", "-vet" },
    { "odin", "check", "src", "-vet" },
    { "odin", "check", "src", "-vet", "-target:linux_amd64" },
    { "odin", "check", "src", "-vet", "-target:darwin_arm64" },
    { "odin", "check", "src", "-vet", "-target:freebsd_amd64" },
    { "odin", "check", "src", "-vet", "-target:openbsd_amd64" },
    { "odin", "check", "src", "-vet", "-target:netbsd_amd64" },
    { "odin", "test", "tests", "-all-packages", "-vet", FAIL_ON_BAD_MEMORY_FLAG, "-define:ODIN_TEST_RANDOM_SEED=1", OUT_FLAG },
    { "odin", "test", "tests", "-all-packages", "-vet", FAIL_ON_BAD_MEMORY_FLAG, "-define:ODIN_TEST_RANDOM_SEED=7", OUT_FLAG },
    { "odin", "test", "tests", "-all-packages", "-vet", FAIL_ON_BAD_MEMORY_FLAG, "-define:ODIN_TEST_RANDOM_SEED=1", "-debug", OUT_FLAG },
}

// Runs `command` from `directory`, sharing this program's output, and returns its exit code (or why it couldn't run)
@(private="file")
run_command :: proc(command: []string, directory: string) -> (exit_code: int, error: os.Error) {
    process := os.process_start({ command = command, working_dir = directory, stdout = os.stdout, stderr = os.stderr }) or_return
    state := os.process_wait(process) or_return

    exit_code = state.exit_code

    return
}

// The `-define` flag that makes the test runner fail any test that leaks memory or frees it badly
@(private="file")
FAIL_ON_BAD_MEMORY_FLAG :: "-define:ODIN_TEST_FAIL_ON_BAD_MEMORY=true"

// The `-out` flag that puts each test build's executable in `build` (which git ignores)
@(private="file")
OUT_FLAG :: "-out:build/tests.exe" when ODIN_OS == .Windows else "-out:build/tests"
