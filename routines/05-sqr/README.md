# SQR: Júlia’s method plus one Newton step

**Replaces:** SQR (it was `x ** 0.5`)  
**Manual:** chapter 6 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

The new SQR takes 111 bytes and averages 15,808 T-states (4.5 ms at 3.5 MHz), 24 times less than the 1982 routine. Its maximum error is 0.8 ulp, against 45 ulp, and 82% of its results are correctly rounded, against 16%. One ulp is one unit in the last place of the 32-bit mantissa. The 1982 routine gets SQR 25 one bit wrong (the mantissa is \$20000001 instead of \$20000000) and SQR 2 one bit wrong (\$3504F335 instead of \$3504F334); the new one gives 5 exactly, and every exact square comes out exact.

## Result

- 24 times faster; maximum error 0.8 ulp (45 in 1982)

## Code

[`sqr.asm`](sqr.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [LICENSE](../../LICENSE) file and the [notice](../../NOTICE.md)).
