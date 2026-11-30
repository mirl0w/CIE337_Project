# Hardware implementation (PCM link, Arduino based)

Signal chain (see `block_diagram.png`):

m(t) -> anti-alias LPF -> [TX Arduino: ADC (sample+quantize 4 bit) + serial encoder] -> level shaper (unipolar / polar NRZ)
-> noise adder -> comparator -> [RX Arduino: decoder + R-2R DAC] -> reconstruction LPF -> output

| Block | Part / value | Note |
|---|---|---|
| Input offset + scaling | 2 x 10 kΩ divider from 5 V, 10 µF coupling cap | puts m(t) around 2.5 V, keep within 0-5 V |
| Anti-alias LPF | Sallen-Key, LM358, fc ≈ 1.6 kHz (unity gain, Q = 0.707: R = 10 kΩ, C1 = 14 nF (feedback), C2 = 7 nF (to ground)) | fs = 4 kHz, so keep f_m <= 1 kHz |
| Quantizer + encoder | Arduino UNO #1, `arduino_tx.ino` | n = 4, Rb = 16 kbit/s |
| Level shaper | polar NRZ: D8 direct (0 V / 5 V, threshold 2.5 V). Unipolar NRZ: 10 kΩ / 10 kΩ divider (0 V / 2.5 V, threshold 1.25 V) | SW1 selects |
| Noise adder | two 10 kΩ resistors into an LM358 buffer; noise from a function generator noise output or a reverse-biased 2N3904 base-emitter junction amplified by an LM358 | adjust noise amplitude to vary Eb/N0 |
| Detector | LM393 comparator, 10 kΩ pull-up, 10 kΩ trimmer sets the threshold at half the pulse amplitude | |
| Decoder + DAC | Arduino UNO #2, `arduino_rx.ino`; R-2R ladder 10 kΩ / 20 kΩ on D8-D11 | |
| Reconstruction LPF | Sallen-Key as above (fc ≈ 1.6 kHz; lower it to about f_m if the DAC steps are visible) | |

Bit clock and frame sync are wired directly from TX to RX (no clock recovery), so only the data line passes through the noisy channel.
Manchester coding was only simulated in MATLAB; the hardware link implements unipolar and polar NRZ.
Simulate in Proteus/Tinkercad before wiring. Pin numbers are in the sketch headers.

**Status: the sketches and component values are a design, not measured results. Compile and test them, then fill the measurements into the report (Section 6).**
