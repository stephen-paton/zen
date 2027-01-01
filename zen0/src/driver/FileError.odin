package zen0__driver

// A problem with the file to compile (it's a directory, it's over `SOURCE_SIZE_MAX` bytes, or it can't be read)
FileError :: union {
    FileError_Directory,
    FileError_TooLarge,
    FileError_Unreadable,
}
