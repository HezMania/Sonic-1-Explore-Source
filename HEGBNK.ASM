; ===========================================================================
; HEGBNK.ASM
; ROM range 071354-07FFFF (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

		; SoundDriver starts at $71990 in all revisions, which amounts
		; to $62A bytes of padding for rev00 and $63C for rev01/rev02.
		; It appears to be placed in such a way that the sound driver
		; ends right on the $80000 mark in the ROM in all revisions.
		; From a technical standpoint, this padding serves no purpose.
		if PaddingOptimization=0
			if Revision=0
				dc.b	[$62A]$FF
			else
				dc.b	[$63C]$FF
			endif
		endif

SoundDriver:	include "s1.sounddriver.asm"

; end of 'ROM'
		even
EndOfRom:

		END

