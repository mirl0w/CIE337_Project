// PCM transmitter (Arduino UNO, ATmega328P)
// A0 : analog input, 0-5 V (m(t) = 2.5 V offset + up to +/-2.5 V)
// D8 : serial PCM data (NRZ logic, MSB first)   D9 : bit clock   D10 : frame sync
// n = 4 bits/sample (L = 16), bit rate Rb = 16 kbit/s, fs = Rb/4 = 4 kHz
// Truncating the 10-bit ADC reading to its top 4 bits = uniform mid-rise quantizer.
volatile uint8_t word = 0;      // latest 4-bit sample (from the main loop)
volatile uint8_t cur = 0;       // word currently being sent
volatile uint8_t bitIdx = 0;    // 0..3
volatile uint8_t phase = 0;     // two ISR calls per bit (clock high, clock low)

ISR(TIMER1_COMPA_vect) {        // fires at 32 kHz
  if (phase == 0) {
    if (bitIdx == 0) cur = word;                  // latch a new sample (sampling instant)
    uint8_t b = (cur >> (3 - bitIdx)) & 1;
    uint8_t p = PORTB & ~0b111;
    p |= b;                                       // D8  = data
    p |= 0b010;                                   // D9  = clock high
    if (bitIdx == 0) p |= 0b100;                  // D10 = frame sync
    PORTB = p;
    phase = 1;
  } else {
    PORTB &= ~0b010;                              // clock low (RX reads on this edge)
    phase = 0;
    bitIdx = (bitIdx + 1) & 3;
  }
}

void setup() {
  DDRB |= 0b111;                                  // D8, D9, D10 outputs
  ADCSRA = (ADCSRA & ~0b111) | 0b100;             // ADC prescaler 16 -> ~16 us/conversion
  cli();
  TCCR1A = 0; TCCR1B = (1 << WGM12) | (1 << CS10); // CTC, no prescaler
  OCR1A = 499;                                    // 16 MHz / 500 = 32 kHz
  TIMSK1 = (1 << OCIE1A);
  sei();
}

void loop() {
  word = analogRead(A0) >> 6;                     // top 4 bits of the 10-bit reading
}
