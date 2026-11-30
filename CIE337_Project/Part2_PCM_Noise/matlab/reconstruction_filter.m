function mr = reconstruction_filter(vq_hat, fs, t)
% RECONSTRUCTION_FILTER  Ideal low-pass filter (cutoff fs/2) applied to the
% sample train, implemented as sinc interpolation on the fine time grid t.
N = numel(vq_hat);
x = fs*t(:).' - (0:N-1).';                 % N x length(t)
S = ones(size(x));
nz = x ~= 0;
S(nz) = sin(pi*x(nz))./(pi*x(nz));
mr = vq_hat(:).' * S;
end
