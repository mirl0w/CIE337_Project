# Issues to open

## 1. Run Part I code in MATLAB and verify the 4 test cases  `part1`

Run `Part1_PCM_Simulator/matlab/main_project.m` (option 1) in MATLAB. The code was only tested in GNU Octave.

- [ ] All 4 cases run without errors
- [ ] Bit errors = 0 in every case
- [ ] SQNR/MSE close to the report (15.05 / 30.10 / 17.35 / 21.07 dB)
- [ ] Try a custom signal and custom parameters (option 2)

## 2. Update Part I report with MATLAB-generated figures and check the case comments  `part1`

Regenerate the 20 figures in MATLAB, replace the PNGs in `Part1_PCM_Simulator/figures`, rebuild/edit the report, and re-read each case comment against the actual plots.

## 3. Fill in team names, IDs and date on the Part I report; print it  `part1`

Deliverable is in printed format: source codes of the 5 functions, main script, 5 figures x 4 cases, comments.

## 4. Package Part I electronic deliverables (.zip)  `part1`

Zip containing: the 5 function .m files, main script and helpers (`dequantize.m`, `run_case.m`), and the PDF report.

## 5. Confirm the Part II topic and team with the instructor  `part2`

Topic/team deadline was Nov 1, 2026. The draft uses PCM over AWGN. Confirm it matches what the team registered; teams must be 2-3 students.

## 6. Run Part II simulations in MATLAB (`main_part2.m`)  `part2`

Only tested in Octave. Check BER vs theory, SNR curves and waveforms; regenerate figures into `Part2_PCM_Noise/figures`.

## 7. Simulate the hardware design in Proteus or Tinkercad  `hardware`

Before wiring: simulate TX Arduino, level shaper, comparator, R-2R DAC and filters.

## 8. Compile and test the Arduino sketches  `hardware`

`hardware/arduino_tx.ino` and `arduino_rx.ino` have not been compiled. Check timer rate (32 kHz ISR), pins and the 4-bit word alignment with the frame sync.

## 9. Build transmitter: input offset, anti-alias LPF, TX Arduino, level shaper  `hardware`

See `hardware/README_hardware.md` for values. Unipolar (0/2.5 V) and polar (0/5 V) selectable by a switch.

## 10. Build channel and receiver: noise adder, LM393 comparator, RX Arduino, R-2R DAC, reconstruction LPF  `hardware`

Threshold trimmer at half the pulse amplitude; clock and frame sync wired directly TX to RX.

## 11. Calibrate the noise source and estimate Eb/N0  `hardware`

Measure noise rms and signal amplitude to relate the noise setting to Eb/N0 for the BER measurements.

## 12. Measure BER and capture waveforms; fill the measurement table  `hardware`

Fill Section 6 of the Part II report: noise level, encoder, error count / bits, scope screenshots. Do not report numbers that were not measured.

## 13. Add hardware results, photos and citations to the Part II report (max 12 pages)  `part2`

Current draft is 5 pages. Add circuit photos, schematic, scope screenshots, discussion of hardware vs simulation; cite every referenced work.

## 14. Package Part II electronic deliverables (.zip)  `part2`

Zip with the main script and all needed functions, plus the PDF report (12 single-sided pages max).

## 15. Prepare the final presentation slides  `presentation`

Presentation is 50% of the project grade: graphics, accuracy, clarity, audience participation. Cover PCM theory, simulations, noise analysis, hardware demo.

## 16. Rehearse the presentation and prepare Q&A  `presentation`

Likely questions: why polar beats unipolar by 3 dB, MSB error effect, aliasing in Case 4, why mu-law did worse in Case 3, hardware limits.

## 17. Clarify the planning deliverable (10% of the grade)  `planning`

The handout lists Planning (10%) without details. Ask the instructor what is required and add a task split/timeline for the team.
