function [ssn, mix, snrDb, alpha, Pxx, f] = generateSSN(x, fs, targetSNR, seed)

if nargin < 4
    seed = 20251201;
end

x = double(x(:)');
L = numel(x);
firOrder = 3000;

nfft = 512;
win = hamming(nfft);
noverlap = nfft / 2;
sigLong = repmat(x, 1, 10);
[Pxx, f] = pwelch(sigLong, win, noverlap, nfft, fs);
Pxx = Pxx(:);
f = f(:);

magTarget = sqrt(Pxx / (max(Pxx) + eps));
b = fir2(firOrder, f / (fs / 2), magTarget);

prevRng = rng;
rng(seed, 'twister');
white = 1 - 2 * rand(1, L + firOrder);
rng(prevRng);

ssnFull = filter(b, 1, white);
ssn = ssnFull(firOrder + 1 : firOrder + L);

ssn = ssn / (norm(ssn) + eps) * norm(x) * 10^(-targetSNR / 20);
snrDb = 20 * log10(norm(x) / (norm(ssn) + eps));

rawMix = x + ssn;
alpha = norm(x) / (norm(rawMix) + eps);
mix = rawMix * alpha;
end
