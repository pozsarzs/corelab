# +----------------------------------------------------------------------------+
# | CoreLAB v0.1 - Modular Processor Simulation Framework                      |
# | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                       |
# | Makefile                                                                   |
# | Make file for C++ source code                                              |
# +----------------------------------------------------------------------------+

include ../../Makefile.global

project=`ls | grep *.cpp`
logfile=../../build.log

all:
	@$(rm) --force $(outdir)/*.*
	@$(gpp) -c -fPIC ../cpp-corelab-core/*.cpp
	@mv *.o $(outdir)/
	@for x in $(project); do \
	  if [ -f $$x ]; then \
	    $(gpp) $(gppargs) -o $(outdir)/lib$${x%.*}.so $$x $(outdir)/*.o; \
	    $(call addtobuildlog,$$x,$$?); \
	  fi; \
	done

clean:
	@$(rm) $(outdir)/*

install:

uninstall:

convert:

createhelp:
