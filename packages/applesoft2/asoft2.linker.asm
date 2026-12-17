/*
 * The system file: the loader first (ProDOS runs it), then the images it copies to their places. Each image is on a
 * page boundary and its address in memory, once the file is loaded, is written in the loader's table (t_*): the loader
 * reads its high byte. The images' lengths and their destinations are the assembler's.
 */
LOAD = .symbol("prodos::SYSTEM_ORG")

# the loader copies the images to CMDLINE and up: a longer file would be copied over before it is read
.OUTPUT "build/ASOFT2.SYSTEM" MAX .segment("CLI").start - LOAD

.macro place seg, field
    .ALIGN 256
    .LOG seg, " at ", .hex(LOAD + .PC)
    .WRITE WORD LOAD + .PC AT .symbol("system::" + field) - LOAD
    .WRITE SEGMENT seg
.end

.WRITE SEGMENT "LOADER"
place "STUB", "t_stub"
place "RUNTIME", "t_runtime"
place "CLI", "t_cli"
place "LISTER", "t_lister"
.ALIGN 256                      # the installer copies the lister's last full page

.FOR s OF .UNWRITTEN_SEGMENTS
    .IF s.name != "STUBDATA" && s.name != "WORKSPACE"  # reserved memory
        .ERROR "segment ", s.name, " isn't in the file"
    .END
.END
