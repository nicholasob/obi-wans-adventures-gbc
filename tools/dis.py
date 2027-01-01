"""Disassemble the original for conversion into source, with the labels of the last build.

python tools/dis.py BB:AAAA [COUNT]     COUNT instructions (default 40)
python tools/dis.py BB:AAAA =BBBB       up to address BBBB

Addresses that carry no label yet are printed as numbers. ROM labels above $4000 are looked up in bank BB only,
so check the bank yourself when the code switches banks or passes a far pointer.
"""
import re
import sys

from extract import ROOT, original

R = "b c d e h l [hl] a".split()
RP = "bc de hl sp".split()
R2 = "bc de hl af".split()
CC = "nz z nc c".split()
ALU = ["add a, ", "adc a, ", "sub a, ", "sbc a, ", "and a, ", "xor a, ", "or a, ", "cp a, "]


def decode(d, o):
    """Return (text, length) of the instruction at ROM offset O. Invalid opcodes become db."""
    op=d[o];n=d[o+1] if o+1<len(d) else 0;nn=n|(d[o+2]<<8) if o+2<len(d) else 0
    pc=(o&0x3fff)|(0x4000 if o>=0x4000 else 0)
    x,y,z=op>>6,(op>>3)&7,op&7
    rel = lambda: f"${(pc+2+(n-256 if n>127 else n))&0xffff:04x}"
    if x==1:return ('halt' if op==0x76 else f'ld {R[y]}, {R[z]}'),1
    if x==2:return ALU[y]+R[z],1
    if op==0xcb:
        X,Y,Z=n>>6,(n>>3)&7,n&7
        return ((['rlc','rrc','rl','rr','sla','sra','swap','srl'][Y]+' '+R[Z]) if X==0 else f"{['','bit','res','set'][X]} {Y}, {R[Z]}"),2
    if x==0:
        if z==0:return [('nop',1),(f'ld [${nn:04x}], sp',3),('stop',2),('jr '+rel(),2)][y] if y<4 else (f'jr {CC[y-4]}, {rel()}',2)
        if z==1:return (f'add hl, {RP[y>>1]}',1) if y&1 else (f'ld {RP[y>>1]}, ${nn:04x}',3)
        if z==2:
            p=['[bc]','[de]','[hl+]','[hl-]'][y>>1];return (f'ld a, {p}' if y&1 else f'ld {p}, a'),1
        if z==3:return ('dec ' if y&1 else 'inc ')+RP[y>>1],1
        if z==4:return 'inc '+R[y],1
        if z==5:return 'dec '+R[y],1
        if z==6:return f'ld {R[y]}, ${n:02x}',2
        return ['rlca','rrca','rla','rra','daa','cpl','scf','ccf'][y],1
    t={0xe0:(f'ldh [$ff{n:02x}], a',2),0xf0:(f'ldh a, [$ff{n:02x}]',2),0xe8:(f'add sp, ${n:02x}',2),0xf8:(f'ld hl, sp+${n:02x}',2),0xea:(f'ld [${nn:04x}], a',3),0xfa:(f'ld a, [${nn:04x}]',3),0xe2:('ldh [c], a',1),0xf2:('ldh a, [c]',1),0xc3:(f'jp ${nn:04x}',3),0xcd:(f'call ${nn:04x}',3),0xc9:('ret',1),0xd9:('reti',1),0xe9:('jp hl',1),0xf9:('ld sp, hl',1),0xf3:('di',1),0xfb:('ei',1)}
    if op in t:return t[op]
    if z==0 and y<4:return 'ret '+CC[y],1
    if z==2 and y<4:return f'jp {CC[y]}, ${nn:04x}',3
    if z==4 and y<4:return f'call {CC[y]}, ${nn:04x}',3
    if z==1 and not y&1:return 'pop '+R2[y>>1],1
    if z==5 and not y&1:return 'push '+R2[y>>1],1
    if z==6:return ALU[y]+f'${n:02x}',2
    if z==7:return f'rst ${y*8:02x}',1
    return f'db ${op:02x}',1



def symbols(path=ROOT / "build" / "obiwan.sym"):
    """Map (bank, address) to the first label there. A byte in HRAM with several names gets all of them, the reader has to choose."""
    names = {}
    for line in path.read_text().splitlines():
        m = re.match(r"([0-9a-f]{2}):([0-9a-f]{4}) (\S+)", line)
        if m:
            names.setdefault((int(m[1], 16), int(m[2], 16)), []).append(m[3])
    return {at: "|".join(some) if at[1] >= 0xff00 else some[0] for at, some in names.items()}


def offset(bank, address):
    return address if address < 0x4000 else bank * 0x4000 + (address & 0x3fff)


def main():
    bank, address = (int(x, 16) for x in sys.argv[1].split(":"))
    limit = sys.argv[2] if len(sys.argv) > 2 else "40"
    rom, names = original(), symbols()

    def name(m):
        a = int(m[1], 16)
        b = 0 if a < 0x4000 or a >= 0xff00 or 0xc000 <= a < 0xd000 or 0x8000 <= a < 0xa000 else bank
        return names.get((b, a), m[0])

    n = 0
    while (address < int(limit[1:], 16)) if limit[0] == "=" else n < int(limit):
        o = offset(bank, address)
        text, size = decode(rom, o)
        if (bank, address) in names:
            print(names[bank, address] + ":")
        text = re.sub(r"\$([0-9a-f]{4})\b", name, text)
        print(f"\t{text:<36}; {address:04x} {rom[o:o + size].hex()}")
        address += size
        n += 1


if __name__ == "__main__":
    main()
