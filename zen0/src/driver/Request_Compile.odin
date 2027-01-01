package zen0__driver

// A request to compile a file (neither `--help` nor `--version`)
Request_Compile :: struct {
    path: string,         // The file to compile (exactly as given, so diagnostics print it that way)
    is_tree_dumped: bool, // Whether the file's tree is printed to stdout (`--dump-tree`)
}
