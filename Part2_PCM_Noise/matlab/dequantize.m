function vq = dequantize(idx, L, mp, mu)
% DEQUANTIZE  Maps level indices back to values (with mu-law expander if mu>0).
yq = -mp + (idx + 0.5)*(2*mp/L);
if mu > 0
    vq = sign(yq).*(mp/mu).*((1 + mu).^(abs(yq)/mp) - 1);
else
    vq = yq;
end
end
