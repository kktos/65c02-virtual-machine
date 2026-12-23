import { labels_applesoft } from "./labels.applesoft";
import { labels_graphics } from "./labels.graphics";
import { labels_system } from "./labels.system";

export const initRoutine = `
;
; Apple 2e init script
; its routines are in the init namespace (init::name)
; run once on machine load; useless afterwards
; visible here for reference
;

	; clear console
	cls

	; load Apple 2e system symbols
	routine init::define_labels
		${labels_system}
		${labels_graphics}
		${labels_applesoft}
	end

	&init::define_labels

	; routine whileBody
	; 	print "$"+hex($2000 + int(a/64)*$28 + int(a%8)*$400 + ((a/8)&7)*$80), "line"+a  |> buf push temp
	; 	a=a+1
	; end
	; routine graphics
	; 	regs save
	; 	a=0
	; 	while a<191 do &whileBody |> nop
	; 	reg restore
	; end
	; do graphics

	; define a string at $FF0A where the machine name is stored
	; Apple //e
	da $FF0A 9

	; labels are search first in x, then y, etc
	SCOPEPATH "main" "io" "rom"

	; define a virtual register for BANKSEL ($C073)
	vr BR BANKSEL byte rw

	; set console font to Apple //e 40cols font ;)
	font "PRINTCHAR21"

	printmd "|  **Apple //e**  |<br>|:-----------:|"

	;printmd "![alt text](https://github.com/adam-p/markdown-here/raw/master/src/common/images/icon48.png 'Logo Title Text 1')"

	routine init::hd @from @to
	  ; routine to dump hex bytes without addresses
	  hd @from @to |> tr text |> sed //.+?:\\s*((?:[0-9A-F]{2} )+)\\s+.+// "$1"
	end

	; routine uses by xref, for instance, to goto to addr on click on the link
	routine init::disasm_at @addr @wantMem
		IF @wantMem==0 dv @addr |> nop
		IF @wantMem m1 @addr |> nop
	end

routine init::drawChar @char @xPos @yPos
	if @char==32 then return
	pc= $b49d + (@char - 65) * 8
	mem[$2000 + val("line"+(@yPos+6)) + @xPos]= mem[pc+0]
	mem[$2000 + val("line"+(@yPos+5)) + @xPos]= mem[pc+1]
	mem[$2000 + val("line"+(@yPos+4)) + @xPos]= mem[pc+2]
	mem[$2000 + val("line"+(@yPos+3)) + @xPos]= mem[pc+3]
	mem[$2000 + val("line"+(@yPos+2)) + @xPos]= mem[pc+5]
	mem[$2000 + val("line"+(@yPos+1)) + @xPos]= mem[pc+6]
	mem[$2000 + val("line"+(@yPos+0)) + @xPos]= mem[pc+7]
	refresh
end

routine init::drawString @text @xPos @yPos
	regs save
	a=$ff
	while inc(a)<len(@text) do &init::drawChar asc(substr(@text,a)) @xPos+a @yPos |> nop
	reg restore
end

routine init::test
	asm $300 show
	:id 	.equ 64+1

			lda KBD
			bmi :exit
			clc
			lda #:id
		:exit
			rts
	.
end

; The video card's console at power on (docs/apple2/VIDEOCARD.md, The console at power on): with the card in a slot,
; the //e's output is the card's console without PR#n. Two hooks, the card's slot in their command. The slots change
; at a power on, which runs this again: the hooks set again with the slot. A hook turned OFF stays off (at the next
; loads too, its slot kept up to date); BC sets it back at the next load.
; Last in the script: without the card, the hooks an earlier load set are removed and the script ends here.
if slot("videocard")==0 then bc $FE93 |> nop
if slot("videocard")==0 then bcr $BE10 |> nop
if slot("videocard")==0 then return

routine vc::init

	routine vc::setvid @slot
		; SETVID ($FE93, the reset's, DOS 3.3's at its boot): its LDA #$00 made LDA #slot, a PR#n
		A=@slot
		PC=$FE95
	end
	routine vc::basic_sys @slot
		; BASIC.SYSTEM's PR#0 vector (its global page, $BE10) at the card, while it holds COUT1 ($FDF0)
		if mem[$BE10]==$F0 && mem[$BE11]==$FD then &vc::pr0 @slot
	end
	routine vc::pr0 @slot
		mem[$BE10]=0
		mem[$BE11]=$C0+@slot
	end
	; each hook set with the slot, then off again if it was (@state: HOOK's)
	routine vc::hook_setvid @slot @state
		on pc $FE93 do &vc::setvid @slot |> nop
		if @state==2 then off pc $FE93 |> nop
	end
	routine vc::hook_basic_sys @slot @state
		on read $BE10 do &vc::basic_sys @slot |> nop
		if @state==2 then off read $BE10 |> nop
	end

	&vc::hook_setvid slot("videocard") hook("pc",$FE93)
	&vc::hook_basic_sys slot("videocard") hook("read",$BE10)

	; the console's state: SETVID's hook (OFF pc $FE93 / ON pc $FE93)
	if hook("pc",$FE93)==1 then print "Video card console ON, slot " + slot("videocard")
	if hook("pc",$FE93)==2 then print "Video card console OFF, slot " + slot("videocard")

end

&vc::init

`;
