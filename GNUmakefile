##############################################################################
# Copyright (c) 2025-2026 Jeffrey H. Johnson <johnsonjh.dev@gmail.com>
# Copyright (c) 2025-2026 The DPS8M Development Team
# SPDX-License-Identifier: MIT
# scspell-id: d5429bb2-df71-11f1-9c9e-80ee73e9b8e7
##############################################################################

CC ?= cc
CFLAGS = -D_ALL_SOURCE -D_GNU_SOURCE -D__EXTENSIONS__ -O3
THREADS ?= none

##############################################################################

ifeq ($(THREADS),pthreads)
  THREAD_DEFS = -DLZ9ANS_PTHREAD
  THREAD_CFLAGS ?= -pthread
  THREAD_LDFLAGS ?= -pthread
else ifeq ($(THREADS),winthread)
  THREAD_DEFS = -DLZ9ANS_WINTHREAD
  THREAD_CFLAGS =
  THREAD_LDFLAGS =
else ifneq ($(THREADS),none)
  $(error THREADS must be either 'none', 'pthreads', or 'winthread')
endif

##############################################################################

ifeq ($(origin THREADS),file)
all:
	$(MAKE) lz9ans THREADS=pthreads || $(MAKE) lz9ans THREADS=none
else
all:
	$(MAKE) lz9ans THREADS=$(THREADS)
endif

##############################################################################

FORCE:

##############################################################################

.build-config: FORCE
	@printf '%s\n' 'CC=$(CC)' 'CFLAGS=$(CFLAGS)' \
		'EXTRA_CFLAGS=$(EXTRA_CFLAGS)' 'LDFLAGS=$(LDFLAGS)' \
		'EXTRA_LDFLAGS=$(EXTRA_LDFLAGS)' 'THREADS=$(THREADS)' \
		'THREAD_CFLAGS=$(THREAD_CFLAGS)' \
		'THREAD_LDFLAGS=$(THREAD_LDFLAGS)' | \
		cmp -s - $@ || printf '%s\n' 'CC=$(CC)' 'CFLAGS=$(CFLAGS)' \
		'EXTRA_CFLAGS=$(EXTRA_CFLAGS)' 'LDFLAGS=$(LDFLAGS)' \
		'EXTRA_LDFLAGS=$(EXTRA_LDFLAGS)' 'THREADS=$(THREADS)' \
		'THREAD_CFLAGS=$(THREAD_CFLAGS)' \
		'THREAD_LDFLAGS=$(THREAD_LDFLAGS)' > $@

##############################################################################

lz9ans: lz9ans.c crc32_hw.h .build-config
	@eval echo \
		$${CC:-$(CC)} $${EXTRA_CFLAGS:-} $(CFLAGS) $(THREAD_DEFS) \
		$(THREAD_CFLAGS) -o $@ lz9ans.c \
		$${EXTRA_LDFLAGS:-} $(LDFLAGS) $(THREAD_LDFLAGS) || :
	@eval $${CC:-$(CC)} $${EXTRA_CFLAGS:-} $(CFLAGS) $(THREAD_DEFS) \
		$(THREAD_CFLAGS) -o $@ lz9ans.c \
		$${EXTRA_LDFLAGS:-} $(LDFLAGS) $(THREAD_LDFLAGS)

##############################################################################

dmd: lz9ans.c crc32_hw.h
	dmd -inline -betterC -nothrow -fPIC -fPIE -O -release -check=off \
		-boundscheck=off -verrors=0 lz9ans.c -P-DLZ9ANS_PTHREAD || \
	dmd -inline -betterC -nothrow -fPIC -fPIE -O -release -check=off \
		-boundscheck=off -verrors=0 lz9ans.c
	rm -f lz9ans.o

##############################################################################

strip:
	strip lz9ans 2> /dev/null || :
	sstrip -z lz9ans 2> /dev/null || :

##############################################################################

test: lz9ans
	./tests/test_lz9ans.py --fuzz --independent
	./tests/test_normalizer.py
	./tests/test_stdio.py
	./tests/test_large_files.py
	./tests/test_levels.py
	./tests/test_vectors.py
	./tests/test_window.py
	./tests/test_verbose.py
	./tests/test_features.py
	./tests/test_phased.py
	./tests/test_v9_format.py
	./tests/test_early_stored.py
	./tests/test_stored_bulk.py
	./tests/test_overlap_copy.py
	./tests/test_memory.py
	./tests/test_auto_block_threads.py
	env CC="$${CC:-$(CC)}" CFLAGS="$${EXTRA_CFLAGS:-} $(CFLAGS)" \
		LDFLAGS="$${EXTRA_LDFLAGS:-} $(LDFLAGS)" \
		THREAD_CFLAGS="$${THREAD_CFLAGS:--pthread}" \
		THREAD_LDFLAGS="$${THREAD_LDFLAGS:--pthread}" \
		./tests/test_pthread_cleanup.py
	./tests/test_crc_batch.py
	env CC="$${CC:-$(CC)}" CFLAGS="$${EXTRA_CFLAGS:-} $(CFLAGS)" \
		LDFLAGS="$${EXTRA_LDFLAGS:-} $(LDFLAGS)" \
		./tests/test_crc_accel.py

##############################################################################

test-auto-block-threads:
	env CC="$${CC:-$(CC)}" CFLAGS="$${EXTRA_CFLAGS:-} $(CFLAGS)" \
		LDFLAGS="$${EXTRA_LDFLAGS:-} $(LDFLAGS)" \
		THREAD_CFLAGS="$${THREAD_CFLAGS:--pthread}" \
		THREAD_LDFLAGS="$${THREAD_LDFLAGS:--pthread}" \
		./tests/test_auto_block_threads.py

##############################################################################

test-threads:
	env CC="$${CC:-$(CC)}" CFLAGS="$${EXTRA_CFLAGS:-} $(CFLAGS)" \
		LDFLAGS="$${EXTRA_LDFLAGS:-} $(LDFLAGS)" \
		THREAD_CFLAGS="$${THREAD_CFLAGS:--pthread}" \
		THREAD_LDFLAGS="$${THREAD_LDFLAGS:--pthread}" \
		./tests/test_threads.py
	env CC="$${CC:-$(CC)}" CFLAGS="$${EXTRA_CFLAGS:-} $(CFLAGS)" \
		LDFLAGS="$${EXTRA_LDFLAGS:-} $(LDFLAGS)" \
		THREAD_CFLAGS="$${THREAD_CFLAGS:--pthread}" \
		THREAD_LDFLAGS="$${THREAD_LDFLAGS:--pthread}" \
		./tests/test_pthread_cleanup.py

##############################################################################

test-winthreads:
	env CC="$${CC:-$(CC)}" CFLAGS="$${EXTRA_CFLAGS:-} $(CFLAGS)" \
		LDFLAGS="$${EXTRA_LDFLAGS:-} $(LDFLAGS)" \
		THREAD_BACKEND=winthread ./tests/test_threads.py

##############################################################################

thread-sanitizer:
	env CC="$${CC:-$(CC)}" CFLAGS="-D_ALL_SOURCE -D_GNU_SOURCE \
		-D__EXTENSIONS__ -O1 -g -ansi -pedantic -Wall -Wextra -Werror" \
		LDFLAGS="-fsanitize=thread" TSAN_OPTIONS="halt_on_error=1" \
		./tests/test_thread_sanitizer.py

##############################################################################

sanitizers: lz9ans.c crc32_hw.h
	eval $${CC:-$(CC)} -Og -g -ansi -pedantic -Wall -Wextra -Werror \
		-Wno-overlength-strings -fsanitize=address,undefined \
		-fno-omit-frame-pointer -Wno-unreachable-code-return -D_ALL_SOURCE \
		-D_GNU_SOURCE -D__EXTENSIONS__ $(THREAD_DEFS) $(THREAD_CFLAGS) -o \
		lz9ans_asan lz9ans.c $${EXTRA_LDFLAGS:-} $(LDFLAGS) $(THREAD_LDFLAGS)

##############################################################################

cppcheck: lz9ans.c crc32_hw.h
	$${CPPCHECK:-cppcheck} \
		--enable=warning,style,performance,portability,unusedFunction \
		--force --check-level=exhaustive --std=c89 --inline-suppr \
		--inconclusive --error-exitcode=99 -D__CPPCHECK__ -D__LINT__ \
		-D_ALL_SOURCE -D_GNU_SOURCE -D__EXTENSIONS__ -j 1 --platform=unix64 \
		lz9ans.c

##############################################################################

oracle: lz9ans.c crc32_hw.h
	/opt/oracle/developerstudio12.6/bin/lint -O -D__ORACLE_LINT -fd \
		-std=c89 -XCC=no -errchk=structarg,parentheses,locfmtchk \
		-errtags -D_ALL_SOURCE -D_GNU_SOURCE -D__EXTENSIONS__ lz9ans.c
	/opt/oracle/developerstudio12.6/bin/lint -O -D__ORACLE_LINT -fd \
		-std=c89 -XCC=no -errchk=structarg,parentheses,locfmtchk \
		-errtags -D_ALL_SOURCE -D_GNU_SOURCE -DLZ9ANS_PTHREAD \
		-D__EXTENSIONS__ lz9ans.c

##############################################################################

lint: lz9ans.c crc32_hw.h README.md LICENSE LICENSES/MIT.txt
	$(MAKE) clean
	diff LICENSE LICENSES/MIT.txt
	markdown-toc -i README.md || :
	editorconfig-checker
	black --check $$(find -name '*.py')
	shfmt -bn -sr -fn -i 2 -s -d $$(find -name '*.sh')
	shellcheck -o any,all $$(find -name '*.sh')
	cppi -ac ./lz9ans.c ./crc32_hw.h
	codespell --skip=".git,./docs/lz9ans_wp/lz9ans_wp.pdf" .
	reuse lint -q || reuse lint
	flawfinder --quiet --dataonly --omittime --error-level=3 --context -m3 .
	$(MAKE) clean
	eval $${MAKE:-$(MAKE)} sanitizers CC="$${CLANG:-clang}"
	$(MAKE) test
	$(MAKE) clean
	$(MAKE) cppcheck
	$(MAKE) oracle
	eval $${CLANG:-clang} -Weverything -Wno-unsafe-buffer-usage \
		-Wno-missing-noreturn -Wno-padded -Wno-overlength-strings \
		-Wno-unreachable-code-return -Werror -D_ALL_SOURCE -D_GNU_SOURCE \
		-D__EXTENSIONS__ lz9ans.c $${EXTRA_LDFLAGS:-} $(LDFLAGS)
	eval $${CLANG:-clang} -Weverything -Wno-unsafe-buffer-usage \
		-Wno-missing-noreturn -Wno-padded -Wno-overlength-strings \
		-Wno-unreachable-code-return -Werror -D_ALL_SOURCE -D_GNU_SOURCE \
		-DLZ9ANS_PTHREAD -D__EXTENSIONS__ lz9ans.c $${EXTRA_LDFLAGS:-} \
		$(LDFLAGS) -pthread
	$(MAKE) pvs-studio
	$(MAKE) scc
	$(MAKE) spdx

##############################################################################

spdx SBOM.spdx:
	@command -v reuse > /dev/null 2>&1 || exit 0; \
		set -x; reuse spdx \
		--creator-person \
			"DPS8M Development Team (build automation)" \
		--creator-organization \
			"DPS8M Development Team (https://gitlab.com/johnsonjh/lz9ans)" \
		-o SBOM.spdx

##############################################################################

pvs pvs-studio:
	$(MAKE) clean
	scan-build --status-bugs bear -- $(MAKE) lz9ans THREADS=none
	pvs-studio-analyzer analyze --intermodular -j $$(nproc) -o log.pvs
	plog-converter -a "GA:1,2,3" -t fullhtml log.pvs -o pvsreport -w
	$(MAKE) clean
	scan-build --status-bugs bear -- $(MAKE) lz9ans THREADS=pthreads
	pvs-studio-analyzer analyze --intermodular -j $$(nproc) -o log.pvs
	plog-converter -a "GA:1,2,3" -t fullhtml log.pvs -o pvsreport -w

##############################################################################

clean:
	rm -f lz9ans lz9ans.exe lz9ans-pthread lz9ans_asan lz9ans_asan.exe \
		lz9ans.o lz9ans.obj a.out a.exe || :
	rm -f FORCE log.pvs compile_commands.json .build-config || :
	rm -f -r tests/__pycache__ pvsreport > /dev/null 2>&1 || :

##############################################################################

distclean: clean
	rm -f lz9ans.gcda .build-config
	@git clean -ndx 2> /dev/null || :

##############################################################################

scc: README.md
	"$${MAKE:-$(MAKE)}" distclean
	awk '/<!-- scc-start -->/ { \
		print; system("scc \
			--count-as-pattern '*.pl1:PL/1:C' \
			--count-as-pattern '*.alm:ALM:Vim' \
			--count-as-pattern '*.bind:Bindfile:c' \
			--exclude-file LICENSE,README.md,README.awk,log.pvs \
			--exclude-file SBOM.spdx,compile_commands.json,REUSE.toml \
			--exclude-dir tests,LICENSES,.git,pvsreport,corpus,vectors \
			--no-cocomo -u --no-size -s lines -f html-table; \
			printf \"\n%s\n\" \"<!-- scc-end -->\""); \
			skip=1; next } \
		skip && /<!-- scc-end -->/ { skip=0; next } \
		!skip' README.md > README.awk && \
	mv -f README.awk README.md && \
	expand README.md > README.out && \
	mv -f README.out README.md

##############################################################################

.PHONY: print-%

ifneq (,$(findstring print-,$(MAKECMDGOALS)))
.NOTPARALLEL: print-%
endif

print-%:
	-@$(info $*: [$($*)] ($(flavor $*), set by $(origin $*)))@true
	-@true > /dev/null 2>&1

##############################################################################

ifneq (,$(findstring printvars,$(MAKECMDGOALS)))
.NOTPARALLEL: printvars
endif

ifneq (,$(findstring printenv,$(MAKECMDGOALS)))
.NOTPARALLEL: printenv
endif

printvars printenv:
	-@$(foreach V,$(sort $(.VARIABLES)),$(if \
        $(filter-out environment% default automatic,$(origin $V)),$(if \
            $(strip $($V)),$(info $V: [$($V)]),)))
	-@true > /dev/null 2>&1

##############################################################################

.PHONY: all test test-threads thread-sanitizer sanitizers cppcheck oracle \
	lint pvs pvs-studio clean distclean FORCE test-auto-block-threads \
	test-winthreads spdx SBOM.spdx toc printvars printenv dmd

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
