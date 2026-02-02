;	ASM code library to control WS2812B 'neo-pixels'
;	can be used for single strip/rings, or square matrix of 8x8 size

	.global _neo_initPorts			; for all types
	.global _neo_setPixel			; set single pixel on a string
	.global _neo_plotPixel			; plot a pixel on a matrix
	.global _neo_setNeoLength		; set length of a string
	.global _neo_updateStrip		; send updated data to strip of neo-pixels
	.global _neo_updateMatrix		; send updated data to matrix of neo-pixels
									; takes argument of 0 or 1 if zigzag layout
	.global _neo_fill				; fill all pixels with given colour

	.assume ADL=1
	.text

; ---------------------------------------------

_neo_initPorts:
	; port C registers
	ld a, 0
	out0 (158), a 	; $9E set DR of all port C to 0 default
	ld a, $0
	out0 (159), a 	; $9F set DDR of all port C to 0
	ld a, $0
	out0 (160), a  	; $A0 set ALT1 of all port C to 0
	ld a, $0
	out0 (161), a  	; $A1 set ALT2 of all port C to 0
	ret

; ---------------------------------------------

_neo_setNeoLength:
	push ix 			; push ix onto the stack and allocate local frame
	ld ix, 0 			;	
	add ix, sp 			; set ix to sp
	ld de, (ix+6) 			; get first variable and load onto register de

	ld a, e 			; get low byte of value passed in
	ld (strip_length), a 		; store length

	ld sp, ix 			; set sp to ix
	pop ix 				; restore ix from stack
	ret 				; return

; ---------------------------------------------

_neo_plotPixel:
	; takes X, Y, R, G, B

	push ix 			; push ix onto the stack and allocate local frame
	ld ix, 0 			;	
	add ix, sp 			; set ix to sp

	ld de, (ix+6) 			; get first variable and load onto register de
	ld c, e  			; c is X

	ld de, (ix+9) 			; get RED
	ld b, e  			; b is Y

	ld de, (ix+12) 			; get GREEN
	ld a, e 
	ld (plot_r), a

	ld de, (ix+15) 			; get BLUE
	ld a, e 
	ld (plot_g), a

	ld de, (ix+18) 			; get BLUE
	ld a, e 
	ld (plot_b), a


	; find offset to plot pixel

	ld a, c
	sla a
	sla a
	sla a				; times by 8
	ld c, a
	add a, c  
	add a, c  			; time A by 3

	add a, b
	add a, b
	add a, b  			; add 3 * X

	ld hl, display_data 		; our display memory
	ld de, 0 
	ld e, a 
	add hl, de 			; set start of memory location for RGB


	; now set the pixel data
	; note that RGB is now GRB

	ld a, (plot_g)
	ld (hl), a 
	inc hl

	ld a, (plot_r)
	ld (hl), a 
	inc hl

	ld a, (plot_b)
	ld (hl), a 


	ld sp, ix 			; set sp to ix
	pop ix 				; restore ix from stack
	ret 				; return

	ret

; ---------------------------------------------

_neo_setPixel:
	push ix 			; push ix onto the stack and allocate local frame
	ld ix, 0 			;	
	add ix, sp 			; set ix to sp
	ld de, (ix+6) 			; get first variable and load onto register de

	ld c, e

	ld de, (ix+9) 			; get RED
	ld a, e 
	ld (plot_r), a

	ld de, (ix+12) 			; get GREEN
	ld a, e 
	ld (plot_g), a

	ld de, (ix+15) 			; get BLUE
	ld a, e 
	ld (plot_b), a

	;	take c as pixel number to set, and plot_r, plot_g, plot_b as colours

	ld hl, display_data 		; our display memory

	ld a, c

	add a, c
	add a, c  			; add 3 * X

	ld bc, 0 
	ld c, a 
	add hl, bc 			; set start of memory location for RGB is now HL

	; note that RGB is now GRB
	ld a, (plot_g)
	ld (hl), a 
	inc hl

	ld a, (plot_r)
	ld (hl), a 
	inc hl

	ld a, (plot_b)
	ld (hl), a 




	ld sp, ix 			; set sp to ix
	pop ix 				; restore ix from stack
	ret 				; return

; ---------------------------------------------

_neo_fill:
	push ix 			; push ix onto the stack and allocate local frame
	ld ix, 0 			;	
	add ix, sp 			; set ix to sp


	ld de, (ix+6) 			; get RED
	ld a, e 
	ld (plot_r), a

	ld de, (ix+9) 			; get GREEN
	ld a, e 
	ld (plot_g), a

	ld de, (ix+12) 			; get BLUE
	ld a, e 
	ld (plot_b), a


	ld hl, display_data
	ld a, (strip_length)
	ld b, a 


fillLoop:

	ld a, (plot_g)
	ld (hl), a 
	inc hl 

	ld a, (plot_r)
	ld (hl), a 
	inc hl 

	ld a, (plot_b)
	ld (hl), a 
	inc hl 

	djnz fillLoop


	ld sp, ix 			; set sp to ix
	pop ix 				; restore ix from stack
	ret

; ---------------------------------------------

_neo_updateMatrix:

	push ix 			; push ix onto the stack and allocate local frame
	ld ix, 0 			;	
	add ix, sp 			; set ix to sp


	ld de, (ix+6) 			; get first variable - 0 or 1 
	ld a, e 
	cp 0 				; do we need to transpose to zigzap or not?
	jr z, doPlain			; if 0 then don't transpose, else make zigzag

doZigzag:
	call makeZigzag 		; make zigzag data from display data
	ld hl, zigzag_data		; location of pixel data to send
	jr  do_update			; ---->


doPlain:	

	ld hl, display_data		; location of plain pixel data to send
	jr  do_update			; ---->

; ---------------------------------------------

_neo_updateStrip:

	push ix 			; push ix onto the stack and allocate local frame
	ld ix, 0 			;	
	add ix, sp 			; set ix to sp


	ld hl, display_data		; location of pixel data to send

; ------- >

do_update:
	ld a, (strip_length)		; need a number of pixels to send, 64 is default
	ld c, a				; C is counter for pixels

	di  				; disable interrupts so nothing affects timings 

pixelLoop:
	ld b, 3				; going to do 3 bytes, B is counter

byteLoop:
	push bc 			; store 8 byte counter
	ld a, (hl)			; grab first byte
	inc hl				; move to next position ready
	ld b, 8				; going to do 8 bits

bitLoop:
	push af				; store A as it will get destoyed in IO routines
	bit 7, a 			; check if we need to send a 0 or a 1
	jr nz, send1			; if set then do the send1
	jr send0			; 	else do the send0

endSend:
	pop af				; get A back
	RLCA 				; rotate bits around in A so we always test bit 7

	djnz bitLoop			; go round 8 BITS until done

	pop bc 				; get our 8 byte counter back
	djnz byteLoop			; go round 3 BYTES until done

	dec c 				; dec our pixel counter
	ld a, c 			; put pixel counter into A
	cp 0				; check if we reached zero
	jp nz, pixelLoop		; if not, loop round to next neo pixel, else we are done

	ei  				; enable interrupts

	ld sp, ix 			; set sp to ix
	pop ix 				; restore ix from stack

	ret 				; and return


send0:
	ld a, 255			; full set of pins HIGH, we could just do 128, or 10000000b
	out0 ($9E), a 			; set DR of register to 1
	nop 
	nop 				; short wait for a 0


	ld a, 0				; set all outputs LOW
	out0 ($9E), a 			; set DR of register to 0
	nop 
	nop 
	nop 
	nop 
	nop 
	nop 
	nop 
	nop 
	nop 				; longer wait of 0 to end
	
	jr endSend			; back into the counter loop

send1:

	ld a, 255			; full set of pins HIGH, we could just do 128, or 10000000b
	out0 ($9E), a 			; set DR of register to 1
	nop 
	nop 
	nop 
	nop 
	nop 
	nop 
	nop 
	nop 
	nop 				; longer wait for a 1

	ld a, 0				; set all outputs LOW
	out0 ($9E), a 			; set DR of register to 0
	nop 
	nop 
	nop 				; short wait of 0 to end

	jr endSend			; back into the counter loop



; ---------------------------------------------


makeZigzag:

; just doing quick copy to test...

	ld hl, display_data		; source
	ld de, zigzag_data		; destination
	ld bc, 192			; number to move
	ldir				; shift bytes to new location


;	now do it, need to do it 4 times every other line


	ld hl, display_data		; source
	ld de, zigzag_data		; destination
	call nextLineDE 			; move along one line
	dec de
	dec de
	dec de

	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes


	ld hl, display_data		; source
	ld de, zigzag_data		; destination
	call nextLineHL			; move along one line
	call nextLineHL			; move along one line
	call nextLineDE 			; move along one line
	call nextLineDE 			; move along one line
	call nextLineDE 			; move along one line
	dec de
	dec de
	dec de

	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes


	ld hl, display_data		; source
	ld de, zigzag_data		; destination
	call nextLineHL			; move along one line
	call nextLineHL			; move along one line
	call nextLineHL			; move along one line
	call nextLineHL			; move along one line

	call nextLineDE 			; move along one line
	call nextLineDE 			; move along one line
	call nextLineDE 			; move along one line
	call nextLineDE 			; move along one line
	call nextLineDE 			; move along one line
	dec de
	dec de
	dec de

	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes

	ld hl, display_data		; source
	ld de, zigzag_data		; destination
	call nextLineHL			; move along one line
	call nextLineHL			; move along one line
	call nextLineHL			; move along one line
	call nextLineHL			; move along one line
	call nextLineHL			; move along one line
	call nextLineHL			; move along one line

	call nextLineDE 			; move along one line
	call nextLineDE 			; move along one line
	call nextLineDE 			; move along one line
	call nextLineDE 			; move along one line
	call nextLineDE 			; move along one line
	call nextLineDE 			; move along one line
	call nextLineDE 			; move along one line
	dec de
	dec de
	dec de

	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes
	call shift3bytes


	ret


shift3bytes:
	ld bc, 3			; number to move
	ldir				; shift bytes to new location

	dec de 
	dec de 
	dec de 				; prep for next round

	dec de 
	dec de 
	dec de 				; prep for next round
	
	ret


nextLineHL:
	inc hl
	inc hl
	inc hl
	inc hl
	inc hl
	inc hl
	inc hl
	inc hl

	inc hl
	inc hl
	inc hl
	inc hl
	inc hl
	inc hl
	inc hl
	inc hl

	inc hl
	inc hl
	inc hl
	inc hl
	inc hl
	inc hl
	inc hl
	inc hl

	ret

nextLineDE:
	inc de
	inc de
	inc de
	inc de
	inc de
	inc de
	inc de
	inc de

	inc de
	inc de
	inc de
	inc de
	inc de
	inc de
	inc de
	inc de

	inc de
	inc de
	inc de
	inc de
	inc de
	inc de
	inc de
	inc de

	ret


; ---------------------------------------------
;
;	DATA stored here
;
; ---------------------------------------------

; store pixel colour to plot here
plot_r:	.db 0 
plot_g:	.db 0
plot_b:	.db 0

strip_length: 
	.db 64				; default length in pixels, can be set 1-> 64

display_data:
	.ds 192				; default length 64 x 3 = 192

zigzag_data:
	.ds 192

; ---------------------------------------------
;
;	END
;
; ---------------------------------------------

end
