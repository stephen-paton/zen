package zen0

// A file over `SOURCE_SIZE_MAX` bytes
FileError_TooLarge :: struct {
    size: i64, // The file's size in bytes
}
