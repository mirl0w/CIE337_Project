function [vq_hat, idx_hat, bits_hat] = decoder(wave, enc, quant)
% DECODER  Line-code waveform -> bits -> level indices -> quantized samples.
%   Uses the encoder parameters (enc) and quantizer parameters (quant).
Nb = numel(wave)/enc.Nsb;
M  = reshape(wave, enc.Nsb, Nb);
switch enc.type
    case 'unipolar'
        b = mean(M,1) > enc.A/2;
    case 'polar'
        b = mean(M,1) > 0;
    case 'manchester'
        h = enc.Nsb/2;
        b = mean(M(1:h,:),1) > mean(M(h+1:end,:),1);
end
bits_hat = double(b);
B = reshape(bits_hat, enc.n, []).';
idx_hat = (B * (2.^(enc.n-1:-1:0)).').';
vq_hat = dequantize(idx_hat, quant.L, quant.mp, quant.mu);
end
