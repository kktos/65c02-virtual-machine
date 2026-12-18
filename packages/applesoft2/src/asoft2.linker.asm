/*
 * The system file: the relocator first (ProDOS runs it), then the images it copies to their places. Each image is on a
 * page boundary and its address in memory, once the file is loaded, is written in the relocator's table (t_*): the relocator
 * reads its high byte. The images' lengths and their destinations are the assembler's.
 */
LOAD = .symbol("prodos::SYSTEM_ORG")

# the relocator copies the images to SHELL_ORG and up: a longer file would be copied over before it is read
.OUTPUT "build/ASOFT2.SYSTEM" MAX .segment("RESIDENT").start - LOAD

.macro place seg, field
    .ALIGN 256
    .LOG seg, " at ", .hex(LOAD + .PC)
    .WRITE WORD LOAD + .PC AT .symbol("system::" + field) - LOAD
    .WRITE SEGMENT seg
.end

.WRITE SEGMENT "RELOCATOR"
place "STUBTABLE", "t_stub"           # the table's page, then the stub's code right after it
.ALIGN 256
.WRITE SEGMENT "STUB"
place "RUNTIME", "t_runtime"
place "RESIDENT", "t_resident"
.WRITE SEGMENT "SHELL"               # right behind the kernel, in memory as in the file
place "LISTER", "t_lister"
.ALIGN 256                      # the installer copies the lister's last full page

.FOR s OF .UNWRITTEN_SEGMENTS
    .IF s.name != "STUBDATA" && s.name != "WORKSPACE" && s.name != "BASIC"  # reserved memory and the disk-loaded BASIC command
        .ERROR "segment ", s.name, " isn't in the file"
    .END
.END
