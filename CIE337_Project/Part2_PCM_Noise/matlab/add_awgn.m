function y = add_awgn(wave, enc, EbN0_dB)
% ADD_AWGN  Adds white Gaussian noise to the line-code waveform so that the
% average energy per bit over N0 equals EbN0_dB.
%   Eb = A^2*Tb/2 (unipolar, half the bits are 0), A^2*Tb (polar, Manchester).
%   Discrete noise variance per waveform sample: sigma^2 = N0/(2*dt),
%   dt = Tb/Nsb.
dt = enc.Tb/enc.Nsb;
if strcmp(enc.type,'unipolar'), Eb = enc.A^2*enc.Tb/2; else Eb = enc.A^2*enc.Tb; end
N0 = Eb/10^(EbN0_dB/10);
sigma = sqrt(N0/(2*dt));
y = wave + sigma*randn(size(wave));
end
