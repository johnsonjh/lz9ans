##############################################################################
# LZ9ANS - Makefile - Vector CRC compare
# Copyright (c) 2025-2026 Jeffrey H. Johnson <johnsonjh.dev@gmail.com>
# Copyright (c) 2025-2026 The DPS8M Development Team
# SPDX-License-Identifier: MIT
# scspell-id: fa785ca0-f47f-11f1-a6cf-80ee73e9b8e7
##############################################################################

# NOTE: This Makefile is for Multics ">sl3p>cc>e>make" - not UNIX systems!

##############################################################################

# Point this to the actual "lz9ans" command to test!
LZ9ANS=<lz9ans

##############################################################################

all: .FORCE
	$(MAKE) clean
	$(MAKE) lz9ans-decode
	$(MAKE) crc-new
	$(MAKE) crc-ref
	$(MAKE) crc-compare

##############################################################################

lz9ans-decode: .FORCE
	@ioa_ "*** Decoding..."
	$(LZ9ANS) d switch8.lz9a switch8.output
	$(LZ9ANS) d run8.lz9a run8.output
	$(LZ9ANS) d phased9.lz9a phased9.output
	$(LZ9ANS) d mixed9.lz9a mixed9.output
	$(LZ9ANS) d longdist32k.lz9a longdist32k.output
	$(LZ9ANS) d longdist16k.lz9a longdist16k.output
	$(LZ9ANS) d empty8.lz9a empty8.output
	$(LZ9ANS) d abc8.lz9a abc8.output
	@ioa_ "*** Decoding done."; ioa_

##############################################################################

crc-new: new.txt .FORCE

##############################################################################

new.txt:
	@ioa_ "*** Calculating CRCs..."
	fo -tc new.txt; crc --auto [sort_strings -asc [segs *.output]]; ro
	pr -nhe new.txt
	@ioa_ "*** Calculating CRCs done."; ioa_

##############################################################################

crc-ref: .FORCE multics.txt
	@ioa_ "*** Show reference CRCs..."
	pr -nhe multics.txt
	@ioa_ "*** Show reference CRCs done."; ioa_

##############################################################################

crc-compare: .FORCE multics.txt new.txt
	@ioa_ "*** Comparing CRCs..."
	-cpa multics.txt new.txt
	@ioa_ "*** Comparing CRCs done."; ioa_

##############################################################################

clean: .FORCE
	@ioa_ "*** Cleaning up..."
	-dl *.output new.txt -bf
	@ioa_ "*** Cleanup done."; ioa_

##############################################################################

.FORCE:

##############################################################################
# Local Variables:
# mode: makefile
# indent-tabs-mode: t
# tab-width: 4
# whitespace-style: (tabs tab-mark)
# whitespace-display-mappings: ((tab-mark 9 [45] [45]))
# fill-column: 78
# eval: (setq-local whitespace-display-mappings
#                   '((tab-mark 9
#                               [45 45 62]
#                               [45 45 62])))
# eval: (whitespace-mode 1)
# eval: (setq-local display-fill-column-indicator-column 78)
# eval: (display-fill-column-indicator-mode 1)
# End:
##############################################################################
# vim: set ft=make ts=4 ai noexpandtab list listchars=tab\:\>\- cc=78 :
##############################################################################
