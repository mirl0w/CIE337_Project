% PCM_WAVEFORMS_NOISE  Time-domain view: noiseless vs noisy channel output
% and destination signal at several Eb/N0 values (n = 4, polar NRZ).
clear; close all; rng(3);
fs = 40; T = 1; mp = 5; fc = 1200; Nsb = 20; A = 1; L = 16;
msrc = @(t) 5*cos(2*pi*10*t);  t = 0:1/fc:T-1/fc;  m = msrc(t);
[ts, ms] = sampler(msrc, fs, T);
[~, idx, q] = quantizer(ms, 'uniform', L, mp, 0);
[w, tw, ~, enc] = encoder(idx, L, 'polar', fs, Nsb, A);
lv = [Inf 10 4];
figure;
for k = 1:3
  if isinf(lv(k)), y = w; else y = add_awgn(w, enc, lv(k)); end
  [vh,~,~] = decoder(y, enc, q);  mr = reconstruction_filter(vh, fs, t);
  subplot(3,2,2*k-1); plot(tw, y); xlim([0 0.25]); grid on;
  if isinf(lv(k)), title('Channel output, no noise'); else title(sprintf('Channel output, E_b/N_0 = %d dB', lv(k))); end
  subplot(3,2,2*k); plot(t, m, 'b', t, mr, 'r--'); grid on; title('Source (blue) vs destination (red)');
end
saveas(gcf,'P2_fig_waveforms.png');
