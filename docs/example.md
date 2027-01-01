# One item from beginning to end

`WaitVBlank` at 00:01ec. The first pass gave this:

```
Func_00_01ec:
	xor a, a
	ldh [h8C], a
.x01ef:
	halt
	nop
	ldh a, [h8C]
	and a, a
	jr z, .x01ef
	ret
```

1. `python tools/check.py 00:01ec` lists the reasons: placeholder name, no description, 2 placeholder references (`.x01ef`, `h8C`).
2. Who else uses `h8C`? `grep -rn h8C src` finds the VBlank interrupt at 00:0061, which stores `$ff` there. So the loop ends after the next VBlank.
   That is the evidence for the name `hFrameDone`.
3. The draft describes what the caller gets, not the instructions:

```
; Halt until the next VBlank interrupt.
WaitVBlank:
	xor a, a
	ldh [hFrameDone], a
.wait:
	halt
	nop
	ldh a, [hFrameDone]
	and a, a
	jr z, .wait
	ret
```

4. The check then reports `00:01ec WaitVBlank [code, 11 bytes, home/start.asm] done` and "ROM identical to the original".

Mistakes that were easy to make here: changing `jr z` to `jr nz` gives `differs` with the offset of the first wrong byte. Leaving out `nop` moves
everything behind it, so thousands of bytes differ and the first one is the place to look at.

A larger example is `RunFrames` in `src/home/game.asm`. 40 copies of the same seven instructions became `REPT 40`. The code enters the block at
a computed address, so the end got a label and the number `$06a3` became `LOW(.tilesCopied)` and `HIGH(.tilesCopied)`.
