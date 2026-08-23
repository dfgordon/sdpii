1 currVers$ = "0.12": rem do not change unless config format has changed

10 d$ = chr$(4): text: home: print chr$(17)
11 onerr goto 1000
12 print chr$(4);"verify sdpii.config": poke 216,0
13 gosub 40: gosub 30: i = 1
14 goto 150

30 rem display
31 home: for i = 1 to 7
32 on i gosub 50,54,58,62,66,70,74
33 next: vtab 23: htab 1: print "Empty path means working directory.": print "ARROWS, RET, ESC: ";
34 return

40 rem read configuration, stage font data
41 fohnt = 1: print d$;"open sdpii.config": print d$;"read sdpii.config"
42 input a$: gosub 46: input art$: input map$: input tile$
43 if a > 0 or b > 0 then input avtar: input bound: input inner
44 if a > 0 or b > 11 then input fohnt
45 print d$;"close sdpii.config": return
46 rem get major,minor version into a,b
47 i = (mid$(a$,1,1) = ".") + (mid$(a$,2,1) = ".")*2 + (mid$(a$,3,1) = ".")*3
48 a = val(left$(a$,i)): b = val(mid$(a$,i+1)): return

50 rem artwork path
52 print "PATH TO ARTWORK:": print " ";art$;: goto 86
54 rem maps path
56 print "PATH TO MAPS:": print " ";map$;: goto 86
58 rem tiles path
60 print "PATH TO TILES:": print " ";tile$;: goto 86
62 rem avatar tile
64 print "DEFAULT AVATAR TILE: ": print " ";avtar;: goto 86
66 rem bounding tile
68 print "INITIAL BOUNDING TILE: ": print " ";bound;: goto 86
70 rem inner tile
72 print "INITIAL INNER TILE: ": print " ";inner;: goto 86
74 rem font
76 print "FONT: "
78 if fohnt = 1 then print " IRIDESCENT THIN";: goto 86
80 if fohnt = 2 then print " IRIDESCENT THICK";: goto 86
82 if fohnt = 3 then print " IRIDESCENT WHITE";: goto 86
84 print " ";fohnt;: goto 86
86 call -868: print: return

150 rem main cycle
160 inverse: htab 1: vtab 2*i - 1: on i gosub 50,54,58,62,66,70,74: vtab 24: htab 19: get a$
161 normal: htab 1: vtab 2*i - 1: on i gosub 50,54,58,62,66,70,74
162 if a$ = chr$(8) or a$ = chr$(11) then i = i - 1
163 if a$ = chr$(21) or a$ = chr$(10) then i = i + 1
164 if i < 1 then i = 7
165 if i > 7 then i = 1
166 if a$ = chr$(13) then 170
167 if a$ = chr$(27) then 200
168 goto 160

170 rem change item
171 vtab 2*i
172 if i = 1 then temp$ = art$: gosub 400: art$ = a$: goto 180
173 if i = 2 then temp$ = map$: gosub 400: map$ = a$: goto 180
174 if i = 3 then temp$ = tile$: gosub 400: tile$ = a$: goto 180
175 if i = 4 then temp$ = str$(avtar): gosub 500: avtar = a: goto 160
176 if i = 5 then temp$ = str$(bound): gosub 500: bound = a: goto 160
177 if i = 6 then temp$ = str$(inner): gosub 500: inner = a: goto 160
178 if i = 7 then fohnt = fohnt + 1: if fohnt > 3 then fohnt = 1
179 goto 160
180 rem for path we may need to redraw
181 sv = i: gosub 30: i = sv: goto 160

200 rem quit and save
201 htab 1: vtab 24: print "Save changes (Y/N) ";: call -868: get a$
202 if a$ = "y" or a$ = "Y" then 210
203 if a$ = "n" or a$ = "N" then print: print "Not saved.": end
204 goto 201
210 onerr goto 1010
220 print: print chr$(4);"verify sdpii.config": poke 216,0
221 print chr$(4);"open sdpii.config"
222 print chr$(4);"write sdpii.config"
230 print currVers$: print art$: print map$: print tile$: print avtar: print bound: print inner: print fohnt:  print "end"
240 print chr$(4);"close sdpii.config"
250 print "Saved.": end

400 rem edit path
410 print " ";temp$;: call -868
420 vtab peek (37) + 1: htab 1: input a$: if a$ = "" then return
421 if right$(a$,1) <> "/" then a$ = a$ + "/"
430 onerr goto 490
440 print chr$(4);"verify ";a$: poke 216,0
450 return
490 poke 216,0: call -3288: home: print "Warning: path not found": get b$: return

500 rem edit number
510 print " ";temp$;: call -868
520 vtab peek (37) + 1: htab 1: input a$: a = val(a$): return

1000 print chr$(7);"No SDP II configuration found.": poke 216,0: end
1010 print chr$(7);"Error ";peek (222): poke 216,0: end