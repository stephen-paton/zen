package zen0__driver

import "base:intrinsics"
import "core:simd"
import "core:unicode/utf8"

import "../shared"

// Returns where the first invalid UTF-8 sequence in `src` starts (or `nil` if there is none)
try_find_first_invalid_utf8_sequence :: proc(src: string) -> (pos: Maybe(shared.ByteOffset)) {
    scan_pos := 0

    for scan_pos < len(src) {
        for scan_pos + ASCII_CHUNK_SIZE <= len(src) && is_ascii_chunk_at(src, scan_pos) { scan_pos += ASCII_CHUNK_SIZE }

        if scan_pos == len(src) { break }

        if src[scan_pos] < utf8.RUNE_SELF {
            scan_pos += 1

            continue
        }

        size, is_valid := try_get_valid_sequence_size(src, scan_pos).?

        if !is_valid {
            pos = shared.ByteOffset(scan_pos)

            return
        }

        scan_pos += size
    }

    return
}

// How many bytes are tested for ASCII in one step
//
// 32 measured fastest overall (16 is slower on ASCII text, and 64 on mixed text)
@(private="file")
ASCII_CHUNK_SIZE :: 32

// `ASCII_CHUNK_SIZE` bytes held as one vector, to be tested for ASCII in one step
@(private="file")
ASCIIChunk :: #simd[ASCII_CHUNK_SIZE]u8

// Returns whether the `ASCII_CHUNK_SIZE` bytes of `src` from `start` are all ASCII
//
// `start + ASCII_CHUNK_SIZE` must be at most `len(src)`
@(private="file")
is_ascii_chunk_at :: proc(src: string, start: int) -> (is: bool) {
    assert(start + ASCII_CHUNK_SIZE <= len(src), "chunk goes past the end of src")

    chunk := intrinsics.unaligned_load((^ASCIIChunk)(rawptr(uintptr(raw_data(src)) + uintptr(start))))

    is = simd.reduce_or(simd.bit_and(chunk, ASCIIChunk(utf8.RUNE_SELF))) == 0

    return
}

// Returns the size of the multi-byte UTF-8 sequence at `start` in `src` (or `nil` if it isn't valid)
//
// `src[start]` must not be ASCII
@(private="file")
try_get_valid_sequence_size :: proc(src: string, start: int) -> (size: Maybe(int)) {
    assert(src[start] >= utf8.RUNE_SELF, "src[start] is ASCII")

    rule := LEAD_BYTE_RULES[src[start]]
    sequence_size := int(rule.size)

    if sequence_size == 0 || start + sequence_size > len(src) { return }

    if second := src[start + 1]; second < rule.second_min || second > rule.second_max { return }

    if sequence_size > 2 {
        if third := src[start + 2]; third < CONTINUATION_BYTE_MIN || third > CONTINUATION_BYTE_MAX { return }
    }

    if sequence_size > 3 {
        if fourth := src[start + 3]; fourth < CONTINUATION_BYTE_MIN || fourth > CONTINUATION_BYTE_MAX { return }
    }

    size = sequence_size

    return
}

// What each byte allows when it starts a multi-byte UTF-8 sequence
@(private="file", rodata)
LEAD_BYTE_RULES := [256]LeadByteRule {
    0xc2..=0xdf = { size = 2, second_min = CONTINUATION_BYTE_MIN, second_max = CONTINUATION_BYTE_MAX },
    0xe0        = { size = 3, second_min = 0xa0, second_max = CONTINUATION_BYTE_MAX },
    0xe1..=0xec = { size = 3, second_min = CONTINUATION_BYTE_MIN, second_max = CONTINUATION_BYTE_MAX },
    0xed        = { size = 3, second_min = CONTINUATION_BYTE_MIN, second_max = 0x9f },
    0xee..=0xef = { size = 3, second_min = CONTINUATION_BYTE_MIN, second_max = CONTINUATION_BYTE_MAX },
    0xf0        = { size = 4, second_min = 0x90, second_max = CONTINUATION_BYTE_MAX },
    0xf1..=0xf3 = { size = 4, second_min = CONTINUATION_BYTE_MIN, second_max = CONTINUATION_BYTE_MAX },
    0xf4        = { size = 4, second_min = CONTINUATION_BYTE_MIN, second_max = 0x8f },
}

// What a byte allows when it starts a multi-byte UTF-8 sequence
@(private="file")
LeadByteRule :: struct {
    size: u8,       // How many bytes the sequence takes (0 if the byte can't start one)
    second_min: u8, // The lowest the second byte may be
    second_max: u8, // The highest the second byte may be
}

// The lowest a byte after the first of a multi-byte UTF-8 sequence can be
@(private="file")
CONTINUATION_BYTE_MIN :: 0x80

// The highest a byte after the first of a multi-byte UTF-8 sequence can be
@(private="file")
CONTINUATION_BYTE_MAX :: 0xbf
