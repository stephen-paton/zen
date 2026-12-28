package zen0__shared

// Returns how `category` reads in a message
expected_category_description :: proc(category: ExpectedCategory) -> (description: string) {
    switch category {
        case ._Expression:
            description = "an expression"
        case ._Declaration:
            description = "a declaration"
        case ._Item:
            description = "an item"
        case ._Name:
            description = "a name"
        case ._Type:
            description = "a type"
        case ._Parameter:
            description = "a parameter"
    }

    return
}
