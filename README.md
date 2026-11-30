# CIE 337 Final Project

```
CIE337_Project/
├── Part1_PCM_Simulator/
│   ├── matlab/            sampler, quantizer, dequantize, encoder, decoder,
│   │                      reconstruction_filter, run_case, main_project  (run main_project.m)
│   ├── figures/           5 figures x 4 test cases
│   └── CIE337_Part1_Report.pdf
└── Part2_PCM_Noise/
    ├── matlab/            Part I functions + add_awgn, Qfunc, pcm_ber, pcm_sqnr_theory,
    │                      pcm_sqnr, pcm_waveforms_noise  (run main_part2.m)
    ├── figures/
    ├── hardware/          arduino_tx.ino, arduino_rx.ino, block_diagram.png, README_hardware.md
    └── CIE337_Part2_Report.pdf   (5 pages, limit is 12)
```

Part II topic: PCM over an AWGN channel (Part I chain + noise + hardware link).
Change the topic only if your team already registered a different one.

Verified: all MATLAB code ran in GNU Octave 8 (not MATLAB itself); figures and numbers in the reports come from those runs.
Not verified: the Arduino sketches and the hardware design (not compiled or built); the hardware measurement table in the Part II report is empty on purpose.
Fill in team names/IDs/date on both report covers.
