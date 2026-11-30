% PCM_BER  Bit error rate of unipolar NRZ, polar NRZ and Manchester over AWGN
% (simulation vs theory). Detection = integrate-and-dump (matched filter).
clear; close all; rng(1);
L = 8; fs = 1000; Nsb = 20; A = 1;
EbN0 = 0:2:12;  types = {'unipolar','polar','manchester'};
Ns = 20000;                                % random PCM words per point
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
e = 10.^(EbN0/10);  th_pol = Qfunc(sqrt(2*e));  th_uni = Qfunc(sqrt(e));
figure; semilogy(EbN0, max(ber(1,:),1e-6),'ro-', EbN0, max(ber(2,:),1e-6),'bs-', ...
   EbN0, max(ber(3,:),1e-6),'g^-', EbN0, th_uni,'r--', EbN0, th_pol,'b--'); grid on;
xlabel('E_b/N_0 (dB)'); ylabel('BER'); ylim([1e-5 1]);
legend('Unipolar NRZ (sim)','Polar NRZ (sim)','Manchester (sim)', ...
       'Q(sqrt(E_b/N_0)) unipolar','Q(sqrt(2E_b/N_0)) polar/Manchester','Location','southwest');
title('PCM line codes over AWGN: BER vs E_b/N_0');
saveas(gcf,'P2_fig_ber.png');
save('ber_results.mat','EbN0','ber');
