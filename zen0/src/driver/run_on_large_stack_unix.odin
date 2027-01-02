#+build linux, darwin, freebsd, openbsd, netbsd
package zen0__driver

import "core:os"
import "core:sys/posix"

// Makes `call` on a new thread with a `stack_size` stack, and returns once it's done and the thread is released (or why
// the thread couldn't start)
@(private)
run_on_new_thread :: proc(call: ^ThreadCall, stack_size: uint) -> (error: os.Error) {
    attributes: posix.pthread_attr_t

    if errno := posix.pthread_attr_init(&attributes); errno != .NONE { return os.Platform_Error(errno) }

    defer posix.pthread_attr_destroy(&attributes)

    if errno := posix.pthread_attr_setstacksize(&attributes, stack_size); errno != .NONE { return os.Platform_Error(errno) }

    thread: posix.pthread_t

    if errno := posix.pthread_create(&thread, &attributes, run_thread_call, call); errno != .NONE { return os.Platform_Error(errno) }

    posix.pthread_join(thread, nil)

    return
}

// Runs the `ThreadCall` that `call` points at, in the context it carries (the procedure the new thread starts in)
@(private="file")
run_thread_call :: proc "c" (call: rawptr) -> (thread_exit_code: rawptr) {
    thread_call := (^ThreadCall)(call)
    context = thread_call.caller_context
    thread_call.work(thread_call.data)

    return nil
}
