1 gosub 892: lomem: 8*4096: if peek(-1088)=234 then text: home: print chr$(7);"65C02 REQUIRED": end
2  d$ = chr$(4): print d$"bload dhrlib": poke 1013,76: poke 1014,0: poke 1015,64: gosub 890
3  gosub 40: poke 232,0: poke 233,96: &aux: poke 233,0
4  gosub 800: & vers: &pul > vers(0): &pul > vers(1): &pul > vers(2): gosub 25: goto 850

5  ds = 1: if peek(49249)>127 then ds = 8: rem move cursor
6  x = x - ds*(a=8) + ds*(a=21): y = y - ds*(a=11) + ds*(a=10): &mod(x,560): &mod(y,192)
7  if peek(49250)>127 then x0 = x0 - ds*(a=8) + ds*(a=21): y0 = y0 - ds*(a=11) + ds*(a=10): &mod(x0,560): &mod(y0,192)
8  return

20 rem get upper
21 a = peek(49152): if a < 128 then 21
22 a = a - 128: if a > 96 then a = a - 32
23 a$ = chr$(a): poke 49168,0: return

25 text: home: print d$;"pr#3": print chr$(17): return: rem 40 column text home

30  rem menu subroutine, l=row of first item, p=index of last item, b=alt exit key, return item in m and exit key in a
31 n = 0: m = 0: htab 1: vtab l: print "1) ";: inverse : print pn$(0): normal: if p > 0 then  for i = 1 to p: print i + 1;") ";pn$(i): next 
32  htab 1: vtab l + p + 2: print w$;: gosub 20: if a =  13 or a = b then  return 
33  if  a > 48 and  a <= 49 + p then m =  a - 49: return 
34  if a =  8 or a =  11 then n = m: m = m - 1: if m < 0 then m = p
35  if a =  10 or a =  21 then n = m: m = m + 1: if m > p then m = 0
36  htab 4: vtab n + l: print pn$(n): inverse: htab 4: vtab m + l: print pn$(m): normal: goto 32

40 rem read configuration, set prefix
41 print d$;"prefix": input wd$: print d$;"open sdpii.config": print d$;"read sdpii.config"
42 input a$: gosub 46: input art$: input a$: input a$: if a > 0 or b > 11 then input x: input x: input x: input x
43 print d$;"close sdpii.config": if art$="" then art$=wd$
44 print d$;"prefix ";art$: return
46 rem get major,minor version into a,b
47 i = (mid$(a$,1,1) = ".") + (mid$(a$,2,1) = ".")*2 + (mid$(a$,3,1) = ".")*3
48 a = val(left$(a$,i)): b = val(mid$(a$,i+1)): return

50  rem main menu
51  gosub 25: ? "SDP II Picture Cleaner "vers(0)"."vers(1)"."vers(2): l = 3: p = 2: : vtab l+p+4
52 &tellp(addr,bit,cnt): ? "length=";addr-a0;".";8-bit: w$ = "Select or ESC- ": b = 27: gosub 30: if a = 27 then 1200
53 on m + 1 goto 200,670,600

200 rem run backward loop, then forward loop, to clean as much as possible
210 vtab 23: htab 1: print "Running Backward Loop..."
220 gosub 400
230 vtab 23: htab 1: print "Running Forward Loop... "
240 gosub 300
250 goto 50

300 rem Forward loop to throw out redundant state changes or plot commands.
305 me=999: mc = 999: mm = 999: mx=999: my=999: rem last cmd, last color, last mode, last x, last y
310 &seekg(a0,0): m = 0
320 &scan: &draw 1 at 0,0: cmd = peek(249): xr = cmd>127: &mod(cmd,8)
321 vtab 24: htab 1: print m;
322 on cmd+1 goto 330,340,350,360,370,380,380,380: rem end,color,xor,move,plot,lineto,trap,stroke
323 m = m + 1
324 me = cmd: goto 320

330 rem end of picture, fwd
331 gosub 880: return

340 rem clean redundant color change, fwd
341 cl = peek(28) + 256*peek(228)
342 if cl = mc then gosub 500: goto 324
343 mc = cl: goto 323

350 rem clean redundant xor state change, fwd
351 if xr = mm then gosub 500: goto 324
352 mm = xr: goto 323

360 rem clean unnecessary cursor change, fwd
361 x = peek(224) + 256*peek(225): y = peek(226)
362 if x = mx and y = my then gosub 500: goto 324
363 mx = x: my = y: goto 323

370 rem clean unnecessary repeated plot, fwd
371 x = peek(224) + 256*peek(225): y = peek(226)
372 if cmd = me and x = mx and y = my then gosub 500: goto 324
373 mx = x: my = y: goto 323

380 rem other cmd, fwd, dirties cursor position
381 mx = 999: my = 999: goto 323

400 rem Backward loop to throw out redundant state changes.
401 rem Strategy is cmd>3 sets a trap that captures the next mode, color, or move.
402 rem After a capture the trap is unset and further instances are deleted until
403 rem the trap is reset by encountering another cmd>3.
405 me=999: mx=999: my=999: rem last cmd, last x, last y
406 modeTrap=0: colTrap=0: curTrap=0: rem trap next mode, color, cursor
410 &seekg(a0,-1): &tellg(addr,bit,m): if m = 0 then print: print "No picture";: get a$: goto 50
411 m = m - 1
420 &seekg(a0,m): &scan: &draw 1 at 0,0: cmd = peek(249): xr = cmd>127: &mod(cmd,8)
421 vtab 24: htab 1: print m;: call -868
422 on cmd+1 goto 430,440,450,460,480,480,480,480: rem end,color,xor,move,plot,lineto,trap,stroke
423 m = m - 1: if m < 0 then gosub 880: return
424 me = cmd: goto 420

430 rem end of picture (error if going backwards)
431 print: print "unexpected EOP": end

440 rem clean redundant color change, rev
441 if colTrap then colTrap = 0: goto 423
442 gosub 500: goto 423

450 rem clean redundant xor state change, rev
451 if modeTrap then modeTrap = 0: goto 423
452 gosub 500: goto 423

460 rem clean unnecessary cursor change, rev
461 if curTrap then curTrap = 0: goto 423
462 gosub 500: goto 423

480 rem other cmd resets all traps
481 colTrap = 1: modeTrap = 1: curTrap = 1: goto 423

500 rem delete command m
501 print " DEL";
510 &seekg(a0,m+1): &seekp(a0,m): &rec: &draw at 0,0: &end: &stop: &seekg(a0,m):  htab 1: call -868: return

600 rem save
610 home: input "save path: ";a$: &tellp(addr,bit,cnt): onerr goto 640
630 print: print d$;"bsave ";a$;",A";a0;",L";addr-a0+2: goto 50
640 print "disk error": call -3288: get a$: poke 216,0: goto 50

650 rem append
651 onerr goto 640
660 &tellp(addr,bit,cnt): home: input "load path: ";a$: print d$;"bload ";a$;",A";addr+1
661 &seekg(addr+1,0): &rec: &scan: &draw at 0,0: &end: &stop: goto 50

670 rem load
680 gosub 700: &seekp(a0,0): goto 650

700 rem confirm
701  if addr=a0 and bit=8 or a0=0 then return
702  home: print "Erase? ": gosub 20: if a$="Y" then return
703  pop: print: print "canceled. ";: gosub 20: goto 50

800 rem array setup
810 dim pn$(9): dim vers(2)
830 pn$(0) = "Clean": pn$(1) = "Load Pic":pn$(2) = "Save Pic"
840 return

850 rem new pic
851 gosub 700: x = 280: y = 80: m1 = 0: m2 = 0: pm = 0: br = 0: &seekg(a0,0): &seekp(a0,0): poke a0,0: addr = a0: bit = 8: cnt = 0: goto 50

880 rem sync parameters
881 pm = peek(249): &and(pm,128): mc = peek(28) + 256*peek(228)
882 &tellg(addr,bit,cnt): &seekp(a0,cnt): return

890 rem picture workspace
891 a0 = peek (48825) + 256 * peek (48826) + peek (48840) + 256 * peek(48841): addr = a0: bit = 8: return

892 rem check himem
893 hm = peek (115) + 256 * peek (116): if hm < 9*4096 then print "HIMEM TOO LOW": end
894 return

1200 rem quit
1210 home: vtab 21: print "1=bye, 2=sdpii, 3=art, ESC": gosub 20: print
1211 if a = asc("1") then print d$;"bye"
1212 if a = asc("2") then print "set ";wd$: print d$;"prefix";wd$: end
1213 if a = asc("3") then print "set ";art$: print d$;"prefix";art$: end
1220 if a = 27 then 50
1221 goto 1210

9000 rem General Notes:
9010 rem This program relies on reading state information from locations in DHRLIB
9020 rem that are not specifically intended for export. As such, if there is a
9030 rem DHRLIB version change it is possible the `peek` arguments involved will
9040 rem have to be changed. There is a further wrinkle in that scan mode is not
9050 rem intended to maintain any drawing state at all. In short, this is a
9060 rem delicate bit of code we have to keep an eye on. If the package is synced
9070 rem with due care the user should not have to worry.