package zen0__tests__driver

import "core:testing"
import "core:unicode/utf8"

import "../../src/driver"
import "../../src/shared"

@(test)
test_try_find_first_invalid_utf8_sequence :: proc(t: ^testing.T) {
    following_bytes := [?]u8 { 0x80, 0xbf, 0x7f, 0xc0 }

    // every lead byte and second byte, with each kind of following byte, at every length from 1 to 4
    for lead in 0..<256 {
        for second in 0..<256 {
            for following in following_bytes {
                bytes := [4]u8 { u8(lead), u8(second), following, following }

                for length in 1..=4 {
                    src := string(bytes[:length])

                    testing.expect_value(t, driver.try_find_first_invalid_utf8_sequence(src), try_find_first_invalid_utf8_sequence_by_decoding(src))
                }
            }
        }
    }
}

// Returns where the first invalid UTF-8 sequence in `src` starts, found with Odin's decoder (or `nil` if there is none)
@(private="file")
try_find_first_invalid_utf8_sequence_by_decoding :: proc(src: string) -> (pos: Maybe(shared.ByteOffset)) {
    for char_pos := 0; char_pos < len(src); {
        char, char_size := utf8.decode_rune_in_string(src[char_pos:])

        if char == utf8.RUNE_ERROR && char_size == 1 {
            pos = shared.ByteOffset(char_pos)

            return
        }

        char_pos += char_size
    }

    return
}
