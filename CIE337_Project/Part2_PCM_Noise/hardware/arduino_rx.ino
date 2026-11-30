// PCM receiver (Arduino UNO, ATmega328P)
// D2 : bit clock (INT0, from TX D9)   D3 : frame sync (from TX D10)
// D4 : received data (output of the comparator, after the noisy channel)
// D8..D11 : 4-bit R-2R DAC (D8 = LSB)  ->  reconstruction low-pass filter
volatile uint8_t acc = 0, cnt = 0;

ISR(INT0_vect) {                                  // falling clock edge = mid-bit
  uint8_t b = (PIND >> 4) & 1;                    // D4
  if ((PIND >> 3) & 1) { acc = 0; cnt = 0; }      // D3 high -> first bit of a word
  acc = (acc << 1) | b;
  if (++cnt == 4) {
    PORTB = (PORTB & 0xF0) | (acc & 0x0F);        // update the DAC
    cnt = 0;
  }
}

void setup() {
  DDRB |= 0x0F;                                   // D8..D11 outputs (DAC)
  DDRD &= ~((1 << 2) | (1 << 3) | (1 << 4));      // D2, D3, D4 inputs
  EICRA = (1 << ISC01);                           // INT0 on falling edge
  EIMSK = (1 << INT0);
  sei();
}

void loop() {}
