package zen0__driver

import "core:os"

// A file that can't be read (or whose size can't be found)
FileError_Unreadable :: struct {
    error: os.Error, // What the operating system reported
}
