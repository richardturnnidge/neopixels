// Example of calling an external ASM function
// to control neopixel port C bit 7
// and keyboard routines
// Richard Turnnidge Oct 2025

// connect: 
// +ve to +3.3v (pin 34 of AL2)
// ground to GND (pin 33 of AL2)
// data to pin port C bit 7 (pin 24 of AL2)

#include <stdlib.h>
#include <stdint.h>
#include <stdio.h>
#include <agon/vdp.h>
#include <agon/timer.h>

#include "ez80neo.h"


#define CHECK_BIT(var,pos) ((var>>pos) & 1)

uint8_t pixelNum = 0;										// define variables
uint8_t stripLength = 30;
uint8_t brightness = 160;

void movePixel();

int main(void)
{
	neo_setNeoLength(stripLength);						// length of our pixel strip
	neo_initPorts();									// setup io ports
	neo_fill(0,0,0);									// set all pixels to RGB 0
	neo_updateStrip();									// update the strip

	vdp_cls();											// clear the screen
    printf("AgonDev Neo Pixel strip example\n\n");	// print title caption
    printf("Press ESC to exit\n\n");

    while(1){											// loop forever
		
    	uint8_t k = vdp_getKeyMap( 0x0E );				// ESC key row
    	if (CHECK_BIT(k, 0)){							// bit 0 is ESC bit
    		break;
    	} else {
    		movePixel();								// move pixel along 1
    		delay(100);									// short delay so not too fast
    	}
	}

	uint8_t k = vdp_getKeyCode();						// get key pressed code, or 0 for none
	printf("\n\n%d",k);									// print last key code, should be 27 for ESC
    printf("\n\n");										// move down a few lines when exiting

	vdp_waitKeyUp();									// wait until no keys pressed 
	neo_fill(255,128,0);								// set all pixels to something nice
	neo_updateStrip();									// update the strip	
			
	printf("Press another key...\n\n");					// tell user what to do
										
	vdp_waitKeyDown();									// wait until no keys pressed

	neo_fill(0,0,0);									// set all pixels to 0
	neo_updateStrip();									// update the strip

	vdp_waitKeyUp();									// wait until no keys pressed 
	return 0; 											// return to MOS
}


void movePixel(void){
	neo_fill(0,0,0);										// set all pixels to 0
	neo_setPixel(pixelNum, brightness, brightness, brightness);	// set single pixel to values given
	neo_updateStrip();										// update the strip	
	pixelNum ++;
	if (pixelNum >= stripLength){
		pixelNum=0;
	}
}







