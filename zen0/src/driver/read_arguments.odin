package zen0__driver

// Reads what `arguments` (the command line after the program's name) ask zen0 to do, or the first usage error in them
// if they ask to compile a file
read_arguments :: proc(arguments: []string) -> (request: Request, error: UsageError) {
    compile: Request_Compile
    is_path_given := false
    is_help_asked := false
    is_version_asked := false
    are_options_ended := false

    for argument in arguments {
        if !are_options_ended && argument == "--" {
            are_options_ended = true
        } else if !are_options_ended && len(argument) > 1 && argument[0] == '-' {
            switch argument {
                case "--dump-tree":
                    compile.is_tree_dumped = true
                case "--help":
                    is_help_asked = true
                case "--version":
                    is_version_asked = true
                case:
                    if error == nil { error = UsageError_OptionUnknown { option = argument } }
            }
        } else if !is_path_given {
            compile.path = argument
            is_path_given = true
        } else if error == nil {
            error = UsageError_FileExtra { first_path = compile.path, second_path = argument }
        } else if extra, is_extra := &error.(UsageError_FileExtra); is_extra {
            extra.more_count += 1
        }
    }

    if is_help_asked {
        request, error = Request_Help {}, nil
    } else if is_version_asked {
        request, error = Request_Version {}, nil
    } else if error == nil && !is_path_given {
        error = UsageError_FileMissing {}
    } else if error == nil {
        request = compile
    }

    return
}
