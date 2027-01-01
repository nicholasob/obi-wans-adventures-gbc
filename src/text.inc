; Character set of the text engine (TextFontTiles) and the constants of its special glyphs.
IF !DEF(TEXT_INC)
DEF TEXT_INC EQU 1

PUSHC
NEWCHARMAP game_text
; Map printable ASCII 1:1 so -Wall -Wextra (-Wunmapped-char) stays enabled alongside the
; non-ASCII accented letters below. Control chars '@', '{', '|', '#', '"' keep ASCII codes.
DEF ASCII_CHARS EQUS " !\"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`abcdefghijklmnopqrstuvwxyz\{|\}~"
FOR i, STRLEN("{ASCII_CHARS}")
	CHARMAP STRSLICE("{ASCII_CHARS}", i, i + 1), $20 + i
ENDR
; Accents and letters were read from the glyph pictures and agree with the words that use them.
; The words decide where pictures do not: $7d looks like $8e, and the accent of $7e is one pixel.
; guess: $8b, $94 and $96. No text uses them, so their pictures are the only evidence.
; $7f is unused too. Its picture equals $8f, so its letter is unknown and it has no entry.
CHARMAP "Ü", $7d
CHARMAP "È", $7e
CHARMAP "á", $80
CHARMAP "é", $81
CHARMAP "í", $82
CHARMAP "ó", $83
CHARMAP "ú", $84
CHARMAP "à", $85
CHARMAP "è", $86
CHARMAP "ì", $87
CHARMAP "ò", $88
CHARMAP "ù", $89
CHARMAP "ä", $8a
CHARMAP "ë", $8b
CHARMAP "ï", $8c
CHARMAP "ö", $8d
CHARMAP "ü", $8e
CHARMAP "â", $8f
CHARMAP "ê", $90
CHARMAP "î", $91
CHARMAP "ô", $92
CHARMAP "û", $93
CHARMAP "Ç", $94
CHARMAP "ñ", $95
CHARMAP "Æ", $96
CHARMAP "ß", $97
CHARMAP "¡", $98
CHARMAP "¿", $99
POPC

; Dynamic password character placeholders (substituted from wPasswordChars..wPasswordChars + 4).
DEF PASS_CHAR_0 EQU $c0
DEF PASS_CHAR_1 EQU $c1
DEF PASS_CHAR_2 EQU $c2
DEF PASS_CHAR_3 EQU $c3
DEF PASS_CHAR_4 EQU $c4

; Custom icon/stylized glyphs in TextFontTiles.
DEF GLYPH_COPY EQU $24 ; copyright circle
DEF GLYPH_TM EQU $28 ; TM mark
DEF GLYPH_2 EQU $29 ; stylized 2
DEF GLYPH_5 EQU $2a ; stylized 5
DEF GLYPH_ROMAN_I EQU $2b ; bold Roman numeral I
DEF GLYPH_LVL_L EQU $5b ; bold L (Level)
DEF GLYPH_LVL_e EQU $5c ; bold e (Level)
DEF GLYPH_LVL_v EQU $5d ; bold v (Level)
DEF GLYPH_LVL_l EQU $5e ; bold l (Level)
DEF GLYPH_CURSOR EQU $5f ; password cursor block
DEF GLYPH_OK EQU $60 ; password OK icon

ENDC
