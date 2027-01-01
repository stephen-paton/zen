package zen0

// A mistake in the command line (an unknown option, or too few or too many files)
UsageError :: union {
    UsageError_OptionUnknown,
    UsageError_FileMissing,
    UsageError_FileExtra,
}
