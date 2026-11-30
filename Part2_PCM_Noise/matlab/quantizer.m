function [vq, idx, q] = quantizer(ms, type, L, mp, mu)
% QUANTIZER  Mid-rise quantizer, uniform or mu-law (non-uniform).
%   type : 'uniform' or 'mulaw'
%   L    : number of levels (power of 2), mp : peak quantization level
%   mu   : mu-law parameter (ignored for 'uniform'; mu = 0 is uniform)
%   vq   : quantized sample values (in the signal domain)
%   idx  : level indices 0..L-1 (sent to the encoder)
%   q    : struct of parameters, reused by the decoder
if nargin < 5, mu = 0; end
x = max(min(ms, mp), -mp);                 % clip to [-mp, mp]
if strcmpi(type,'mulaw') && mu > 0
    y = sign(x).*mp.*log(1 + mu*abs(x)/mp)./log(1 + mu);   % compressor
    type = 'mulaw';
else
    y = x; mu = 0; type = 'uniform';
end
delta = 2*mp/L;
idx = floor((y + mp)/delta);               % mid-rise: no level at 0
idx = min(max(idx, 0), L-1);
vq  = dequantize(idx, L, mp, mu);          % includes expander if mu > 0
q = struct('type',type,'L',L,'mp',mp,'mu',mu,'delta',delta);
end
