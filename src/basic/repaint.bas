1 gosub 892: lomem: 8*4096: if peek(-1088)=234 then text: home: print chr$(7);"65C02 REQUIRED": end
2  d$ = chr$(4): print d$"bload dhrlib": poke 1013,76: poke 1014,0: poke 1015,64: gosub 890
3  gosub 40: poke 232,0: poke 233,96: &aux: poke 233,0
4  gosub 800: & vers: &pul > vers(0): &pul > vers(1): &pul > vers(2): gosub 25: goto 850

5  ds = 1: if peek(49249)>127 then ds = 8: rem move cursor
6  x = x - ds*(a=8) + ds*(a=21): y = y - ds*(a=11) + ds*(a=10): &mod(x,560): &mod(y,192)
7  if peek(49250)>127 then x0 = x0 - ds*(a=8) + ds*(a=21): y0 = y0 - ds*(a=11) + ds*(a=10): &mod(x0,560): &mod(y0,192)
8  return

10 rem edit prompt
11 &mode=0: &tellp(addr,bit,cnt): &clear 1,24: if pr > 3 then pr = 1
12 htab 1: vtab 24: on pr goto 13,14,17
13 print "TAB=prompt, ESC=exit, SPC=select": return
14 print "1=recolor,2=move,c=clip,k=keep": return
17 print "selection: "str$(m1)" to "str$(m2)"   ": return

20 rem get upper
21 a = peek(49152): if a < 128 then 21
22 a = a - 128: if a > 96 then a = a - 32
23 a$ = chr$(a): poke 49168,0: return

25 text: home: print d$;"pr#3": print chr$(17): return: rem 40 column text home
26 home: print chr$(18): &dhr: poke -16302,0: &pr#: return: rem DHR home

30  rem menu subroutine, l=row of first item, p=index of last item, b=alt exit key, return item in m and exit key in a
31 n = 0: m = 0: htab 1: vtab l: print "1) ";: inverse : print pn$(0): normal: if p > 0 then  for i = 1 to p: print i + 1;") ";pn$(i): next 
32  htab 1: vtab l + p + 2: print w$;: gosub 20: if a =  13 or a = b then  return 
33  if  a > 48 and  a <= 49 + p then m =  a - 49: return 
34  if a =  8 or a =  11 then n = m: m = m - 1: if m < 0 then m = p
35  if a =  10 or a =  21 then n = m: m = m + 1: if m > p then m = 0
36  htab 4: vtab n + l: print pn$(n): inverse: htab 4: vtab m + l: print pn$(m): normal: goto 32

40 rem read configuration, stage font data, set prefix
41 fohnt = 2: print d$;"prefix": input wd$: print d$;"open sdpii.config": print d$;"read sdpii.config"
42 input a$: gosub 46: input art$: input a$: input a$: if a > 0 or b > 11 then input x: input x: input x: input fohnt
43 print d$;"close sdpii.config": if art$="" then art$=wd$
44 print d$;"bload font";fohnt: print d$;"prefix ";art$: return
46 rem get major,minor version into a,b
47 i = (mid$(a$,1,1) = ".") + (mid$(a$,2,1) = ".")*2 + (mid$(a$,3,1) = ".")*3
48 a = val(left$(a$,i)): b = val(mid$(a$,i+1)): return

50  rem main menu
51  gosub 25: ? "SDP II Repainter "vers(0)"."vers(1)"."vers(2): l = 3: p = 2: : vtab l+p+4
52 &tellp(addr,bit,cnt): ? "length=";addr-a0;".";8-bit: w$ = "Select- ": b = 27: gosub 30: if a = 27 then 1200
53  on m + 1 goto 860,670,600

60 rem edit loop
61  gosub 20
64  if a$ = "1" then gosub 200: goto 60
65  if a$ = "2" then gosub 300: goto 60
66  if a$ = "C" then complement = 0: gosub 400: goto 60
67  if a$ = "K" then complement = 1: gosub 400: goto 60
68  if a$ = " " then gosub 1100: goto 60
72  if a = 9 then pr = pr + 1: gosub 10: goto 60
73  if a = 27 then 50
74  goto 60

100 rem check selection (may pop stack)
110 if m1 <> m2 then return
120 pop: &clear 1,24: vtab 24: print "select first": gosub 20: gosub 10: goto 60

200 rem color
201 rem user selects color command which is then replaced
205 x0 = -1
210 &seekg(a0,0): x = 0: &psh < 0: &psh < 0
211 &scan: &draw 1 at 0,0: &stop: cmd = peek(249): &mod(cmd,8): if cmd = 1 then gosub 250: goto 214
212 if cmd = 0 then 210
213 x = x + 1: goto 211
214 &clear 1,24: &trap at 0,13,184 to 0,13,191: htab 2: vtab 24: print chr$(7)chr$(8)", SPC to change #"str$(x): gosub 20
215 if a=32 then 220
216 if a=21 then xlow = x: &mod(xlow,256): &psh < xlow: &psh < int(x/256): goto 213
217 if a=27 then 1180
218 if a=8 then 240
219 goto 214

220 rem commit new color
221 c1 = peek(28): c2 = peek(244): ci = 1: gosub 900: &clear 1,24: vtab 24: print "(1) change here, (2) change everywhere": gosub 20
222 if a = asc("1") then gosub 229: goto 1180
223 if a <> asc("2") then gosub 20: goto 222
225 &dhr: &seekg(a0,0): x = 0
226 &draw 1 at 0,0: cmd = peek(249): &mod(cmd,8): if cmd = 1 and peek(28)=c1 and peek(244)=c2 then gosub 229
227 if cmd = 0 then 1180
228 x = x + 1: goto 226
229 rem change color at x
230 &seekp(a0,x): &rec: &hcolor=cl(1),cl(2),cl(3),cl(4): &draw 1 at 0,0: &stop: &seekg(a0,x+1): return

240 rem goto previous part
241 &pul > x: &pul > y: x = x*256 + y: &seekg(a0,x): if x = 0 then goto 210
242 goto 211

250 rem spotlight next part
255 &mode=128: if x0 <> -1 then &stroke #2 at x0,y0
256 &scan: &draw 1 at 0,0: &stop: x0 = peek(224) + peek(225)*256: y0 = peek(226)
260 &mode=128: &stroke #2 at x0,y0: &mode=0: &seekg(a0,x+1): return

300 rem move
301 gosub 100: &clear 1,24: vtab 24: print "SPC, ESC, "chr$(5)chr$(9)
302 x0 = mx: y0 = my: x = x0 + 8: y = y0
303 &mode=128: &hplot x0,y0 to x,y: gosub 20: &hplot x0,y0 to x,y: &mode=0: gosub 5
304 if a = 27 then 1180
305 if a <> 32 then 303
306 &seekg(a0,m1): &seekp(a0,m1): &rec: &scan: &draw m2-m1 at x-x0,y-y0: &draw 1 at 0,0
307 cmd = peek(249): &mod(cmd,8): if cmd=0 then &end
308 &stop: goto 1180

400 rem Clip to box or its complement.
401 rem Whole elements are clipped or not, there is no pixel-wise clipping.
402 rem This depends on reading residual cursor locations generated by DHRLIB scan mode.
403 rem See also notes in CLEAN program.
405 &clear 1,24: vtab 24: print "SPC, ESC, "chr$(5)chr$(6)chr$(9)
410 x0 = 280: y0 = 96: x = x0 + 8: y = y0 + 8
411 &mode=128: &hplot x0,y0 to x0,y to x,y to x,y0 to x0,y0: gosub 20
412 &hplot x0,y0 to x0,y to x,y to x,y0 to x0,y0: &mode=0: gosub 5
413 if a = 27 then 1180
414 if x <= x0 or y <= y0 then htab 1: print "bad box";: &clear: gosub 20: goto 1180: rem if this happens just cancel and go out
415 if a <> 32 then 411
420 &seekg(a0,0): m = 0
421 &scan: &draw 1 at 0,0: cmd = peek(249): &mod(cmd,8): if cmd = 0 then 1180
422 if cmd > 3 then 430: rem do not delete cursor moves
423 m = m + 1: &stop: vtab 24: htab 1: print m;: &clear: goto 421
430 rem try to pick some cursor residual that is at least in the element
431 if cmd <> 5 then mx = peek(224) + 256*peek(225): my = peek(226)
432 if cmd = 5 then mx = peek(206) + 256*peek(207): my = peek(215)
435 a = mx > x0 and mx < x and my > y0 and my < y: if complement then a = not a  
436 if not (a) then 423
440 rem cut element m
441 &seekg(a0,m+1): &seekp(a0,m): &rec: &draw at 0,0: &end: &stop: &seekg(a0,m):  goto 421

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
810 dim cl(4): dim pn$(9): dim cmd$(7): dim vers(2)
820 restore: for i = 0 to 7: read cmd$(i): next: for i = 0 to 4: cl(i) = 15: next
830 pn$(0) = "Edit": pn$(1) = "Load Pic":pn$(2) = "Save Pic"
840 return

850 rem new pic
851 gosub 700: x = 280: y = 80: m1 = 0: m2 = 0: pm = 0: br = 0: &seekg(a0,0): &seekp(a0,0): poke a0,0: addr = a0: bit = 8: cnt = 0: goto 50

860 rem edit
861 if cnt = 0 then home: print "nothing to edit": get a$: goto 50
862 gosub 26: &seekg(a0,0): &draw at 0,0: gosub 880: gosub 10: pr = 1: goto 60

880 rem sync parameters
881 pm = peek(249): &and(pm,128): cl(1) = peek(28): &and(cl(1),15): cl(2) = int(peek(28)/16): cl(3) = peek(228): &and(cl(3),15): cl(4) = int(peek(228)/16)
882 &tellg(addr,bit,cnt): &seekp(a0,cnt): return

890 rem picture workspace
891 a0 = peek (48825) + 256 * peek (48826) + peek (48840) + 256 * peek(48841): addr = a0: bit = 8: return

892 rem check himem
893 hm = peek (115) + 256 * peek (116): if hm < 9*4096 then print "HIMEM TOO LOW": end
894 return

900 rem color picker
901 &clear 1,24: htab 3+2*(ci>0): vtab 24: print chr$(7)chr$(8)", SPC";: if ci > 0 then print ", TAB"
911 if cl(0)>15 then cl(0) = 0
912 if cl(0)<0 then cl(0) = 15
913 if ci = 0 then 930
914 if ci>4 then ci = 1
920 cl(ci) = cl(0): &hcolor=cl(1),cl(2),cl(3),cl(4): &trap at 28,43,184 to 28,43,191
930 &hcolor=cl(ci): &trap at 0,15,184 to 0,15,191: get a$: if a$ = " " then return
940 if a$ = chr$(8) then cl(0) = cl(0) - 1: goto 911
950 if a$ = chr$(21) then cl(0) = cl(0) + 1: goto 911
951 if ci>0 and a$ = chr$(9) then ci = ci + 1
960 goto 911

1100 rem select part
1110 &clear 1,24: vtab 24: print chr$(5)chr$(9)", SPC=start/end": m = -1: n = 0: x0 = 0: y0 = 0
1111 &rec: &end: &stop: &seekg(a0,0)
1120 gosub 1140: gosub 20: gosub 1140: ds = 1: if peek(49249)>127 then ds = 10
1121 if a = 8 and n-ds>=0 then n = n - ds: &seekg(a0,n): goto 1120
1122 if a = 21 then n = n + ds: &seekg(a0,n): &tellg(addr,bit,n): goto 1120
1123 if a$ = " " and m=-1 then m = n: a = 21: ds = 1: goto 1122
1124 if a$ = " " and m>=0 and n>m then m1 = m: m2 = n: mx = x0: my = y0: goto 1180
1132 if a = 27 then 1180
1133 goto 1120

1140 rem highlight part and save its coordinate
1141 &mode=128: &move to x0,y0: &draw 1 at 0,0: cmd = peek(249): &mod(cmd,8): &mode=cmd
1142 if cmd <> 5 then x0 = peek(224) + peek(225)*256: y0 = peek(226)
1143 &seekg(a0,n): w$ = str$(m) + " " + str$(n) + " " + cmd$(cmd)
1144 &clear 28,24 to 32,24: htab 40-len(w$): vtab 24: print w$: return

1180 rem cleanup and return
1181 gosub 26: &seekg(a0,0): &draw at 0,0: gosub 880: gosub 10: return

1200 rem quit
1210 home: vtab 21: print "1=bye, 2=sdpii, 3=art, ESC": gosub 20: print
1211 if a = asc("1") then print d$;"bye"
1212 if a = asc("2") then print "set ";wd$: print d$;"prefix";wd$: end
1213 if a = asc("3") then print "set ";art$: print d$;"prefix";art$: end
1220 if a = 27 then 50
1221 goto 1210

9990 data end,clr,mod,mov,plt,lin,trp,str
