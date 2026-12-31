# Visual comparisons: 1982 ROM against the new ROM

The GIFs and the charts were made with release 0.2.5 of the ROM.

Each GIF runs the same BASIC program on the 1982 ROM (left) and on the new ROM (right), in an emulator (BORDER 0, PAPER 0, INK 7) at 3.5 MHz without the contention of the ULA (which adds about 4.5% on real hardware). The clock counts the T-states of the emulated Z80 (the times are those of the manual). In every program the final picture is identical pixel for pixel and colour for colour, except in the circles, where the 1982 CIRCLE is less accurate (up to more than one pixel from the ideal circle, against never more than 0.50 in the new one) and about 1,700 pixels of the 12 circles differ.

| GIF | What it shows | 1982 ROM | New ROM | Faster |
|---|---|---|---|---|
| [`race_sqr.gif`](race_sqr.gif) | SQR | 15.4 s | 2.5 s | 6.3x |
| [`race_powers.gif`](race_powers.gif) | Powers | 12.3 s | 1.9 s | 6.6x |
| [`race_rnd_plot.gif`](race_rnd_plot.gif) | RND and PLOT | 15.9 s | 3.9 s | 4.1x |
| [`race_exp_ln_tan.gif`](race_exp_ln_tan.gif) | EXP, LN and TAN | 21.3 s | 9.7 s | 2.2x |
| [`race_chaos.gif`](race_chaos.gif) | RND and PLOT: the chaos game | 16.1 s | 9.0 s | 1.8x |
| [`race_circles.gif`](race_circles.gif) | CIRCLE, SIN and COS | 10.4 s | 1.2 s | 8.9x |
| [`race_wave.gif`](race_wave.gif) | PLOT, SIN and COS | 13.6 s | 7.0 s | 2.0x |

The gain depends on how much of the time of a program is spent in the mathematical routines: the chaos game spends most of it in the BASIC interpreter (arrays, LET, divisions), which this ROM does not speed up, so it gains the least.

Two charts, from the tables of the manual (mean over random arguments, 100 per test, at 3.5 MHz):

- [`chart_operations.png`](chart_operations.png): the time of one operation, in milliseconds.
- [`chart_graphics_programs.png`](chart_graphics_programs.png): CIRCLE and whole programs, in seconds.
- [`trig_accuracy.png`](trig_accuracy.png): the correct bits (out of 32) of SIN, COS and TAN in the 1982 ROM, in the new ROM and in four other machines, with the largest error of each (tables of the manual, 100 arguments per test).
- [`trig_speed.png`](trig_speed.png): the speed of SIN, COS, TAN, ATN, ASN and ACS, with the 1982 ROM as 1x (Table 14.1 of the manual).

## The programs

### SQR ([`race_sqr.gif`](race_sqr.gif))

```basic
10 FOR r=80 TO 40 STEP -20
20 INK r/20+2
30 FOR x=-r TO r STEP 3
40 LET y=SQR (r*r-x*x)
50 PLOT 128+x,40+y
60 NEXT x
70 NEXT r
```

### Powers ([`race_powers.gif`](race_powers.gif))

```basic
10 FOR n=2 TO 4
20 INK n+2
30 FOR x=0 TO 63 STEP 2
40 PLOT 20+x*3,8+170*(x/63)^n
50 NEXT x
60 NEXT n
```

### RND and PLOT ([`race_rnd_plot.gif`](race_rnd_plot.gif))

```basic
10 FOR i=1 TO 250
20 INK RND*6+1
30 PLOT RND*255,RND*175
40 NEXT i
```

### EXP, LN and TAN ([`race_exp_ln_tan.gif`](race_exp_ln_tan.gif))

```basic
10 INK 1: PLOT 0,88: DRAW 255,0
20 INK 6: PRINT AT 0,1;"EXP"
30 INK 4: PRINT AT 1,1;"LN"
40 INK 5: PRINT AT 2,1;"TAN"
50 INK 6: FOR x=0 TO 254 STEP 3: PLOT x,EXP (x/50): NEXT x
60 INK 4: FOR x=1 TO 254 STEP 3: PLOT x,40*LN (x/4+1): NEXT x
70 INK 5: FOR x=0 TO 254 STEP 3
80 LET y=88+20*TAN (x/40)
90 IF y>=0 AND y<=175 THEN PLOT x,y
100 NEXT x
```

### RND and PLOT: the chaos game ([`race_chaos.gif`](race_chaos.gif))

```basic
10 DIM a(3): DIM b(3)
20 LET a(1)=10: LET a(2)=246: LET a(3)=128
30 LET b(1)=12: LET b(2)=12: LET b(3)=160
40 LET x=128: LET y=80
50 FOR i=1 TO 300
60 LET v=INT (RND*3)+1
70 LET x=(x+a(v))/2: LET y=(y+b(v))/2
80 PLOT x,y
90 NEXT i
```

### CIRCLE, SIN and COS ([`race_circles.gif`](race_circles.gif))

```basic
10 FOR a=0 TO 11
20 CIRCLE 128+40*COS (a*PI/6),88+40*SIN (a*PI/6),40
30 NEXT a
```

### PLOT, SIN and COS ([`race_wave.gif`](race_wave.gif))

```basic
10 FOR x=0 TO 254 STEP 2
20 PLOT x,88+80*SIN (x/20)*COS (x/90)
30 NEXT x
```

## License

Free to use.
