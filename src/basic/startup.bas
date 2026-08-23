1 home: print "CHECK REQUIREMENTS...": print chr$(4);"BLOAD IDENTIFY": call 768
2 if peek(0) = 0 then 100
3 print "ONE OF THE FOLLOWING NOT MET:"
4 print " 1. ENHANCED //E OR HIGHER"
5 print " 2. 80 COLUMN FIRMWARE"
6 print " 3. 128K RAM"
9 end

40 rem read configuration, stage font data, default paths are ignored
41 fohnt = 2: print d$;"prefix": input wd$: print d$;"open sdpii.config": print d$;"read sdpii.config"
42 input a$: gosub 46: input a$: input a$: input a$: if a > 0 or b > 11 then input x: input x: input x: input fohnt
43 print d$;"close sdpii.config"
44 print d$;"bload font";fohnt: return
46 rem get major,minor version into a,b, this is the configuration version
47 i = (mid$(a$,1,1) = ".") + (mid$(a$,2,1) = ".")*2 + (mid$(a$,3,1) = ".")*3
48 a = val(left$(a$,i)): b = val(mid$(a$,i+1)): return

100 d$ = chr$(4): vtab 1: htab 22: print "OK": print "SETUP DHRLIB...": print d$;"BLOAD DHRLIB": gosub 890
110 poke 1013,76: poke 1014,0: poke 1015,64
120 print "READ CONFIG...": gosub 40: poke 232,0: poke 233,96: &aux: poke 233,0
130 print d$;"PR#3"
140 home: print "FONT";fohnt;" stashed in auxiliary memory"
150 &seekg(a0,0): &seekp(a0,0): print "Picture buffer at ";a0
160 &vers: dim x(2): &pul > x(0): &pul > x(1): &pul > x(2): print "DHRLIB version is "x(0)"."x(1)"."x(2)
170 print "Repository: https://github.com/dfgordon/sdpii"
180 vtab 21: end

890 rem picture workspace
891 a0 = peek (48825) + 256 * peek (48826) + peek (48840) + 256 * peek(48841): return
