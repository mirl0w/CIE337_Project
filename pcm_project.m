%% CIE 337 FINAL PROJECT - ALL IN ONE FILE
%  Part I : PCM simulator (sampler, quantizer, encoder, decoder, reconstruction filter)
%  Part II: PCM over an AWGN channel (BER and SNR experiments)
%  Just edit the SETTINGS below and press the green Run button.
%  (Needs MATLAB R2016b or newer: functions live at the end of this file.)
clear; clc; close all;

%% ============================ SETTINGS ============================
cfg.part     = 1;          % 1 = Part I (PCM simulator),  2 = Part II (noise experiments)

% ---- Part I ----
cfg.mode     = 'cases';    % 'cases'  = the 4 test cases of the assignment
                           % 'custom' = your own signal/parameters (below)
cfg.showCase = 1;          % test case to show on screen: 1..4 (0 = none, PNGs still saved)

cfg.custom.signal  = '5*cos(2*pi*10*t)';  % m(t), expression in t
cfg.custom.fs      = 40;                  % sampling frequency (Hz)
cfg.custom.mu      = 0;                   % 0 = uniform mid-rise, >0 = mu-law
cfg.custom.L       = 16;                  % levels (power of 2)
cfg.custom.mp      = 5;                   % peak quantization level
cfg.custom.encoder = 'polar';             % 'unipolar' | 'polar' | 'manchester'

% ---- Part II ----
cfg.experiment = 'all';    % 'ber' | 'snr_theory' | 'snr_chain' | 'waveforms' | 'all'
%% ==================================================================

if cfg.part == 1
    switch cfg.mode
        case 'cases'
            C = { 40,   0,  8, 5, 'unipolar';     % fs, mu, L, mp, encoder
                  20,   0, 32, 5, 'polar';
                  20, 100, 32, 5, 'manchester';
                  15,   0, 16, 5, 'unipolar' };
            msrc = @(t) 5*cos(2*pi*10*t);
            for c = 1:4
                before = findall(0,'type','figure');
                if c == cfg.showCase, set(0,'DefaultFigureVisible','on');
                else,                 set(0,'DefaultFigureVisible','off'); end
                qt = 'uniform'; if C{c,2} > 0, qt = 'mulaw'; end
                run_case(msrc, C{c,1}, qt, C{c,2}, C{c,3}, C{c,4}, C{c,5}, sprintf('Case%d',c));
                if c ~= cfg.showCase
                    close(setdiff(findall(0,'type','figure'), before));
                end
            end
            set(0,'DefaultFigureVisible','on');
        case 'custom'
            set(0,'DefaultFigureVisible','on');
            u = cfg.custom;
            msrc = str2func(['@(t) ' u.signal]);
            qt = 'uniform'; if u.mu > 0, qt = 'mulaw'; end
            run_case(msrc, u.fs, qt, u.mu, u.L, u.mp, u.encoder, 'Custom');
    end
else
    set(0,'DefaultFigureVisible','on');
    ex = cfg.experiment;
    if any(strcmp(ex,{'ber','all'})),        exp_ber();         end
    if any(strcmp(ex,{'snr_theory','all'})), exp_snr_theory();  end
    if any(strcmp(ex,{'snr_chain','all'})),  exp_snr_chain();   end
    if any(strcmp(ex,{'waveforms','all'})),  exp_waveforms();   end
end

%% ===== FUNCTIONS (must stay at the end of the file) =====

% ---------------- PART I BLOCKS ----------------
function [ts, ms] = sampler(m, fs, T)
% Ideal sampler: m is a function handle, fs sampling frequency, T window (s)
N  = floor(T*fs + 1e-9);
ts = (0:N-1)/fs;
ms = m(ts);
end

function [vq, idx, q] = quantizer(ms, type, L, mp, mu)
% Mid-rise quantizer, 'uniform' or 'mulaw'. idx = level indices 0..L-1
if nargin < 5, mu = 0; end
x = max(min(ms, mp), -mp);
if strcmpi(type,'mulaw') && mu > 0
    y = sign(x).*mp.*log(1 + mu*abs(x)/mp)./log(1 + mu);   % compressor
    type = 'mulaw';
else
    y = x; mu = 0; type = 'uniform';
end
delta = 2*mp/L;
idx = floor((y + mp)/delta);
idx = min(max(idx, 0), L-1);
vq  = dequantize(idx, L, mp, mu);
q = struct('type',type,'L',L,'mp',mp,'mu',mu,'delta',delta);
end

function vq = dequantize(idx, L, mp, mu)
% Level indices -> values (with mu-law expander if mu > 0)
yq = -mp + (idx + 0.5)*(2*mp/L);
if mu > 0
    vq = sign(yq).*(mp/mu).*((1 + mu).^(abs(yq)/mp) - 1);
else
    vq = yq;
end
end

function [wave, tw, bits, enc] = encoder(idx, L, type, fs, Nsb, A)
% Indices -> binary words -> line code ('unipolar','polar','manchester')
n = log2(L);
if n ~= round(n), error('L must be a power of 2.'); end
B    = mod(floor(idx(:) ./ 2.^(n-1:-1:0)), 2);   % N x n, MSB first
bits = reshape(B.', 1, []);
switch lower(type)
    case 'unipolar',   M = repmat(A*bits, Nsb, 1);
    case 'polar',      M = repmat(A*(2*bits-1), Nsb, 1);
    case 'manchester'
        h = Nsb/2;  f = A*(2*bits-1);
        M = [repmat(f, h, 1); repmat(-f, h, 1)];   % 1 = high->low
    otherwise, error('Unknown encoder type.');
end
wave = reshape(M, 1, []);
Rb = fs*n;  Tb = 1/Rb;
tw = (0:numel(wave)-1)*Tb/Nsb;
enc = struct('type',lower(type),'n',n,'Nsb',Nsb,'A',A,'Tb',Tb,'Rb',Rb);
end

function [vq_hat, idx_hat, bits_hat] = decoder(wave, enc, quant)
% Waveform -> bits (integrate-and-dump) -> indices -> quantized samples
Nb = numel(wave)/enc.Nsb;
M  = reshape(wave, enc.Nsb, Nb);
switch enc.type
    case 'unipolar',   b = mean(M,1) > enc.A/2;
    case 'polar',      b = mean(M,1) > 0;
    case 'manchester', h = enc.Nsb/2;  b = mean(M(1:h,:),1) > mean(M(h+1:end,:),1);
end
bits_hat = double(b);
B = reshape(bits_hat, enc.n, []).';
idx_hat = (B * (2.^(enc.n-1:-1:0)).').';
vq_hat = dequantize(idx_hat, quant.L, quant.mp, quant.mu);
end

function mr = reconstruction_filter(vq_hat, fs, t)
% Ideal low-pass filter (cutoff fs/2) = sinc interpolation on the grid t
N = numel(vq_hat);
x = fs*t(:).' - (0:N-1).';
S = ones(size(x));
nz = x ~= 0;
S(nz) = sin(pi*x(nz))./(pi*x(nz));
mr = vq_hat(:).' * S;
end

function res = run_case(msrc, fs, qtype, mu, L, mp, etype, tag)
% Runs the full chain once, makes the 5 required figures, saves them as PNG
T  = 1;  fc = 1200;  Nsb = 20;  A = 1;
t  = 0:1/fc:T-1/fc;
m  = msrc(t);
[ts, ms]            = sampler(msrc, fs, T);
[vq, idx, q]        = quantizer(ms, qtype, L, mp, mu);
[wave, tw, ~, enc]  = encoder(idx, L, etype, fs, Nsb, A);
[vq_hat, idx_hat, ~] = decoder(wave, enc, q);
mr = reconstruction_filter(vq_hat, fs, t);

figs(1)=figure('Name',[tag ' - source & sampled']);
plot(t, m, 'b'); hold on; stem(ts, ms, 'r', 'filled'); grid on;
xlabel('t (s)'); ylabel('Amplitude'); legend('m(t)','sampled');
title(sprintf('%s: source and sampled signal (f_s = %g Hz)', tag, fs));

figs(2)=figure('Name',[tag ' - sampled & quantized']);
stem(ts, ms, 'r'); hold on; stairs(ts, vq, 'k', 'LineWidth', 1.2);
stem(ts, vq, 'k', 'filled'); grid on;
xlabel('t (s)'); ylabel('Amplitude'); legend('sampled','quantized (staircase)','quantized');
title(sprintf('%s: sampled and quantized (%s, L = %d, \\mu = %g)', tag, q.type, L, mu));

figs(3)=figure('Name',[tag ' - encoder output']);
stairs(tw, wave, 'b'); grid on; ylim([min(wave)-0.3*A, max(wave)+0.3*A]);
xlabel('t (s)'); ylabel('Amplitude');
title(sprintf('%s: encoder output (%s), R_b = %g bit/s', tag, enc.type, enc.Rb));

figs(4)=figure('Name',[tag ' - source & destination']);
plot(t, m, 'b'); hold on; plot(t, mr, 'r--'); grid on;
xlabel('t (s)'); ylabel('Amplitude'); legend('source m(t)','destination output');
title(sprintf('%s: source and destination output', tag));

Nf = numel(t);  f = (-Nf/2:Nf/2-1)*fc/Nf;
xs = zeros(size(t));  xs(round(ts*fc)+1) = ms;
X  = abs(fftshift(fft(m )))/Nf;
Xs = abs(fftshift(fft(xs)))/Nf*(fc/fs);
Xr = abs(fftshift(fft(mr)))/Nf;
fl = [-2.5*fs 2.5*fs];
figs(5)=figure('Name',[tag ' - spectra']);
subplot(3,1,1); plot(f,X ); xlim(fl); grid on; title('Source |M(f)|');
subplot(3,1,2); plot(f,Xs); xlim(fl); grid on; title('Sampled signal |M_s(f)|');
subplot(3,1,3); plot(f,Xr); xlim(fl); grid on; title('Destination output |M_o(f)|');
xlabel('f (Hz)');

for k = 1:5, saveas(figs(k), sprintf('%s_fig%d.png', tag, k)); end
res.bit_errors = sum(idx ~= idx_hat);
res.sqnr_dB    = 10*log10(mean(ms.^2)/mean((ms-vq).^2));
res.mse        = mean((m-mr).^2);
fprintf('%s: bit-index errors = %d, SQNR = %.2f dB, MSE(source,dest) = %.4g\n', ...
    tag, res.bit_errors, res.sqnr_dB, res.mse);
end

% ---------------- PART II: NOISE ----------------
function y = add_awgn(wave, enc, EbN0_dB)
% Adds white Gaussian noise so that Eb/N0 = EbN0_dB.
% Eb = A^2*Tb/2 (unipolar), A^2*Tb (polar, Manchester); sigma^2 = N0/(2*dt)
dt = enc.Tb/enc.Nsb;
if strcmp(enc.type,'unipolar'), Eb = enc.A^2*enc.Tb/2; else, Eb = enc.A^2*enc.Tb; end
N0 = Eb/10^(EbN0_dB/10);
y = wave + sqrt(N0/(2*dt))*randn(size(wave));
end

function q = Qfn(x)
q = 0.5*erfc(x/sqrt(2));
end

function exp_ber()
% BER of unipolar / polar / Manchester over AWGN, simulation vs theory
rng(1);
L = 8; fs = 1000; Nsb = 20; A = 1;
EbN0 = 0:2:12;  types = {'unipolar','polar','manchester'};  Ns = 20000;
ber = zeros(numel(types), numel(EbN0));
for k = 1:numel(types)
  for i = 1:numel(EbN0)
    idx = randi([0 L-1], 1, Ns);
    [w, ~, bits, enc] = encoder(idx, L, types{k}, fs, Nsb, A);
    q = struct('L',L,'mp',1,'mu',0);
    y = add_awgn(w, enc, EbN0(i));
    [~, ~, bh] = decoder(y, enc, q);
    ber(k,i) = mean(bits ~= bh);
  end
end
e = 10.^(EbN0/10);
figure; semilogy(EbN0, max(ber(1,:),1e-6),'ro-', EbN0, max(ber(2,:),1e-6),'bs-', ...
   EbN0, max(ber(3,:),1e-6),'g^-', EbN0, Qfn(sqrt(e)),'r--', EbN0, Qfn(sqrt(2*e)),'b--'); grid on;
xlabel('E_b/N_0 (dB)'); ylabel('BER'); ylim([1e-5 1]);
legend('Unipolar NRZ (sim)','Polar NRZ (sim)','Manchester (sim)', ...
       'Q(sqrt(E_b/N_0)) unipolar','Q(sqrt(2E_b/N_0)) polar/Manchester','Location','southwest');
title('PCM line codes over AWGN: BER vs E_b/N_0');
saveas(gcf,'P2_fig_ber.png');
end

function exp_snr_theory()
% Sample-domain SNR vs Eb/N0: simulation vs theory
%   noise = Delta^2/12 + Pb*Delta^2*(4^n-1)/3,  Pb = Q(sqrt(2Eb/N0))
rng(4);
fs = 1000; T = 1; mp = 5; Nsb = 20; A = 1; msrc = @(t) 5*cos(2*pi*10*t);
nlist = [3 4 6 8];  EbN0 = 0:1:14;  trials = 10;
sim = zeros(numel(nlist), numel(EbN0));  th = sim;
[~, ms] = sampler(msrc, fs, T);  Pm = mean(ms.^2);
for a = 1:numel(nlist)
  n = nlist(a); L = 2^n; D = 2*mp/L;
  [~, idx, q] = quantizer(ms, 'uniform', L, mp, 0);
  [w, ~, ~, enc] = encoder(idx, L, 'polar', fs, Nsb, A);
  for i = 1:numel(EbN0)
    e = 0;
    for r = 1:trials
      y = add_awgn(w, enc, EbN0(i));
      [vh,~,~] = decoder(y, enc, q);
      e = e + mean((ms - vh).^2);
    end
    sim(a,i) = 10*log10(Pm/(e/trials));
    Pb = Qfn(sqrt(2*10^(EbN0(i)/10)));
    th(a,i)  = 10*log10(Pm/(D^2/12 + Pb*D^2*(4^n-1)/3));
  end
end
figure; plot(EbN0, sim', 'o'); hold on; plot(EbN0, th', '-'); grid on;
xlabel('E_b/N_0 (dB)'); ylabel('Sample-domain SNR (dB)');
title('PCM over AWGN: simulation (markers) vs theory (lines)');
legend(arrayfun(@(n) sprintf('n = %d',n), nlist, 'UniformOutput', false), 'Location','southeast');
saveas(gcf,'P2_fig_sqnr_theory.png');
end

function exp_snr_chain()
% Full chain (with reconstruction filter) output SNR vs Eb/N0
rng(2);
fs = 40; T = 1; mp = 5; fc = 1200; Nsb = 20; A = 1;
msrc = @(t) 5*cos(2*pi*10*t);  t = 0:1/fc:T-1/fc;  m = msrc(t);
EbN0 = 0:1:14;  nlist = [3 4 6 8];  trials = 200;
snr = zeros(numel(nlist), numel(EbN0));
[~, ms] = sampler(msrc, fs, T);
for a = 1:numel(nlist)
  L = 2^nlist(a);
  [~, idx, q] = quantizer(ms, 'uniform', L, mp, 0);
  [w, ~, ~, enc] = encoder(idx, L, 'polar', fs, Nsb, A);
  for i = 1:numel(EbN0)
    err = 0;
    for r = 1:trials
      y = add_awgn(w, enc, EbN0(i));
      [vh, ~, ~] = decoder(y, enc, q);
      mr = reconstruction_filter(vh, fs, t);
      err = err + mean((m-mr).^2);
    end
    snr(a,i) = 10*log10(mean(m.^2)/(err/trials));
  end
end
figure; plot(EbN0, snr', 'o-'); grid on;
xlabel('E_b/N_0 (dB)'); ylabel('Output SNR (dB)');
legend(arrayfun(@(n) sprintf('n = %d bits',n), nlist, 'UniformOutput', false), 'Location','southeast');
title('End-to-end PCM output SNR over AWGN (polar NRZ, f_s = 40 Hz)');
saveas(gcf,'P2_fig_snr.png');
end

function exp_waveforms()
% Waveforms: no noise, 10 dB, 4 dB (n = 4, polar NRZ)
rng(3);
fs = 40; T = 1; mp = 5; fc = 1200; Nsb = 20; A = 1; L = 16;
msrc = @(t) 5*cos(2*pi*10*t);  t = 0:1/fc:T-1/fc;  m = msrc(t);
[~, ms] = sampler(msrc, fs, T);
[~, idx, q] = quantizer(ms, 'uniform', L, mp, 0);
[w, tw, ~, enc] = encoder(idx, L, 'polar', fs, Nsb, A);
lv = [Inf 10 4];
figure;
for k = 1:3
  if isinf(lv(k)), y = w; else, y = add_awgn(w, enc, lv(k)); end
  [vh,~,~] = decoder(y, enc, q);  mr = reconstruction_filter(vh, fs, t);
  subplot(3,2,2*k-1); plot(tw, y); xlim([0 0.25]); grid on;
  if isinf(lv(k)), title('Channel output, no noise'); else, title(sprintf('Channel output, E_b/N_0 = %d dB', lv(k))); end
  subplot(3,2,2*k); plot(t, m, 'b', t, mr, 'r--'); grid on; title('Source (blue) vs destination (red)');
end
saveas(gcf,'P2_fig_waveforms.png');
end
