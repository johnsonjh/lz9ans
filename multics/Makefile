##############################################################################
# LZ9ANS - Makefile - Multics decoder
# Copyright (c) 2025-2026 Jeffrey H. Johnson <johnsonjh.dev@gmail.com>
# Copyright (c) 2025-2026 The DPS8M Development Team
# SPDX-License-Identifier: MIT
# scspell-id: 4139fa02-f2e3-11f1-b626-80ee73e9b8e7
##############################################################################

# NOTE: This Makefile is for Multics ">sl3p>cc>e>make" - not UNIX systems!

##############################################################################

DEBUGF=-tb -db
LISTCF=-ls
OPTIMF=-ot
PFLAGS=$(LISTCF) $(DEBUGF) $(OPTIMF) $(EXTRA_PFLAGS)
AFLAGS=$(LISTCF) $(EXTRA_AFLAGS)

##############################################################################

all: lz9ans .FORCE

##############################################################################

profile: .FORCE
	$(MAKE) EXTRA_PFLAGS="-pf"

##############################################################################

# Assumes a profiled build with "vectors" and a (currently non-public!)
# "lz9ans.lz9a" test file!  This target is likely only useful to developers!

dec-profile: .FORCE
	-dl lz9ans.txt phased9.txt -bf -fc
	profile lz9ans -rs
	lz9ans d lz9ans.lz9a out
	fo lz9ans.txt; profile lz9ans; ro
	profile lz9ans -rs
	lz9ans d vectors>phased9.lz9a out
	fo phased9.txt; profile lz9ans; ro
	profile lz9ans -rs

##############################################################################

# Assumes a profiled build with the (currently non-public!) "lz9ans.lz9a"
# test file!  This target is likely only useful to developers!

enc-profile: .FORCE
	-dl out-c.txt out-c9.txt out-c8.txt out -bf -fc
	lz9ans d lz9ans.lz9a out
	profile lz9ans -rs
	lz9ans c >ldd>sss>o>bound_memo_.archive out-c
	fo out-c.txt; profile lz9ans; ro
	st -bc out-c
	profile lz9ans -rs
	lz9ans c9 >ldd>sss>o>bound_memo_.archive out-c9
	fo out-c9.txt; profile lz9ans; ro
	st -bc out-c9
	profile lz9ans -rs
	lz9ans c8 out out-c8
	fo out-c8.txt; profile lz9ans; ro
	profile lz9ans -rs
	st -bc out-c8

##############################################################################

lz9ans_: lz9ans_.pl1
	pl1 $(PFLAGS) lz9ans_

##############################################################################

lz9ans_crc_: lz9ans_crc_.alm
	alm $(AFLAGS) lz9ans_crc_

##############################################################################

bound_lz9ans: lz9ans_ lz9ans_crc_ bound_lz9ans.bind
	bd -sm bound_lz9ans.bind lz9ans_ lz9ans_crc_ -bdf bound_lz9ans

##############################################################################

lz9ans: bound_lz9ans
	an bound_lz9ans lz9ans -bf

##############################################################################

clean: .FORCE
	-dn lz9ans -bf
	-dl bound_lz9ans lz9ans_crc_ lz9ans_ *.list -bf -fc

##############################################################################

distclean: clean .FORCE
	-dl out lz9ans.txt phased9.txt out-c.txt out-c9.txt out-c8.txt -bf -fc
	-dl out out-c out-c9 out-c8 -bf -fc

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
