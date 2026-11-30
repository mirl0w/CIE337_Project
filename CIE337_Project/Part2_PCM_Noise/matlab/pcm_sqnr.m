% PCM_SQNR  End-to-end PCM (Part I chain) over AWGN. Output SNR vs Eb/N0
% for several word lengths n = log2(L), uniform quantizer, polar NRZ.
clear; close all; rng(2);
fm = 10; fs = 40; T = 1; mp = 5; fc = 1200; Nsb = 20; A = 1;
msrc = @(t) 5*cos(2*pi*10*t);  t = 0:1/fc:T-1/fc;  m = msrc(t);
EbN0 = 0:1:14;  nlist = [3 4 6 8];  trials = 200;
snr = zeros(numel(nlist), numel(EbN0));
for a = 1:numel(nlist)
  L = 2^nlist(a);
  [ts, ms] = sampler(msrc, fs, T);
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
legend(arrayfun(@(n) sprintf('n = %d bits',n), nlist, 'uni', 0), 'Location','southeast');
title('End-to-end PCM output SNR over AWGN (polar NRZ, f_s = 40 Hz)');
saveas(gcf,'P2_fig_snr.png');
save('snr_results.mat','EbN0','nlist','snr');
