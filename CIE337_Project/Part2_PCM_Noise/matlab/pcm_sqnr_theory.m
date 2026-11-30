% PCM_SQNR_THEORY  Sample-domain SNR of PCM over AWGN: simulation vs theory.
%   noise power = Delta^2/12 (quantization) + Pb*Delta^2*(4^n-1)/3 (bit errors)
%   with Delta = 2*mp/2^n, Pb = Q(sqrt(2*Eb/N0)) for polar NRZ.
clear; close all; rng(4);
fs = 1000; T = 1; mp = 5; Nsb = 20; A = 1; msrc = @(t) 5*cos(2*pi*10*t);
nlist = [3 4 6 8];  EbN0 = 0:1:14;  trials = 10;
sim = zeros(numel(nlist), numel(EbN0));  th = sim;
[ts, ms] = sampler(msrc, fs, T);  Pm = mean(ms.^2);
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
    Pb = Qfunc(sqrt(2*10^(EbN0(i)/10)));
    th(a,i)  = 10*log10(Pm/(D^2/12 + Pb*D^2*(4^n-1)/3));
  end
end
figure; plot(EbN0, sim', 'o'); hold on; plot(EbN0, th', '-'); grid on;
xlabel('E_b/N_0 (dB)'); ylabel('Sample-domain SNR (dB)');
title('PCM over AWGN: simulation (markers) vs theory (lines)');
legend(arrayfun(@(n) sprintf('n = %d',n), nlist, 'uni', 0), 'Location','southeast');
saveas(gcf,'P2_fig_sqnr_theory.png');
