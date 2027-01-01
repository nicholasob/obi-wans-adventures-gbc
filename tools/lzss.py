"""Mark Nelson LZSS packer and unpacker matching Unpack/UnpackToVram in bank 00.

Parameters match the game's stream format:
  - 1024-byte circular sliding window (node 0 unused, start position 1)
  - 10-bit offset index, 5-bit match length (3..34 bytes), break-even 2
  - Token byte with bit 0 clear: copy next (token >> 1) literal bytes; 0 ends stream
  - Token byte with bit 0 set: copy (token >> 3) + 3 bytes from -1024..-1 offset

When packing multiple files, pass the same window bytearray across calls in order:
the original tool kept the sliding window contents between files. Starting from a cleared window, the order of
tools/assets.tsv (pictures, level data, other tiles) reproduces every packed stream of the ROM.
"""

WINDOW_SIZE = 1024
LOOKAHEAD = 34
FILL = 0  # a cleared window
BREAK_EVEN = 2


def unpack(data, offset=0):
    """Unpack one LZSS stream starting at data[offset]. Return (bytes, consumed)."""
    out = bytearray()
    pos = offset
    length = len(data)
    while pos < length:
        token = data[pos]
        pos += 1
        if not (token & 1):
            count = token >> 1
            if count == 0:
                return bytes(out), pos - offset
            if pos + count > length:
                raise ValueError(f"truncated literal run at {pos}")
            out.extend(data[pos:pos + count])
            pos += count
        else:
            if pos >= length:
                raise ValueError(f"truncated match token at {pos}")
            off = (((token >> 1) & 3) | 0xFC) << 8 | data[pos]
            pos += 1
            off -= 0x10000
            count = (token >> 3) + 3
            if -off > len(out):
                raise ValueError(f"match offset {off} before start of output ({len(out)})")
            for _ in range(count):
                out.append(out[off])
    raise ValueError("unterminated LZSS stream")


def pack(data, window=None):
    """Pack bytes into one LZSS stream, mutating window in place if supplied."""
    n_win = WINDOW_SIZE
    mask = n_win - 1
    root = n_win
    w = window if window is not None else bytearray([FILL]) * n_win
    if len(w) != n_win:
        raise ValueError(f"window must be {n_win} bytes, got {len(w)}")

    parent = [0] * (n_win + 1)
    smaller = [0] * (n_win + 1)
    larger = [0] * (n_win + 1)

    def contract(old_node, new_node):
        p = parent[old_node]
        parent[new_node] = p
        if larger[p] == old_node:
            larger[p] = new_node
        else:
            smaller[p] = new_node
        parent[old_node] = 0

    def replace(old_node, new_node):
        p = parent[old_node]
        if smaller[p] == old_node:
            smaller[p] = new_node
        else:
            larger[p] = new_node
        parent[new_node] = p
        smaller[new_node] = smaller[old_node]
        larger[new_node] = larger[old_node]
        parent[smaller[new_node]] = new_node
        parent[larger[new_node]] = new_node
        parent[old_node] = 0

    def delete(node):
        if not parent[node]:
            return
        if not larger[node]:
            contract(node, smaller[node])
        elif not smaller[node]:
            contract(node, larger[node])
        else:
            repl = smaller[node]
            while larger[repl]:
                repl = larger[repl]
            delete(repl)
            replace(node, repl)

    def add(node):
        if node == 0:
            return 0, 0
        test = larger[root]
        match_len = 0
        match_pos = 0
        while True:
            i = 0
            delta = 0
            while i < LOOKAHEAD:
                delta = w[(node + i) & mask] - w[(test + i) & mask]
                if delta:
                    break
                i += 1
            if i >= match_len:
                match_len = i
                match_pos = test
                if i >= LOOKAHEAD:
                    replace(test, node)
                    return match_len, match_pos
            child = larger if delta >= 0 else smaller
            if not child[test]:
                child[test] = node
                parent[node] = test
                larger[node] = 0
                smaller[node] = 0
                return match_len, match_pos
            test = child[test]

    cur = 1
    in_pos = min(LOOKAHEAD, len(data))
    lookahead = in_pos
    for i in range(lookahead):
        w[(cur + i) & mask] = data[i]
    larger[root] = cur
    parent[cur] = root

    match_len = 0
    match_pos = 0
    out = bytearray()
    literals = bytearray()

    def flush_literals():
        nonlocal literals
        while literals:
            chunk = literals[:127]
            literals = literals[127:]
            out.append(len(chunk) << 1)
            out.extend(chunk)

    while lookahead > 0:
        if match_len > lookahead:
            match_len = lookahead
        if match_len <= BREAK_EVEN:
            step = 1
            literals.append(w[cur])
        else:
            flush_literals()
            step = match_len
            rel = (match_pos - cur) & mask
            out.append(((match_len - 3) << 3) | ((rel >> 8) << 1) | 1)
            out.append(rel & 0xFF)
        for _ in range(step):
            delete((cur + LOOKAHEAD) & mask)
            if in_pos >= len(data):
                lookahead -= 1
            else:
                w[(cur + LOOKAHEAD) & mask] = data[in_pos]
                in_pos += 1
            cur = (cur + 1) & mask
            if lookahead:
                match_len, match_pos = add(cur)

    flush_literals()
    out.append(0)
    return bytes(out)


def pack_many(items, init_byte=FILL):
    """Pack a sequence of byte strings using one shared sliding window."""
    window = bytearray([init_byte]) * WINDOW_SIZE
    return [pack(item, window) for item in items]


if __name__ == "__main__":
    samples = [
        b"",
        b"A",
        b"AB",
        b"ABCDEFGH",
        b"X" * 100,
        bytes(range(256)),
        b"The quick brown fox " * 20,
        bytes((i * 37) & 0xFF for i in range(400)),
        b"\x01\x01\x01\x01\x00\x00\x00\x00" * 40,
    ]
    for idx, sample in enumerate(samples):
        packed = pack(sample)
        unpacked, consumed = unpack(packed)
        assert consumed == len(packed), f"sample {idx}: consumed {consumed} != {len(packed)}"
        assert unpacked == sample, f"sample {idx}: round-trip mismatch"

    chained = pack_many(samples)
    for idx, (sample, packed) in enumerate(zip(samples, chained)):
        unpacked, consumed = unpack(packed)
        assert consumed == len(packed), f"chained {idx}: consumed {consumed} != {len(packed)}"
        assert unpacked == sample, f"chained {idx}: round-trip mismatch"

    print(f"lzss self-test passed ({len(samples)} samples, standalone and chained)")
