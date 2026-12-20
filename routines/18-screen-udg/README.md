# SCREEN\$ recognises the UDGs

**Replaces:** the end of S-SCRN\$-S (the search of SCREEN\$)  
**Manual:** chapter 19 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

SCREEN\$ (x,y) gives the character that is printed at line x and column y. It knew only the 96 characters of the character set (codes 32 to 127), in normal and in inverse video: a user-defined graphic (UDG, codes 144 to 164) printed on the screen gave the empty string. The new SCREEN\$ looks at the 21 UDGs too, when no character matches, and gives CHR\$ 144 to CHR\$ 164, in normal or in inverse video. The idea is that of OpenSE BASIC \[23\]. Everything else is as before: if nothing matches the result is the empty string, the mosaics (codes 128 to 143) are not recognized, and a position outside the screen gives report B (Chapter 20). With the UDGs that the machine has when it is switched on (the shapes of the letters A to U) SCREEN\$ still gives the letter, because the characters are searched first, as in 1982.

## Result

- UDGs found: 0 of 21 → 21 of 21; the same 75 bytes; 12 bytes in free blocks

## Code

[`screen_udg.asm`](screen_udg.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

Free to use. Credit: Andrew Owen (OpenSE BASIC, GPL v2) for the idea of the UDGs in SCREEN\$ (the code is new).
