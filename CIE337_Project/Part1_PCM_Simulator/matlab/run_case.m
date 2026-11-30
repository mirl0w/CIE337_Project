function res = run_case(msrc, fs, qtype, mu, L, mp, etype, tag)
% RUN_CASE  Runs the full PCM chain once and produces the 5 required figures.
T  = 1;            % observation window (s)
fc = 1200;         % fine grid rate emulating "continuous time" (Hz)
Nsb = 20;  A = 1;  % line-code samples per bit, pulse amplitude
t  = 0:1/fc:T-1/fc;
m  = msrc(t);

[ts, ms]        = sampler(msrc, fs, T);
[vq, idx, q]    = quantizer(ms, qtype, L, mp, mu);
[wave, tw, ~, enc] = encoder(idx, L, etype, fs, Nsb, A);
[vq_hat, idx_hat, ~] = decoder(wave, enc, q);
mr = reconstruction_filter(vq_hat, fs, t);

% ---- Figure 1: source + sampled
figs(1)=figure('Name',[tag ' - source & sampled']);
plot(t, m, 'b'); hold on; stem(ts, ms, 'r', 'filled'); grid on;
xlabel('t (s)'); ylabel('Amplitude'); legend('m(t)','sampled');
title(sprintf('%s: source and sampled signal (f_s = %g Hz)', tag, fs));
% ---- Figure 2: sampled + quantized
figs(2)=figure('Name',[tag ' - sampled & quantized']);
stem(ts, ms, 'r'); hold on; stairs(ts, vq, 'k', 'LineWidth', 1.2);
stem(ts, vq, 'k', 'filled'); grid on;
xlabel('t (s)'); ylabel('Amplitude'); legend('sampled','quantized (staircase)','quantized');
title(sprintf('%s: sampled and quantized (%s, L = %d, \\mu = %g)', tag, q.type, L, mu));
% ---- Figure 3: encoder output
figs(3)=figure('Name',[tag ' - encoder output']);
stairs(tw, wave, 'b'); grid on; ylim([min(wave)-0.3*A, max(wave)+0.3*A]);
xlabel('t (s)'); ylabel('Amplitude');
title(sprintf('%s: encoder output (%s), R_b = %g bit/s', tag, enc.type, enc.Rb));
% ---- Figure 4: source vs destination
figs(4)=figure('Name',[tag ' - source & destination']);
plot(t, m, 'b'); hold on; plot(t, mr, 'r--'); grid on;
xlabel('t (s)'); ylabel('Amplitude'); legend('source m(t)','destination output');
title(sprintf('%s: source and destination output', tag));
% ---- Figure 5: spectra
Nf = numel(t);  f = (-Nf/2:Nf/2-1)*fc/Nf;
xs = zeros(size(t));  xs(round(ts*fc)+1) = ms;
X  = abs(fftshift(fft(m )))/Nf;
Xs = abs(fftshift(fft(xs)))/Nf*(fc/fs);    % scaled so replicas match X
Xr = abs(fftshift(fft(mr)))/Nf;
fl = [-2.5*fs 2.5*fs];
figs(5)=figure('Name',[tag ' - spectra']);
subplot(3,1,1); plot(f,X ); xlim(fl); grid on; title('Source |M(f)|');
subplot(3,1,2); plot(f,Xs); xlim(fl); grid on; title('Sampled signal |M_s(f)|');
subplot(3,1,3); plot(f,Xr); xlim(fl); grid on; title('Destination output |M_o(f)|');
xlabel('f (Hz)');

% ---- save figures and print metrics
for k = 1:5, saveas(figs(k), sprintf('%s_fig%d.png', tag, k)); end

res.bit_errors = sum(idx ~= idx_hat);
res.sqnr_dB    = 10*log10(mean(ms.^2)/mean((ms-vq).^2));
res.mse        = mean((m-mr).^2);
fprintf('%s: bit-index errors = %d, SQNR = %.2f dB, MSE(source,dest) = %.4g\n', ...
    tag, res.bit_errors, res.sqnr_dB, res.mse);
end
