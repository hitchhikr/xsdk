A complete Windows based Software Development Kit for the X68000
which is an updated and debugged version of the old Lyderic Maillet human68k toolchain.

With a newer gcc (13.4.1), vasm/vlink, translated examples/games, asm includes, documents and extra tools.

Set the "XSDK" environment variable to the root dir of where the SDK is installed<br>
(also XSDK\bin have to be in PATH if you're using Wine).

Quirks:

XC library treats d2 and a2 registers as free to change, this can cause troubles with gcc which doesn't.
To fix it, use this at compiling step:

    -fcall-used-d2 -fcall-used-a2

By default heap and stack sizes are fixed to 64kb, to use more, set this at linking step (512kb for both here):

    -Wl,--defsym=HEAP_SIZE=0x80000 -Wl,--defsym=STACK_SIZE=0x80000

Also ld will warn about LOAD segment with RWX permissions, fix:

    --no-warn-rwx-segments

(Check the examples for correct handling of all this).

Still a work in progress...
