package zen0

// What the command line asks zen0 to do (print the help, print the version, or compile a file)
Request :: union {
    Request_Help,
    Request_Version,
    Request_Compile,
}
