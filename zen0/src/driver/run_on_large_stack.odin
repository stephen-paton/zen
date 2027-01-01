package zen0__driver

import "base:runtime"
import "core:os"

// Runs `work(data)` on a new thread with a `LARGE_STACK_SIZE` stack, in the caller's `context`, and returns once it's
// done (or why the thread couldn't start)
run_on_large_stack :: proc(work: proc(data: ^$T), data: ^T) -> (error: os.Error) {
    call := ThreadCall { work = (proc(data: rawptr))(work), data = data, caller_context = context }

    error = run_on_new_thread(&call, LARGE_STACK_SIZE)

    return
}

// A call for `run_on_new_thread` to make on the thread it starts (the work, its data, and the context to run it in)
ThreadCall :: struct {
    work: proc(data: rawptr),        // The procedure to run
    data: rawptr,                    // What to pass it
    caller_context: runtime.Context, // The `context` of the procedure that asked for the thread (a new thread has none)
}

// The size, in bytes, of the stack `run_on_large_stack` gives its work (Clang's size for the same job)
//
// It holds source nested to `parser.NESTING_DEPTH_MAX` about 8.9 times over, even in a debug build (a 1 MiB stack, the
// main thread's on Windows, holds it only about 1.1 times)
@(private="file")
LARGE_STACK_SIZE :: 8 << 20
