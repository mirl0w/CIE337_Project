function [ts, ms] = sampler(m, fs, T)
% SAMPLER  Ideal (instantaneous) sampler.
%   m  : function handle m(t) for an arbitrary source signal
%   fs : sampling frequency in Hz (user input)
%   T  : observation window in seconds
%   ts : sampling instants (row vector), ms : sample values m(ts)
N  = floor(T*fs + 1e-9);
ts = (0:N-1)/fs;
ms = m(ts);
end
