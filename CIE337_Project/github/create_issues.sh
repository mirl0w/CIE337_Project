#!/usr/bin/env bash
# Usage: cd into your cloned repo, copy the 'issues' folder next to this script, then run:  bash create_issues.sh
# Requires GitHub CLI (gh) logged in: gh auth login
set -e
gh label create part1 --color 0e8a16 --force
gh label create part2 --color 1d76db --force
gh label create hardware --color d93f0b --force
gh label create presentation --color 5319e7 --force
gh label create planning --color fbca04 --force
gh issue create --title "Run Part I code in MATLAB and verify the 4 test cases" --label part1 --body-file issues/01.md
gh issue create --title "Update Part I report with MATLAB-generated figures and check the case comments" --label part1 --body-file issues/02.md
gh issue create --title "Fill in team names, IDs and date on the Part I report; print it" --label part1 --body-file issues/03.md
gh issue create --title "Package Part I electronic deliverables (.zip)" --label part1 --body-file issues/04.md
gh issue create --title "Confirm the Part II topic and team with the instructor" --label part2 --body-file issues/05.md
gh issue create --title "Run Part II simulations in MATLAB (`main_part2.m`)" --label part2 --body-file issues/06.md
gh issue create --title "Simulate the hardware design in Proteus or Tinkercad" --label hardware --body-file issues/07.md
gh issue create --title "Compile and test the Arduino sketches" --label hardware --body-file issues/08.md
gh issue create --title "Build transmitter: input offset, anti-alias LPF, TX Arduino, level shaper" --label hardware --body-file issues/09.md
gh issue create --title "Build channel and receiver: noise adder, LM393 comparator, RX Arduino, R-2R DAC, reconstruction LPF" --label hardware --body-file issues/10.md
gh issue create --title "Calibrate the noise source and estimate Eb/N0" --label hardware --body-file issues/11.md
gh issue create --title "Measure BER and capture waveforms; fill the measurement table" --label hardware --body-file issues/12.md
gh issue create --title "Add hardware results, photos and citations to the Part II report (max 12 pages)" --label part2 --body-file issues/13.md
gh issue create --title "Package Part II electronic deliverables (.zip)" --label part2 --body-file issues/14.md
gh issue create --title "Prepare the final presentation slides" --label presentation --body-file issues/15.md
gh issue create --title "Rehearse the presentation and prepare Q&A" --label presentation --body-file issues/16.md
gh issue create --title "Clarify the planning deliverable (10% of the grade)" --label planning --body-file issues/17.md
