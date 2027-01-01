package zen0__driver

// More than one file to compile
UsageError_FileExtra :: struct {
    first_path: string,  // The first file given
    second_path: string, // The second file given
    more_count: int,     // How many files were given after the second
}
