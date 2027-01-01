package zen0__driver

import "../shared"

// Frees everything `output` owns
delete_front_end_output :: proc(output: ^FrontEndOutput) {
    delete(output.token_list)
    shared.delete_tree(&output.tree)
    delete(output.diagnostics)
}
