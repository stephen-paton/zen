package zen0__driver

import "core:bufio"
import "core:fmt"
import "core:io"
import "core:os"

// Runs zen0 as `arguments` (the command line after the program's name) ask, writing to `stdout` and `stderr`
//
// Returns 0 if nothing was wrong, 1 if the file has errors or can't be read, or the output can't be written, and 2 if
// the usage is wrong
run_zen0 :: proc(arguments: []string, stdout: io.Writer, stderr: io.Writer) -> (exit_code: int) {
    stdout_buffer: bufio.Writer
    bufio.writer_init(&stdout_buffer, stdout)
    defer bufio.writer_destroy(&stdout_buffer)

    stderr_buffer: bufio.Writer
    bufio.writer_init(&stderr_buffer, stderr)
    defer bufio.writer_destroy(&stderr_buffer)

    exit_code = act_on_arguments(arguments, bufio.writer_to_writer(&stdout_buffer), bufio.writer_to_writer(&stderr_buffer))

    // a write that failed fails the run, unless it already failed for another reason
    if bufio.writer_flush(&stdout_buffer) != nil {
        fmt.wprintln(bufio.writer_to_writer(&stderr_buffer), "zen0: error: can't write to stdout", flush = false)

        if exit_code == 0 { exit_code = 1 }
    }

    if bufio.writer_flush(&stderr_buffer) != nil && exit_code == 0 { exit_code = 1 }

    return
}

// Does what `arguments` ask, writing to `stdout` and `stderr`, and returns the exit code `run_zen0` describes (for
// everything but whether the output could be written)
@(private="file")
act_on_arguments :: proc(arguments: []string, stdout: io.Writer, stderr: io.Writer) -> (exit_code: int) {
    request, usage_error := read_arguments(arguments)

    if usage_error != nil {
        print_usage_error(stderr, usage_error)

        return 2
    }

    compile: Request_Compile

    switch variant in request {
        case Request_Help:
            print_help(stdout)

            return 0
        case Request_Version:
            print_version(stdout)

            return 0
        case Request_Compile:
            compile = variant
    }

    src, file_error := read_source_file(compile.path)

    if file_error != nil {
        print_file_error(stderr, compile.path, file_error)

        return 1
    }

    defer delete(src)

    line_starts := find_line_starts(src)
    defer delete(line_starts)

    if invalid_pos, is_invalid := try_find_first_invalid_utf8_sequence(src).?; is_invalid {
        print_invalid_utf8_error(stderr, SourceFile { path = compile.path, src = src, line_starts = line_starts[:] }, int(invalid_pos))

        return 1
    }

    job := FrontEndJob { src = src }

    if thread_error := run_on_large_stack(run_front_end_job, &job); thread_error != nil {
        fmt.wprintf(stderr, "zen0: error: can't start the compiler's thread (%s)\n", os.error_string(thread_error), flush = false)

        return 1
    }

    defer delete_front_end_output(&job.output)

    source_file := SourceFile { path = compile.path, src = src, token_list = job.output.token_list[:], line_starts = line_starts[:] }

    // the whole dump goes out before the first diagnostic, whichever stream is flushed first
    if compile.is_tree_dumped {
        dump_tree(stdout, source_file, job.output.tree)
        io.flush(stdout)
    }

    for diagnostic in job.output.diagnostics { print_diagnostic(stderr, source_file, diagnostic) }

    exit_code = len(job.output.diagnostics) > 0 ? 1 : 0

    return
}

// A run of the front end handed to the large-stack thread (its input, and where its output goes)
@(private="file")
FrontEndJob :: struct {
    src: string,            // The source to run the front end over
    output: FrontEndOutput, // What the front end produced from `src` (filled in by `run_front_end_job`)
}

// Runs the front end over `job.src`, putting what it produces in `job.output`
@(private="file")
run_front_end_job :: proc(job: ^FrontEndJob) {
    job.output = run_front_end(job.src)
}
