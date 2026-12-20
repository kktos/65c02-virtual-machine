/*
 * The system file: the relocator first (ProDOS runs it), then the images it copies to their places. Each image is on a
 * page boundary and its address in memory, once the file is loaded, is written in the relocator's table (t_*): the relocator
 * reads its high byte. The images' lengths and their destinations are the assembler's.
 */
LOAD = $2000

# the relocator copies the images to the SHELL segment's start and up: a longer file would be copied over before it is read
.OUTPUT "../../build/ASOFT2.SYSTEM" MAX .segment("SHELL").start - LOAD

.macro place seg, field
    .ALIGN 256
    .LOG seg, " at ", .hex(LOAD + .PC)
    .WRITE WORD LOAD + .PC AT .symbol("system::" + field) - LOAD
    .WRITE SEGMENT seg
.end

.WRITE SEGMENT "RELOCATOR"
place "STUBHELPERS", "t_stub"         # the three stub pages in their RAM order
.ALIGN 256
.WRITE SEGMENT "STUB"
.ALIGN 256
.WRITE SEGMENT "STUBDATA"
place "SHELL", "t_resident"
.FILL .segment("RESIDENT").start - .segment("SHELL").start - .segment("SHELL").size, 0   # the kernel right above the shell, in memory as in the file
.WRITE SEGMENT "RESIDENT"
place "ALIASOVERLAY", "t_aliasoverlay"
place "MAPNAMES", "t_mapnames"       # (empty without the VM's memory map)
.ALIGN 256                      # the installer copies the last full page

.FOR s OF .UNWRITTEN_SEGMENTS
    .IF s.name != "BASIC"  # the disk-loaded BASIC command
        .ERROR "segment ", s.name, " isn't in the file"
    .END
.END
