
#ifndef EZ80NEO_H
#define EZ80NEO_H

extern void neo_initPorts();
extern void neo_setPixel(uint8_t x,uint8_t red,uint8_t green,uint8_t blue);
extern void neo_plotPixel(uint8_t x,uint8_t y,uint8_t red,uint8_t green,uint8_t blue);
extern void neo_setNeoLength(uint8_t length);
extern void neo_updateStrip(void);
extern void neo_updateMatrix(uint8_t transpose);
extern void neo_fill(uint8_t red,uint8_t green,uint8_t blue);

#endif
