ifeq ($(XSDK),)
$(error Environment variable "XSDK" is undefined)
endif
CC = $(XSDK)/bin/human68k-gcc
AS = $(XSDK)/bin/vasm
RM = $(XSDK)/bin/rm
OBJCOPY	= $(XSDK)/bin/human68k-objcopy
STRIP = $(XSDK)/bin/stripx
PACKER = $(XSDK)/bin/shrinkler
XDFTOOL = $(XSDK)/bin/xdftool
CFLAGS = -Ofast -Wno-multichar -fomit-frame-pointer -fstrength-reduce -fforce-addr -fcall-used-d2 -fcall-used-a2
LDFLAGS = -Wl,--no-warn-rwx-segments -nostartfiles
LIBS = 

.c.o:
	$(CC) $(CFLAGS) -o $@ -c $<
.s.o:
	$(AS) -I$(XSDK)/human68k/include -quiet -Felf -o $@ $<

files = main.o
depacker = shrinkler_depacker.o

all: FOREVR FOREV.R

FOREVR: $(files)
	$(CC) $(LDFLAGS) -o $@ $(files) $(LIBS)
	$(OBJCOPY) -O binary $@ $@
	$(PACKER) -9 -d -e 1000 -a 50 -p -i 9 $@ PACKED

FOREV.R: $(depacker)
	$(CC) $(LDFLAGS) -o $@ $(depacker) $(LIBS)
	$(OBJCOPY) -O binary $@ $@
	$(XDFTOOL) c FOREVR.XDF HUMAN.SYS COMMAND.X $@ AUTOEXEC.BAT
	-$(RM) FOREVR PACKED

clean:
	-$(RM) $(files) $(depacker)
