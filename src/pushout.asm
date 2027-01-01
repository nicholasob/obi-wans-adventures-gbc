INCLUDE "common.inc"

SECTION "Push-out vectors", ROMX[$4000], BANK[$04]

; LookupPushoutVector reads signed X displacement, then swaps X and Y for Y.
; Project onto the circle of radius 65, rounding away from zero. Points
; already outside and the origin have no displacement.
PushoutVectors:
	FOR dy, -64, 64
		FOR dx, -64, 64
			DEF radiusSquared = dx * dx + dy * dy
			IF dx == 0 || radiusSquared >= 65 * 65
				db 0
			ELSE
				; Find the least integer projection >= 65 * |dx| / radius.
				DEF targetSquared = 65 * 65 * dx * dx
				DEF lower = 0
				DEF upper = 65
				REPT 7
					DEF middle = (lower + upper) / 2
					IF middle * middle * radiusSquared < targetSquared
						REDEF lower = middle + 1
					ELSE
						REDEF upper = middle
					ENDC
					PURGE middle
				ENDR
				IF dx < 0
					db -lower - dx
				ELSE
					db lower - dx
				ENDC
				PURGE lower, upper, targetSquared
			ENDC
			PURGE radiusSquared
		ENDR
	ENDR
