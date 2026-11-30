% MAIN_PROJECT  CIE 337 Part I - PCM system simulator (driver script)
clear; clc; close all;
mode = input('Run (1) the 4 test cases, or (2) custom parameters? [1/2]: ');

if mode == 1
    % columns: fs, mu, L, mp, encoder
    C = { 40,   0,  8, 5, 'unipolar';
          20,   0, 32, 5, 'polar';
          20, 100, 32, 5, 'manchester';
          15,   0, 16, 5, 'unipolar' };
    msrc = @(t) 5*cos(2*pi*10*t);
    for c = 1:4
        qt = 'uniform'; if C{c,2} > 0, qt = 'mulaw'; end
        run_case(msrc, C{c,1}, qt, C{c,2}, C{c,3}, C{c,4}, C{c,5}, sprintf('Case%d',c));
    end
else
    s = input('m(t) as an expression in t [default 5*cos(2*pi*10*t)]: ','s');
    if isempty(s), s = '5*cos(2*pi*10*t)'; end
    msrc = str2func(['@(t) ' s]);
    fs = input('Sampling frequency fs (Hz): ');
    mu = input('mu (0 = uniform mid-rise, >0 = mu-law): ');
    L  = input('Number of levels L (power of 2): ');
    mp = input('Peak quantization level mp: ');
    e  = input('Encoder: 1 = Unipolar NRZ, 2 = Polar NRZ, 3 = Manchester: ');
    names = {'unipolar','polar','manchester'};
    qt = 'uniform'; if mu > 0, qt = 'mulaw'; end
    run_case(msrc, fs, qt, mu, L, mp, names{e}, 'Custom');
end
