function [wave, tw, bits, enc] = encoder(idx, L, type, fs, Nsb, A)
% ENCODER  PCM encoder: indices -> binary words -> line code waveform.
%   type : 'unipolar' (unipolar NRZ), 'polar' (polar NRZ), 'manchester'
%   Nsb  : waveform samples per bit (even, needed for Manchester)
%   A    : pulse amplitude
%   Convention: Manchester 1 = high->low, 0 = low->high.
n = log2(L);
if n ~= round(n), error('L must be a power of 2.'); end
B    = mod(floor(idx(:) ./ 2.^(n-1:-1:0)), 2);   % N x n, MSB first
bits = reshape(B.', 1, []);                % serial bit stream
switch lower(type)
    case 'unipolar'
        M = repmat(A*bits, Nsb, 1);
    case 'polar'
        M = repmat(A*(2*bits-1), Nsb, 1);
    case 'manchester'
        h = Nsb/2;
        f = A*(2*bits-1);
        M = [repmat(f, h, 1); repmat(-f, h, 1)];
    otherwise
        error('Unknown encoder type.');
end
wave = reshape(M, 1, []);
Rb = fs*n;  Tb = 1/Rb;
tw = (0:numel(wave)-1)*Tb/Nsb;
enc = struct('type',lower(type),'n',n,'Nsb',Nsb,'A',A,'Tb',Tb,'Rb',Rb);
end
