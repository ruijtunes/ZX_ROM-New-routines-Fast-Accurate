# Entering BASIC: the new editor

**Replaces:** The K mode of the keyboard decoding (keyword tables) and the keyword-from-key path of the editor  
**Manual:** chapter 2 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

The new ROM has a single editor, and the old keyword mode (K) is gone. Keywords are typed letter by letter, the way BASIC is printed: PRINT, print or Print, in L or C mode.

Compared with the original ROM, listings from books and magazines can be typed as they appear, you no longer have to remember which key holds which keyword or which mode you are in, and the cursor starts every line in L instead of K.

## Result

- Listings can be typed as printed, in any capitalization

## Code

[`editor_tokenizer.asm`](editor_tokenizer.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

Free to use. Credit: Andrew Owen (OpenSE BASIC, GPL v2) for the key assignments SYMBOL SHIFT + Q, E, W and the symbols of the digit keys in extended mode (the behavior only; the code is new).
