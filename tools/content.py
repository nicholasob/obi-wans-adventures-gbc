"""Fill in the game's content from the original ROM.

Texts, music, animation frames, level data, sound scripts and most colors are not in src/. Their files hold the labels,
the structure and the comments. In place of each value stands a ? or a from_rom line. tools/extract.py writes the complete
files to build/content, where the build finds them first. They are game data: keep them private, like the ROM.

    from_rom 3c:6d71        where the next values are in the ROM. A SECTION with a fixed address says it too
    db ?, ?*5               one value, then five more. Works for the macros in OPERANDS
    from_rom waypoint, 31   31 lines of this macro
    from_rom tiles, 370     370 numbers of background tiles
    from_rom text, 2        two strings. Without a number: all up to the 0 that ends a script
    from_rom ascii, 1       a string without the special letters of the text engine
    from_rom cell_animation the four frames of an animated part of a map
    from_rom sprite_animation, 8    the frame table of a sprite, 8 frames and their colors
    from_rom track          a piece of music
"""
import hashlib
import math
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "src"
OUT = ROOT / "build" / "content"
MARKED = re.compile(r"^\s*from_rom\b|^[^;\"]*\?", re.M)
CODE = re.compile(r'(?:[^;"]|"(?:\\.|[^"\\])*")*')
LABEL = re.compile(r"^([A-Za-z_]\w*):{1,2}")
SECTION = re.compile(r'^SECTION "[^"]*", ROMX\[\$([0-9a-f]{4})\], BANK\[\$([0-9a-f]{2})\]')
# How each macro stores its operands: b and w are a byte and a word, W a big-endian word, a number means that many bytes
# that the macro writes itself or that hold a label. A digit after the letter gives the operand, otherwise they are in order.
OPERANDS = {
    "waypoint": "b w w b", "spawn_entry": "b w w b b b", "anim_entry": "b b w", "room_entry": "b w w b",
    "room_desc": "w 3 3 w 3 3 3 b 3 b 3 3", "farptr": "3",
    "inst_end": "1", "inst_note_off": "1", "inst_vibrato": "1 W b", "inst_sawtooth": "1 W W b", "inst_wait": "3 W",
    "inst_wait_random": "3 W", "inst_loop": "1 b 2", "inst_pitch": "1 b b", "inst_add_pitch": "1 b b b",
    "inst_volume": "1 b", "inst_volume_now": "1 b", "inst_random_pitch": "1 b b b b", "inst_note_on": "1 b",
    "inst_channel": "1 b", "inst_noise": "1 b", "inst_fade_out": "1 W", "inst_fade_in": "1 W", "inst_envelope": "1 b",
    "inst_jump_if_note": "1 b 2", "inst_pulse_sweep": "1 b b W", "inst_change_pulse_sweep": "1 b b W", "inst_pulse_width": "1 b",
}
PLAIN = {"db": "b", "dw": "w", "bigdw": "W"}
PITCHES = ["C_", "C#", "D_", "D#", "E_", "F_", "F#", "G_", "G#", "A_", "A#", "B_"]
DRUMS = {0x3D: "DRUM_FADE", 0x3E: "DRUM_TAP", 0x3F: "DRUM_BURST"}
BEAT = 24


class ContentError(Exception):
    pass


class Reader:
    def __init__(self, rom, place):
        self.rom, self.at = rom, place

    def take(self, kind):
        size = 1 if kind == "b" else 2
        raw = self.rom[self.at:self.at + size]
        self.at += size
        return int.from_bytes(raw, "big" if kind == "W" else "little")


def signed(byte):
    return (byte + 128) % 256 - 128


def number(value, kind):
    return f"${value:0{2 if kind == 'b' else 4}x}"


def address(bank, pointer):
    return pointer if pointer < 0x4000 else bank * 0x4000 + pointer - 0x4000


def charmap(path=SRC / "text.inc"):
    """Return {code: text inside a string} and {code: constant} of the text engine."""
    text = path.read_text(encoding="utf-8")
    letters = {c: chr(c) for c in range(0x20, 0x7F)}
    letters.update({ord(c): "\\" + c for c in '"{}\\'})
    letters.update({int(m[2], 16): m[1] for m in re.finditer(r'(?m)^CHARMAP "(.)", \$([0-9a-f]+)', text)})
    names = {int(m[2], 16): m[1] for m in re.finditer(r"(?m)^DEF ((?:GLYPH|PASS)_\w+) EQU \$([0-9a-f]+)", text)}
    return letters, names


def strings(r, count, letters, names):
    """COUNT strings that end with 0, or all strings of a script with its final 0."""
    while count is None or count:
        parts, text = [], ""
        while (code := r.take("b")):
            if code in names:
                parts, text = parts + ([f'"{text}"'] if text else []) + [names[code]], ""
            elif code in letters:
                text += letters[code]
            else:
                raise ContentError(f"no letter for ${code:02x}")
        if text:
            parts.append(f'"{text}"')
        yield "\tdb " + ", ".join(parts + ["0"])
        if count is None and not parts:
            return
        count = count and count - 1


def tiles(r, count, pool):
    found = []
    for _ in range(count):
        high, low = r.take("b"), r.take("b")
        found.append(str(((low & 15) - pool) * 1024 + ((high << 8 | low & 0xF0) - 0x4000) // 16))
    for i in range(0, count, 16):
        yield "\ttiles " + ", ".join(found[i:i + 16])


def cell_animation(r):
    names = [f".frame{i}" for i in range(4)]
    yield "\tdw " + ", ".join(names)
    r.at += 8
    for name in names:
        count = r.take("b")
        yield name + ":"
        yield f"\tdb {count}"
        for _ in range(count):
            yield f"\tanim_entry {r.take('b')}, {r.take('b')}, {r.take('w')}"


def sprite_animation(r, count):
    """Frame pointers, then the frames in order. The scanline colors of a frame lie before it and are read backwards."""
    bank = r.at // 0x4000
    starts = [address(bank, r.take("w")) for _ in range(count)]
    for i in range(0, count, 8):
        yield "\tdw " + ", ".join(f".frame{n}" for n in range(i, min(i + 8, count)))
    for n, start in enumerate(starts):
        if start > r.at:
            lines, top = r.rom[start - 2], signed(r.rom[start - 1])
            if start - 2 - lines != r.at:
                raise ContentError(f"unexpected bytes before frame {n}")
            yield "\traster_span " + ", ".join([str(top), *(number(r.take("b"), "b") for _ in range(lines))])
            r.at = start
        if start != r.at:
            raise ContentError(f"frame {n} is not in order")
        pieces = r.take("b")
        yield f".frame{n}:"
        yield f"\tsprite_frame {pieces}"
        for _ in range(pieces):
            y, x, low, high = (r.take("b") for _ in range(4))
            tile = (low & 15) * 1024 + ((high << 8 | low & 0xF0) - 0x4000) // 16
            yield f"\tsprite_piece {signed((y + 0x30) % 256)}, {signed((x + 0x2C) % 256)}, {tile}"


def pitch(note, drums):
    return DRUMS[note] if drums and note in DRUMS else f"{PITCHES[note % 12]}{note // 12 - 1}"


def track(r):
    """See src/music/macros.inc. The header gives the order list of each lane and the patterns."""
    lanes = [r.take("b") for _ in range(4)]
    drums = lanes[3]
    yield "\tdb " + ", ".join([*map(str, lanes[:3]), "DRUM_KIT" if drums == 2 else str(drums)]) + " ; instrument of each lane"
    table = [r.take("b") for _ in range(128)]
    used = max((i for i, x in enumerate(table) if x), default=0) + 1
    yield "\tinstrument_map " + ", ".join(map(str, table[:used]))
    header = r.at
    yield ".header:"
    lane_table, pattern_table, tempo = (r.take("W") for _ in range(3))
    yield "\tbigdw .lanes - .header, .patterns - .header"
    yield f"\tbigdw {tempo} ; beats per minute"
    if header + lane_table != r.at:
        raise ContentError("the lane table does not follow the header")
    orders = [r.take("W") for _ in range(4)]
    yield ".lanes:"
    yield "\tbigdw " + ", ".join(f".lane{i} - .header" if x else "0" for i, x in enumerate(orders))
    played = {}
    for lane, start in enumerate(orders):
        if not start:
            continue
        start += header
        records, at = [], start
        while True:
            delay, pattern = int.from_bytes(r.rom[at:at + 2], "big"), r.rom[at + 2]
            records.append((at, delay, pattern))
            if pattern >= 0xFE:
                break
            played[pattern] = lane
            at += 3
        if start != r.at:
            raise ContentError("the order lists do not follow each other")
        r.at = at + 3
        back, after = r.take("W"), r.take("W")
        loops = records[-1][2] == 0xFE
        target = f".lane{lane}" + ("Loop" if back else "")
        yield f".lane{lane}:"
        for i, (at, delay, pattern) in enumerate(records):
            if loops and back and at == start + back:
                yield target + ":"
            if i == 0 and delay:
                yield f"\trest {delay}"
            if pattern < 0xFE:
                yield f"\tplay {pattern}, {records[i + 1][1]}"
        yield f"\tloop {target}, .lane{lane}, {after}" if loops else "\tlane_stop"
    if header + pattern_table != r.at:
        raise ContentError("the pattern table does not follow the order lists")
    first = r.take("W")
    patterns = [first] + [r.take("W") for _ in range((header + first - r.at) // 2)]
    yield ".patterns:"
    yield "\tbigdw " + ", ".join(f".pattern{i} - .header" for i in range(len(patterns)))
    for i, start in enumerate(patterns):
        if header + start != r.at:
            raise ContentError(f"pattern {i} is not in order")
        yield ""
        yield f"; Lane {played[i]}." if i in played else "; No order list plays it."
        yield f".pattern{i}:"
        events = []
        while True:
            level = r.take("b")
            delay = (level & 15) << 8 | r.take("b")
            note = r.take("b")
            if note == 0xFF:
                events.append((delay, None))
                break
            length = r.take("b")
            if length & 0x80:
                length = (length & 0x7F) << 8 | r.take("b")
            events.append((delay, (pitch(note, drums == 2 and played.get(i) == 3), length, level >> 4)))
        time, bar = 0, 0
        if events[0][0]:
            yield f"\trest {events[0][0]}"
        for (delay, event), (later, _) in zip(events, events[1:]):
            time += delay
            if time // (4 * BEAT) > bar:
                bar = time // (4 * BEAT)
                yield f"\t; beat {bar * 4 + 1}"
            yield f"\tnote {event[0]}, {event[1]}, {event[2]}, {later}"
        yield "\tpattern_end"


def operands(name, text, r):
    """Fill every ? of one line and step over its other bytes."""
    given = [x.strip() for x in text.split(",")] if text.strip() else []
    out = []
    if name in PLAIN:
        for x in given:
            m = re.fullmatch(r"\?(?:\*(\d+))?", x)
            if m:
                out += [number(r.take(PLAIN[name]), PLAIN[name]) for _ in range(int(m[1] or 1))]
            else:
                if '"' in x and x != '" "':
                    raise ContentError("a string of unknown size")
                r.at += 1 if name == "db" else 2
                out.append(x)
        return out
    if name == "ds" and re.fullmatch(r"\d+(?: \* \d+)?", given[0]):
        r.at += math.prod(map(int, given[0].split(" * ")))
        return given
    if name not in OPERANDS:
        raise ContentError(f"cannot read {name} from the ROM")
    left = list(given)
    for part in OPERANDS[name].split():
        if part.isdigit():
            r.at += int(part)
            if name == "room_desc":
                out.append(left.pop(0))
            continue
        x = left.pop(0)
        value = r.take(part)
        out.append(number(value, part) if x == "?" else x)
    return out + left


def block(name, count, r, tables):
    if name == "text":
        return strings(r, count, *tables["letters"])
    if name == "ascii":
        return strings(r, count, {c: chr(c) for c in range(0x20, 0x7F)}, {})
    if name == "tiles":
        return tiles(r, count, tables["pool"])
    if name == "cell_animation":
        return cell_animation(r)
    if name == "sprite_animation":
        return sprite_animation(r, count)
    if name == "track":
        return track(r)
    if name in OPERANDS:
        marks = ", ".join("?" for part in OPERANDS[name].split() if not part.isdigit())
        return (f"\t{name} " + ", ".join(operands(name, marks, r)) for _ in range(count))
    raise ContentError(f"unknown format {name}")


def fill(text, rom, tables):
    """Return the complete text of a file and the global labels that got values from the ROM."""
    out, filled, label, r = [], set(), None, None
    for n, line in enumerate(text.splitlines(), 1):
        try:
            if m := SECTION.match(line):
                r = Reader(rom, address(int(m[2], 16), int(m[1], 16)))
            if m := LABEL.match(line):
                label = m[1]
            code = CODE.match(line)[0]
            m = re.match(r"\s*from_rom\s+(.*?)\s*$", code)
            if m:
                if place := re.fullmatch(r"([0-9a-f]{2}):([0-9a-f]{4})", m[1]):
                    r = Reader(rom, address(int(place[1], 16), int(place[2], 16)))
                    continue
                name, _, count = m[1].partition(",")
                if r is None:
                    raise ContentError("where is this in the ROM?")
                out += block(name.strip(), int(count) if count.strip() else None, r, tables)
                filled.add(label)
                continue
            m = re.match(r"(\s*(?:\.\w+:)?\s+)(\w+)\b\s*(.*?)(\s*)$", code)
            if "?" in code and m and '"' not in code:
                if r is None:
                    raise ContentError("where is this in the ROM?")
                line = m[1] + m[2] + " " + ", ".join(operands(m[2], m[3], r)) + line[len(code.rstrip()):]
                filled.add(label)
            elif m and r is not None:
                # Step over a line without a ? where its size is plain. Otherwise the next values need their own place.
                try:
                    operands(m[2], m[3], r)
                except (ContentError, IndexError):
                    r = None
            out.append(line)
        except (ContentError, IndexError, ValueError, TypeError) as error:
            raise ContentError(f"line {n}: {error}") from None
    return "\n".join(out) + "\n", filled


def templates(src=SRC):
    """{path below src: text} of the files that need the ROM."""
    found = {}
    for path in sorted(pathlib.Path(src).rglob("*.asm")):
        text = path.read_text(encoding="utf-8")
        if MARKED.search(text):
            found[path.relative_to(src).as_posix()] = text
    return found


def complete(rom, src=SRC):
    """Yield (path, complete text, labels with values from the ROM)."""
    src = pathlib.Path(src)
    bank = re.search(r'(?m)^SECTION "[^"]*", ROMX\[\$4000\], BANK\[\$([0-9a-f]{2})\]\n(?:;.*\n|\s*\n)*BgTilePool:',
                     (src / "tiles.asm").read_text(encoding="utf-8"))
    tables = {"letters": charmap(src / "text.inc"), "pool": int(bank[1], 16)}
    for rel, text in templates(src).items():
        try:
            yield (rel, *fill(text, rom, tables))
        except ContentError as error:
            raise ContentError(f"src/{rel}, {error}") from None


def fill_tree(src, rom):
    """Complete a private copy of src/ in place. Return the labels with values from the ROM."""
    if pathlib.Path(src).resolve() == SRC:
        raise ContentError("src/ must not contain game content")
    labels = set()
    for rel, text, filled in complete(rom, src):
        (pathlib.Path(src) / rel).write_text(text, encoding="utf-8", newline="\n")
        labels |= filled
    return labels


def stamp(text):
    return "; Filled in from the ROM. Keep this file private. Source " + hashlib.sha256(text.encode()).hexdigest()[:16] + "\n"


def extract(rom, out=OUT):
    """Write the complete files. Each ends with the digest of its source, so that the build notices an old one."""
    sources = templates()
    for rel, text, _ in complete(rom):
        path = pathlib.Path(out) / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text + stamp(sources[rel]), encoding="utf-8", newline="\n")
    return len(sources)


def outdated(out=OUT):
    """The files that tools/extract.py still has to write."""
    def old(rel, text):
        path = pathlib.Path(out) / rel
        return not path.is_file() or not path.read_text(encoding="utf-8").endswith(stamp(text))
    return [rel for rel, text in templates().items() if old(rel, text)]


if __name__ == "__main__":
    sys.exit(__doc__)
