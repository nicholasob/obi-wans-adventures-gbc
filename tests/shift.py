"""Prove that the source does not depend on where things lie: move code and data, play both ROMs, compare.

python tests/shift.py                      play level 0 in the original and in a ROM with a new layout
python tests/shift.py --runs all           all runs, two emulators at a time: levels 0 to 8, "death" (to game over) and "menus"
python tests/shift.py --static             no emulator, only build and compare bytes
python tests/shift.py --seed 2 --banks     another layout, and new numbers for the switchable code banks
python tests/shift.py --plant              hide two pointers first. Succeeds if both comparisons notice
python tests/shift.py --frames 2000        stop earlier. Just behind the first difference the log shows its cause

Each bank is cut into chunks that the CPU cannot leave by falling through or by jr. The linker places them in a new order. No
instruction is added, so both games take the same time and must agree frame by frame. Compared are
  bytes    values that equal an old address and did not change. Most are numbers, so read the list. An address split into two 8-bit
           numbers is not seen here
  log      which bytes of each item were run or read (code and data log of Mesen)
  memory   screens, VRAM, OAM, WRAM and HRAM. Only a pointer or bank number that moved along may differ
"""
import argparse
import concurrent.futures
import os
import pathlib
import random
import re
import shutil
import subprocess
import sys

ROOT = next(p for p in pathlib.Path(__file__).resolve().parents if (p / "tools" / "check.py").exists())
sys.path.insert(0, str(ROOT / "tools"))
import content  # noqa: E402
from build import BuildError, build  # noqa: E402
from check import DATA, LABEL, code_of, rom_symbols, sections  # noqa: E402
from dis import decode  # noqa: E402
from extract import original  # noqa: E402

MESEN = ROOT / "toolchain" / "mesen" / "Mesen.exe"
BANKS = ["00", "01", "02", "03", "3c", "3d", "3f"]              # src/bank_XX.asm, moved chunk by chunk
PIECES = ["levels", "music", "pictures", "pushout", "sprites"]  # src/NAME.asm, moved section by section to empty banks
FIXED = ["ram", "tiles"]
POOLS = "BgTiles|SpriteTile"    # sections that stay. Tiles are addressed by number, from the first bank of their pool on
FRAMES = 4500
# What rules() cannot read from the code. The reasons are in docs/facts.md. These stay together, from the first to the last one:
TOGETHER = [("VehicleRasterColors0", "VehicleRasterColors7"), ("MainMenuBgHeader", "MainMenuData"), ("PackedHudStripTiles", "HudStripMap"),
            ("MenuFadeDarkColors", "MenuPaletteIrqTemplate"), ("PaletteFadeRedTable", "UpdatePaletteFade"), ("SpriteAnimList00", "SpriteAnimList39")]
ALIGNED = {"SineTable": 32}
PINNED = {"PlayerRasterColors": 0x7000, "VehicleRasterColors0": 0x7000,
          "LevelMusicTracks": 0x2000}       # no need, but the linker would put this one back to its old place
# The original reads 32 bytes of code at 00:3d00 as velocities. Their operands change, so the moved ROM gets a copy of the old bytes.
CODE_READ = ("SetLanePattern + $1c", 0x3d00, 32)


def need(ok, text):
    if not ok:
        raise BuildError(text)


def read(path):
    return path.read_text(encoding="utf-8")


def write(path, text):
    path.write_text(text, encoding="utf-8", newline="\n")


def flat(src, text, seen):
    """The lines of TEXT with every .asm include in place."""
    for line in text.splitlines():
        m = re.match(r'INCLUDE "(.*\.asm)"', line)
        if m:
            seen.add(m[1])
            yield from flat(src, read(src / m[1]), seen)
        else:
            yield line


def load(src):
    """Return ({bank: (head, lines)}, [files of the pieces]). Every source file must belong to one of the lists above."""
    tops = {p.stem for p in src.glob("*.asm")}
    known = {"bank_" + b for b in BANKS} | {*PIECES, *FIXED}
    need(tops == known, f"unknown or missing in src/: {sorted(tops ^ known)}. Add them to the lists in tests/shift.py")
    seen, banks = {t + ".asm" for t in tops}, {}
    for b in BANKS:
        head, name, body = re.split(r'(?m)^SECTION "(bank\w\w|home)".*\n', read(src / f"bank_{b}.asm"))
        seen.update(re.findall(r'(?m)^INCLUDE "(.*\.asm)"', head))      # the vectors stay
        banks[b] = head, name, list(flat(src, body, seen))
        need(not any(x.startswith("SECTION") for x in banks[b][2]), f"a SECTION in the middle of bank_{b}.asm")
    pieces = set()
    for t in PIECES:
        pieces.add(t + ".asm")
        list(flat(src, read(src / f"{t}.asm"), pieces))
    list(flat(src, read(src / "tiles.asm"), seen))
    lost = {p.relative_to(src).as_posix() for p in src.rglob("*.asm")} - seen - pieces
    need(not lost, f"no bank includes {sorted(lost)}")
    return banks, [src / p for p in pieces]


def items_of(lines):
    """Cut LINES into [name, lines, index of the label line], each from the comment above its label on."""
    marks, ram = [], False
    for n, line in enumerate(lines):
        ram = not line.startswith("ENDL") and (ram or line.startswith("LOAD"))      # labels in between are RAM
        if LABEL.match(line) and not ram:
            top = n
            while top and lines[top - 1].startswith(";"):
                top -= 1
            marks.append((top, n))
    ends = [top for top, _ in marks[1:]] + [len(lines)]
    return lines[:marks[0][0]], [[LABEL.match(lines[n])[1], lines[top:end], n - top] for (top, n), end in zip(marks, ends)]


def chunks(items):
    """Group items that must keep their distance: fall through, jr, a size (End - Start) or the list above."""
    index, joined = {x[0]: n for n, x in enumerate(items)}, set()     # n: item n + 1 stays behind item n
    for n, (_, lines, at) in enumerate(items):
        code = [re.sub(r"^(\w+::?|\.\w+:?:?)\s*", "", code_of(x)) for x in lines[at:]]
        body = [x for x in code if x and not re.match(r"(rept|for|endr|def|redef|assert|if|endc|purge|load|endl)\b", x, re.I)]
        while len(body) > 1 and body[-1] == "nop":
            body.pop()
        if not body or not (DATA.match(body[-1]) or re.match(r"(ret|reti)$|jp hl$|(jp|jr) (?!n?[zc],)", body[-1])):
            joined.add(n)
        for line in code:
            pairs = [(items[n][0], x) for x in re.findall(r"^jr (?:n?[zc], )?([A-Z]\w*)", line)]
            if not line.startswith("dw"):       # offsets in a table may change
                pairs += re.findall(r"\b([A-Z]\w*) - ([A-Z]\w*)\b", line) + re.findall(r"HIGH\((\w+)\) == HIGH\((\w+)\) \+", line)
            for pair in pairs:
                if pair[0] in index and pair[1] in index:
                    joined.update(range(*sorted(index[x] for x in pair)))
    for a, b in TOGETHER:
        joined.update(range(index.get(a, 0), index.get(b, 0)))
    out = [[]]
    for n, item in enumerate(items):
        out[-1].append(item)
        if n not in joined:
            out.append([])
    return [c for c in out if c]


def rules(banks, home):
    """Read from the code how each table is addressed. Return {label: [(modulus, first, size)]}: the address is a multiple of MODULUS,
    and the SIZE bytes from label + FIRST on lie in one page."""
    found = {name: [(m, 0, 1)] for name, m in ALIGNED.items()}
    for _, _, lines in banks.values():
        code = [re.sub(r"\s+", " ", x) for x in map(code_of, lines) if x]
        for n, line in enumerate(code):
            m = re.match(r"room_desc [^,]+, (\w+),", line)      # a room record holds only the page of its cell table
            if m:
                found.setdefault(m[1], []).append((256, 0, 1))
            m = re.match(r"ld ([hdb]), HIGH\(([.A-Z][\w.]*)(?: ([+-]) (\d+))?\)$", line)
            if not m:
                # Elsewhere both halves of an address must be used, or the lists above say why one is enough.
                for name in re.findall(r"HIGH\(([.A-Z][\w.]*)", line) if re.match(r"[a-z]+ ", line) else ():
                    near = [x for x in code[max(0, n - 12):n + 12] if f"LOW({name}" in x]
                    need(near and not re.match("ld [hdb]", line) or name in PINNED, f"no rule for the page in {line}")
                continue
            reg, name, first = m[1], m[2], int((m[3] or "+") + (m[4] or "0"))
            before, after = [x for x in code[max(0, n - 9):n] if x][-6:], [x for x in code[n + 1:n + 40] if x]
            if not any("LOW(" in x for x in before):        # only the page is loaded
                rule = 256, 0, 1
            elif not any(re.match(r"jr n?c,", x) for x in after[:2]):       # no carry, so the table lies in one page
                rule = 1, first, home.get(name, (0, 0))[1] - first
            else:       # INC between the two bytes of an entry, so the address is even
                end = next((i for i, x in enumerate(after) if re.match(rf"ret$|jp |pop {reg}|ld ({reg}|hl|de|bc),", x)), len(after))
                if "inc " + {"h": "l", "d": "e", "b": "c"}[reg] not in after[:end]:
                    continue
                rule = 2, 0, 1
            need(name in home, f"{line}: no rule for a local label")
            found.setdefault(name, []).append(rule)
    for name, some in found.items():
        need(all(fits(home[name][0], rule) for rule in some), f"{name} breaks its own rule in the original: {some}")
    return found


def fits(address, rule):
    modulus, first, size = rule
    return address % modulus == 0 and (address + first) % 256 + size <= 256


def strip(chunk):
    """Drop zeros that only move the next table to its place, they become room to move in. Return whether there are some inside."""
    inside = False
    for item in chunk:
        code = [x for x in map(code_of, item[1][item[2]:]) if x]
        behind = len(code) > 1 and re.match(r"(ret|jp \S+|jr \S+)$", code[-2])      # zeros behind a routine
        for n, line in enumerate(item[1]):
            if item is chunk[-1] and (re.match(r"\tds (\$\w+ - @|\d+, 0 ;.*\bpad|\d+$)", line) or behind and re.match(r"\tds \d+(, 0)?$", line)):
                item[1][n] = ""
            elif re.match(r"\tds \$\w+00 - @", line):
                item[1][n], inside = "\tds align[8], 0", True
    return inside


def shuffled(src, base, out, seed, new_banks, plant):
    """Rewrite SRC with its parts in a new order and build OUT."""
    rng, old = random.Random(seed), base.read_bytes()
    home = {name: (o & 0x3fff | (0x4000 if o > 0x3fff else 0), size) for name, (o, size) in extents(base).items()}
    banks, pieces = load(src)
    for name in [x for pair in TOGETHER for x in pair] + [*ALIGNED, *PINNED]:
        need(name in home, f"{name} was renamed. See the lists at the top of tests/shift.py")
    where, at, count = CODE_READ
    spots = [(b, n) for b in banks for n, x in enumerate(banks[b][2]) if f"({where})" in x]
    need(spots and {b for b, _ in spots} == {"03"}, f"{where} is not read in bank 03. See CODE_READ")
    for b, n in spots:
        banks[b][2][n] = banks[b][2][n].replace(where, "CopyOfReadCode")
    banks["03"][2].extend(["CopyOfReadCode:", "\tdb " + ", ".join(map(str, old[at:at + count]))])
    home["CopyOfReadCode"] = at, count
    needed = rules(banks, home)
    if plant:
        for b, line, label in ("01", "\tdw InitPlayer", "InitPlayer"), ("00", "\tld bc, GameStates", "GameStates"):
            need(banks[b][2].count(line) == 1, f"nowhere to plant{line}")
            banks[b][2][banks[b][2].index(line)] = line.replace(label, f"${home[label][0]:04x}")
    for b, (head, name, lines) in banks.items():
        top, items = items_of(lines)
        parts = chunks(items)
        kind, bank = ("ROM0", "") if b == "00" else ("ROMX", f", BANK[{0x78 + BANKS.index(b) if new_banks else int(b, 16)}]")
        # The linker places large chunks first. Joining a few random ones and a gap at the start give another layout for each seed.
        room = (0x3eb0 if b == "00" else 0x4000) - sum(home[x[0]][1] for x in items)
        text = [head, f'SECTION "{name}", {kind}[${0x150 if b == "00" else 0x4000:04x}]{bank}', f"\tds {rng.randrange(2, 64) if room > 256 else 0}, 0", *top]
        free = []
        for n, part in enumerate(parts):
            start = home[part[0][0]][0]
            mine = [(home[x[0]][0] - start, rule) for x in part for rule in needed.get(x[0], ())]
            allowed = {a for a in range(256) if all(fits(a + o, rule) for o, rule in mine)}
            if strip(part):
                allowed &= {start % 256}
            pin = PINNED.get(part[0][0])
            # The weakest alignment that allows nothing else.
            bits, rest = next((k, c) for k in range(9) for c in rng.sample(range(1 << k), 1 << k) if allowed.issuperset(range(c, 256, 1 << k)))
            section = f"{name} {n}"
            if not pin and not bits:
                if free and rng.random() < 0.1:
                    section = rng.choice(free)
                free.append(section)
            text.append(f'SECTION FRAGMENT "{section}", {kind}' + (f"[${pin:04x}]{bank}" if pin else bank + f", ALIGN[{bits}, {rest}]" * (bits > 0)))
            text += [line for item in part for line in item[1]]
        write(src / f"bank_{b}.asm", "\n".join(text) + "\n")
    # Fill the old banks of the pieces, so that an old address reads zeros and the linker takes new banks.
    stay = {o >> 14 for o, _, name in sections(base.with_suffix(".map")) if re.match(POOLS, name)}
    stay |= {0x78 + n if new_banks else int(b, 16) for n, b in enumerate(BANKS)}
    write(src / "old.asm", "".join(f'SECTION "old {n}", ROMX[$4000], BANK[{n}]\n\tds $4000, 0\n' for n in range(1, 0x40) if n not in stay))
    for path in pieces:
        text, n = re.subn(r'(?m)^SECTION "([^"]+)", ROMX\[.*', lambda m: m[0] if re.match(POOLS, m[1]) else
                          f'SECTION "{m[1]}", ROMX' + ", ALIGN[8]" * (m[1] in needed), read(path))
        need(n == len(re.findall(r"(?m)^SECTION", text)) and "HIGH(" not in text, f"{path.name} has a SECTION of another form or HIGH()")
        write(path, text)
    build(out, src)
    now = {name: cpu(o) for name, (o, _) in extents(out).items()}
    for name, some in needed.items():
        need(all(fits(now[name], rule) for rule in some), f"{name} lost its alignment")
    need(all(now[b] - now[a] == home[b][0] - home[a][0] for a, b in TOGETHER), "a pair of TOGETHER was torn apart")
    need(all(now[name] == at for name, at in PINNED.items()), "a label of PINNED is not at its place")
    return out


def extents(out):
    """{global label: (ROM offset, size)} of a built ROM."""
    marks, found = [(b * 0x4000 + (a & 0x3fff), name) for b, a, name in rom_symbols(out.with_suffix(".sym"))], {}
    for first, end, _ in sections(out.with_suffix(".map")):
        inside = sorted({o for o, _ in marks if first <= o < end})
        ends = dict(zip(inside, inside[1:] + [end]))
        found.update({name: (o, ends[o] - o) for o, name in marks if first <= o < end})
    return found


def symbol_table(out):
    """{label: (bank, address)}, RAM and local labels included."""
    return {m[3]: (int(m[1], 16), int(m[2], 16)) for m in re.finditer(r"(?m)^(\w+):(\w{4}) (\S+)$", read(out.with_suffix(".sym")))}


def cpu(o):
    return o & 0x3fff | (0x4000 if o > 0x3fff else 0)


class Layout:
    """Where everything was and where it is now."""
    def __init__(self, base, moved):
        self.old, self.new = base.read_bytes(), moved.read_bytes()
        self.here, there = extents(base), extents(moved)
        need(self.here.keys() <= there.keys(), "labels were lost")
        self.size, self.offsets, self.words = {}, {}, {}        # {old offset: new offset} for every byte, {old address: {new addresses}}
        for name, (o, size) in self.here.items():
            p, length = there[name]
            size = self.size[name] = min(size, length)      # without the padding that went
            self.offsets.update(zip(range(o, o + size), range(p, p + size)))
            for i in range(size + 1):       # one past the end is a pointer too
                self.words.setdefault(cpu(o) + i, set()).add(cpu(p) + i)
        left, right = symbol_table(base), symbol_table(moved)
        self.places = {at: name for name, at in left.items() if 0x150 <= at[1] < 0x8000 and right.get(name, at) != at}
        items = [row.split("\t") for row in read(ROOT / "docs" / "items.tsv").splitlines()]
        self.code = {x[3] for x in items if x[2] == "code"}
        need(self.code <= self.here.keys(), "docs/items.tsv does not fit the source. Run tools/check.py --write first")


def compare_bytes(x):
    """List values that may be addresses but did not change: in code each 16-bit operand, in data words (at even offsets) and
    bank + address that equal the old address of a label."""
    code, data = [], []
    for name, (o, _) in sorted(x.here.items(), key=lambda i: i[1]):
        bank, p, size, n = o >> 14, x.offsets[o], x.size[name], 0
        if f"{bank:02x}" not in BANKS or o < 0x150:
            continue
        a, b = x.old[o:o + size], x.new[p:p + size]
        near = lambda value: x.places.get((bank if value > 0x3fff else 0, value), "")
        spot = lambda n: f"{bank:02x}:{cpu(o + n):04x}\t{name} + ${n:x}"
        while n < size - 1:
            text, step = decode(a, n) if name in x.code else ("", 1)
            value = a[n + step - 2] | a[n + step - 1] << 8
            if step == 3 and a[n:n + 3] == b[n:n + 3] and 0x150 <= value < 0x8000 and not text.startswith("ld [$"):
                code.append(f"{spot(n)}\t{text}\t{near(value)}")
            if not text:
                value = a[n] | a[n + 1] << 8
                if not n & 1 and a[n:n + 2] == b[n:n + 2] and near(value) in x.here:
                    data.append(f"{spot(n)}\tword ${value:04x}\t{near(value)}")
                far = (a[n], a[n + 1] | a[n + 2] << 8) if n + 2 < size else None
                if far in x.places and a[n] and a[n:n + 3] == b[n:n + 3]:
                    data.append(f"{spot(n)}\tbank and address ${far[1]:04x}\t{x.places[far]}")
            n += step
    return code, data


# @NAME@ becomes the ROM or RAM offset of a label. What the script clears or repairs is a fault of the original that shows
# other bytes in another layout. It does the same to both games. See docs/facts.md.
LUA = r"""
local OUT, RUN, SEED, FRAMES = @@
local M = emu.memType
local RAM = M.gbWorkRam
local out, log = io.open(OUT .. ".ram", "wb"), io.open(OUT .. ".log", "wb")
local n, level, btn, hold, whole, torn = 0, tonumber(RUN), {}, 0
local playing, menu = false, nil
-- The menus run presses one button every 30 frames: options (volume, difficulty), a wrong password, back, then a new game.
local KEYS = {a = "a", b = "b", s = "start", u = "up", d = "down", l = "left", r = "right"}
local WAY = "...da...aaaadaada.....dda.....arararadara.s.....a....bb....da...dda....s........a.........."
local function at(where, f) emu.addMemoryCallback(f, emu.callbackType.exec, where, where, emu.cpuType.gameboy, M.gbPrgRom) end
local function put(where, x) for i = 1, #x do emu.write(where + i - 1, x[i], RAM) end end
local function clear(where, count) for i = 0, count - 1 do emu.write(where + i, 0, RAM) end end
at(@StartLevel@, function()
  clear(@wPlayerObject@, 32)        -- the menu leaves an address in the position, and the first animation step measures from there
  if not playing and RUN ~= "menus" then emu.write(@wLevel@, level or 8, RAM) end
  if not playing then log:write("started\n") end
  playing = true
end)
at(@Unpack@, function()     -- the camera draws one row more than the map has, out of the map of an earlier room
  local s = emu.getState()
  if s["cpu.d"] * 256 + s["cpu.e"] - 0xb000 == @wMapCells@ and emu.read(0xff70, M.gameboyDebug) & 7 == 2 then clear(@wMapCells@, 3840) end
end)
at(@UpdatePaletteFade@, function()      -- leftovers in colors that no room sets index past the fade tables, into code
  for i = @wExpandedRoomColors@, @wExpandedRoomColors@ + 206 do if emu.read(i, RAM) > 31 then emu.write(i, 0, RAM) end end
end)
-- An interrupt between storing the bank and the address of the sprite colors reads the old address in the new bank. Show the last pair.
local function span() return {emu.read(@wRasterSpanSourceBank@, RAM), emu.read(@wRasterSpanSourceLo@, RAM), emu.read(@wRasterSpanSourceHi@, RAM)} end
local function set(x) put(@wRasterSpanSourceBank@, {x[1]}); put(@wRasterSpanSourceLo@, {x[2]}); put(@wRasterSpanSourceHi@, {x[3]}) end
at(@PrepareRasterPaletteSpan@, function() whole = span() end)
at(@PrepareRasterPaletteSpan.storeLength@, function() whole = nil end)
at(@RunRasterPaletteHandler.reloadSpan@, function() if whole then torn = span(); set(whole) end end)
at(@RunRasterPaletteHandler.waitPreload@, function() if torn then set(torn); torn = nil end end)
if RUN == "menus" then at(@InitMainMenu@, function() menu = menu or n end) end
math.randomseed(SEED)
local function pad()
  local b, r = {}, math.random(10)
  if r <= 4 then b.right = true elseif r <= 5 then b.left = true elseif r <= 7 then b.up = true elseif r <= 8 then b.down = true end
  b.a, b.b, b.select, b.start = math.random(3) == 1, math.random(3) == 1, math.random(40) == 1, math.random(60) == 1
  return b, math.random(4, 40)
end
emu.addEventCallback(function()
  if menu and n < menu + 30 * #WAY then
    local key = KEYS[WAY:sub((n - menu) // 30 + 1, (n - menu) // 30 + 1)]
    btn = key and (n - menu) % 30 < 6 and {[key] = true} or {}
  elseif n < 2100 then
    btn = n % 60 < 6 and (n // 60 % 2 == 0 and {start = true} or {a = true}) or {}
  else
    if hold <= 0 then btn, hold = pad() end
    hold = hold - 1
  end
  emu.setInput(btn, 0)
end, emu.eventType.inputPolled)
local function dump(kind, size)
  local t = {}
  for i = 0, size - 1 do t[i + 1] = string.char(emu.read(i, kind)) end
  out:write(table.concat(t))
end
emu.addEventCallback(function()
  n = n + 1
  if playing and n >= 2100 and n % 60 == 0 then
    emu.write(@wPlayerHealth@, level and 0x20 or 1, RAM)
    if RUN == "death" then emu.write(@wPlayerLives@, 0, RAM) end
  end
  if n % 8 == 0 then
    local h, s = 0, emu.getScreenBuffer()
    for i = 1, #s, 3 do h = (h * 31 + s[i]) & 0xffffffff end
    log:write(string.format("%d %08x\n", n, h))
  end
  if n % 100 == 0 or n == FRAMES then dump(RAM, 0x8000); dump(M.gbHighRam, 0x7f); dump(M.gbVideoRam, 0x4000); dump(M.gbSpriteRam, 0xa0) end
  if n == FRAMES then
    local cd, t = emu.getCdlData(M.gbPrgRom), {}
    for i = cd[0] and 0 or 1, #cd do t[#t + 1] = string.char(cd[i]) end
    local f = io.open(OUT .. ".cdl", "wb"); f:write(table.concat(t)); f:close()
    out:close(); log:close(); emu.stop(0)
  end
end, emu.eventType.endFrame)
"""
RUNS = [*map(str, range(9)), "death", "menus"]
PARTS = [("WRAM", 0x8000), ("HRAM", 0x7f), ("VRAM", 0x4000), ("OAM", 0xa0)]


def play(rom, out, run, frames):
    """Play RUN without a window. Writes OUT.log, OUT.ram and OUT.cdl. Return whether the run came to its end."""
    table = symbol_table(rom)

    def value(m):
        need(m[1] in table, f"{m[1]} was renamed. See LUA in tests/shift.py")
        bank, address = table[m[1]]
        return str(bank * 0x4000 + (address & 0x3fff) if address < 0x8000 else address - 0xc000 + max(0, bank - 1) * 0x1000)

    lua = re.sub(r"@([\w.]+)@", value, LUA).replace("@@", f'"{out.as_posix()}", "{run}", {10 + RUNS.index(run)}, {frames}')
    write(out.with_suffix(".lua"), lua)
    for end in (".log", ".ram", ".cdl"):
        out.with_suffix(end).unlink(missing_ok=True)
    # Mesen keeps the code and data log of a ROM by file name and continues it. So each run gets its own name.
    copy = pathlib.Path(shutil.copyfile(rom, out.with_name(f"shift{os.getpid()}_{out.name}.gbc")))
    try:
        subprocess.run([MESEN, "--testRunner", out.with_suffix(".lua"), copy, "--timeout=100", "--debug.scriptWindow.allowIoOsAccess=true",
                        "--debug.scriptWindow.scriptTimeout=30"], cwd=MESEN.parent, timeout=110)
    except subprocess.TimeoutExpired:
        pass
    copy.unlink()
    (MESEN.parent / "Debugger" / f"{copy.stem}.cdl").unlink(missing_ok=True)
    return out.with_suffix(".cdl").exists()


def compare_runs(a, b, x, frames, symbols):
    """Compare two finished runs. Return the differences as text and the log of the original."""
    out, memory = [], []
    left, right = (read(f.with_suffix(".log")).split("\n") for f in (a, b))
    if "started" not in left and frames >= FRAMES:
        out.append("no level ever started, so the run proves nothing")
    bad = next((i for i, j in zip(left, right) if i != j), None)
    if bad:
        out.append(f"screen differs first at frame {bad.split()[0]}")
    left, right = (f.with_suffix(".ram").read_bytes() for f in (a, b))
    size, banks = sum(n for _, n in PARTS), {(o >> 14, p >> 14) for o, p in x.offsets.items()}
    # The stack, the eight scratch bytes from hSpawnCellX on (src/ram.asm) and those of the sound driver keep halves of addresses.
    sound, temp = symbols["wSoundTemp"][1] - 0x6000, symbols["hSpawnCellX"][1] - 0xff80
    scratch = [("WRAM", 0x600, 0x700), ("WRAM", sound, sound + 6), ("HRAM", temp, temp + 8)]
    for shot in range(0, len(left) // size):
        base = shot * size
        for part, length in PARTS:
            i, j = left[base:base + length], right[base:base + length]
            base += length

            def pointer(n):
                return any(0 <= n < length - 1 and i[h] < 0x80 and j[h] << 8 | j[lo] in x.words.get(i[h] << 8 | i[lo], ())
                           for h, lo in ((n + 1, n), (n, n + 1)))
            odd = [n for n in range(length) if i[n] != j[n] and not pointer(n) and not pointer(n - 1) and (i[n], j[n]) not in banks
                   and not any(kind == part and lo <= n < hi for kind, lo, hi in scratch)] if i != j else []
            if odd:
                memory.append(f"frame {min((shot + 1) * 100, frames)}: {part} differs in {len(odd)} bytes that are no moved pointer: "
                              + " ".join(f"{n:04x}:{i[n]:02x}>{j[n]:02x}" for n in odd[:8]))
    left, right = (f.with_suffix(".cdl").read_bytes() for f in (a, b))
    rows, names = {}, sorted((o, name) for name, (o, _) in x.here.items())
    for name, (o, _) in x.here.items():
        p = x.offsets[o]
        for n in range(x.size[name]):
            # JR NC over INC H: whether a table crosses a page depends on where it lies. Both ways take the same time.
            carry = n > 1 and x.old[o + n - 2] in (0x30, 0x38) and x.old[o + n - 1] == 1 and x.old[o + n] in (4, 5, 20, 21, 36, 37, 52)
            if (left[o + n] ^ right[p + n]) & 3 and not carry:
                rows.setdefault(name, []).append((n, left[o + n] & 3, right[p + n] & 3))
    # Code that only one of the two ran comes first.
    for name, some in sorted(rows.items(), key=lambda r: -max((f ^ g) & 1 for _, f, g in r[1])):
        out.append(f"log: {name} used differently in {len(some)} bytes, first +${some[0][0]:x} ({some[0][1]} became {some[0][2]})")
    for text, used, known in (("the original used padding", left, x.offsets), ("filler was used", right, set(x.offsets.values()))):
        lost = [o for o in range(0x150, len(used)) if used[o] & 3 and o not in known]
        if lost:
            out.append(f"log: {text} at " + " ".join(f"{o >> 14:02x}:{cpu(o):04x}" for o in lost[:8]))
    return out[:12] + memory[:4], left


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--runs", default="0", help="like 0,3,death or all")
    parser.add_argument("--frames", type=int, default=FRAMES)
    parser.add_argument("--seed", type=int, default=1)
    for name in ("--static", "--banks", "--plant"):
        parser.add_argument(name, action="store_true")
    parser.add_argument("--src", type=pathlib.Path, default=ROOT / "src")
    parser.add_argument("--work", type=pathlib.Path, default=ROOT / "build" / "shift", help="folder for the ROMs and logs")
    args = parser.parse_args()
    work, runs = args.work.resolve(), RUNS if args.runs == "all" else args.runs.split(",")
    shutil.rmtree(work / "src", ignore_errors=True)
    shutil.copytree(args.src, work / "src")
    try:
        content.fill_tree(work / "src", original())
        need(set(runs) <= set(RUNS), f"the runs are {' '.join(RUNS)}")
        need(args.static or MESEN.exists(), f"no emulator at {MESEN}. Use --static or put Mesen 2.1.1 there")
        base = build(work / "base.gbc", work / "src")
        need(base.read_bytes() == original(), "the unchanged source does not give the original ROM. Run tools/check.py first")
        need({"wSoundTemp", "hSpawnCellX"} <= symbol_table(base).keys(), "wSoundTemp or hSpawnCellX was renamed. See compare_runs in tests/shift.py")
        x = Layout(base, shuffled(work / "src", base, work / "moved.gbc", args.seed, args.banks, args.plant))
        code, data = compare_bytes(x)
        write(work / "values.txt", "\n".join(code + data) + "\n")
        for b in BANKS:
            mine = [(name, x.size[name]) for name, (o, _) in x.here.items() if f"{o >> 14:02x}" == b and o >= 0x150]
            same = [(name, size) for name, size in mine if cpu(x.offsets[x.here[name][0]]) == cpu(x.here[name][0])]
            print(f"bank {b}: {sum(s for _, s in mine)} bytes, {sum(s for _, s in same)} kept their address: {' '.join(n for n, _ in same) or 'none'}")
        print(f"bytes: {len(code)} operands in code and {len(data)} values in data did not change, see {work / 'values.txt'}")
        failed, logs = [], []
        if not args.static:
            jobs = [(rom, work / f"{rom.stem}_{run}", run, args.frames) for run in runs for rom in (base, work / "moved.gbc")]
            with concurrent.futures.ThreadPoolExecutor(2) as pool:
                done = dict(zip((job[1].name for job in jobs), pool.map(lambda job: play(*job), jobs)))
            for run in runs:
                need(done[f"base_{run}"], f"the original did not finish run {run}")
                notes = ["the moved ROM did not finish"]
                if done[f"moved_{run}"]:
                    notes, used = compare_runs(work / f"base_{run}", work / f"moved_{run}", x, args.frames, symbol_table(base))
                    logs.append(used)
                print(f"run {run}: {'DIFFERS' if notes else 'same'}, {args.frames} frames", *notes, sep="\n    ")
                failed += [run] * bool(notes)
            ran = [name for name in x.code if any(any(used[o] & 1 for o in range(x.here[name][0], sum(x.here[name]))) for used in logs)]
            print(f"{len(ran)} of {len(x.code)} code items ran")
    except BuildError as error:
        sys.exit(f"UNVERIFIED: {error}")
    if args.plant:
        seen = any("GameStates" in row for row in code) and any(row.split("\t")[3] == "InitPlayer" for row in data), args.static or bool(failed)
        print("the planted pointers were", "found" if all(seen) else "MISSED")
        return 0 if all(seen) else 1
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
