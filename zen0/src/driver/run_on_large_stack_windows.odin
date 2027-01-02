#+build windows
package zen0__driver

import "core:os"
import win "core:sys/windows"

// Makes `call` on a new thread with a `stack_size` stack, and returns once it's done and the thread is released (or why
// the thread couldn't start)
@(private)
run_on_new_thread :: proc(call: ^ThreadCall, stack_size: uint) -> (error: os.Error) {
    handle := win.CreateThread(nil, win.SIZE_T(stack_size), run_thread_call, call, win.STACK_SIZE_PARAM_IS_A_RESERVATION, nil)

    if handle == nil { return os.Platform_Error(win.GetLastError()) }

    win.WaitForSingleObject(handle, win.INFINITE)
    win.CloseHandle(handle)

    return
}

// Runs the `ThreadCall` that `call` points at, in the context it carries (the procedure the new thread starts in)
@(private="file")
run_thread_call :: proc "system" (call: rawptr) -> (thread_exit_code: win.DWORD) {
    thread_call := (^ThreadCall)(call)
    context = thread_call.caller_context
    thread_call.work(thread_call.data)

    return 0
}
