function [d, envCorr, bestLagSamples] = computeSTOI(cleanSig, procSig, fs)

x = double(cleanSig(:));
y = double(procSig(:));
L = min(numel(x), numel(y));
x = x(1:L);
y = y(1:L);

[bEnv, aEnv] = butter(2, 20 / (fs / 2), 'low');
envX = filtfilt(bEnv, aEnv, abs(x));
envY = filtfilt(bEnv, aEnv, abs(y));
maxLag = min(round(0.05 * fs), floor(L / 4));
[xc, lags] = xcorr(envY - mean(envY), envX - mean(envX), maxLag, 'coeff');
[envCorr, idxMax] = max(xc);
bestLagSamples = lags(idxMax);

if bestLagSamples > 0
    xA = x(1 : end - bestLagSamples);
    yA = y(1 + bestLagSamples : end);
elseif bestLagSamples < 0
    k = -bestLagSamples;
    xA = x(1 + k : end);
    yA = y(1 : end - k);
else
    xA = x;
    yA = y;
end

fsRef = 10000;
if fs ~= fsRef
    x10 = resample(xA, fsRef, fs);
    y10 = resample(yA, fsRef, fs);
else
    x10 = xA;
    y10 = yA;
end

Nframe = 256;
hop = 128;
nfft = 512;
J = 15;
mn = 150;
Nwin = 30;
Beta = -15;
clipFactor = 1 + 10^(-Beta / 20);

fBins = linspace(0, fsRef, nfft + 1);
fBins = fBins(1 : nfft / 2 + 1);
cf = 2.^((0 : J - 1) / 3) * mn;
H = zeros(J, numel(fBins));
for j = 1:J
    fl = cf(j) * 2^(-1 / 6);
    fr = cf(j) * 2^(1 / 6);
    [~, idxL] = min(abs(fBins - fl));
    [~, idxR] = min(abs(fBins - fr));
    if idxR > idxL
        H(j, idxL : idxR - 1) = 1;
    else
        H(j, idxL) = 1;
    end
end

win = hann(Nframe, 'periodic');
nFrames = floor((numel(x10) - Nframe) / hop) + 1;
if nFrames < Nwin + 1
    d = NaN;
    return;
end

Xspec = zeros(nfft / 2 + 1, nFrames);
Yspec = zeros(nfft / 2 + 1, nFrames);
framePow = zeros(1, nFrames);

for m = 1:nFrames
    idx = (m - 1) * hop + (1 : Nframe);
    xf = x10(idx) .* win;
    yf = y10(idx) .* win;
    Xf = fft(xf, nfft);
    Yf = fft(yf, nfft);
    Xspec(:, m) = Xf(1 : nfft / 2 + 1);
    Yspec(:, m) = Yf(1 : nfft / 2 + 1);
    framePow(m) = norm(xf)^2;
end

dynRangeDB = 40;
maxPow = max(framePow) + eps;
activeIdx = 10 * log10(framePow / maxPow + eps) > -dynRangeDB;
Xspec = Xspec(:, activeIdx);
Yspec = Yspec(:, activeIdx);

M = size(Xspec, 2);
if M < Nwin
    d = NaN;
    return;
end

Xenv = sqrt(H * (abs(Xspec).^2));
Yenv = sqrt(H * (abs(Yspec).^2));

nSeg = M - Nwin + 1;
dVals = zeros(J, nSeg);
for m = 1:nSeg
    idx = m : (m + Nwin - 1);
    xm = Xenv(:, idx);
    ym = Yenv(:, idx);

    nx = sqrt(sum(xm.^2, 2));
    ny = sqrt(sum(ym.^2, 2)) + eps;
    alpha = nx ./ ny;
    yPrime = min(ym .* alpha, xm * clipFactor);

    xm0 = xm - mean(xm, 2);
    yp0 = yPrime - mean(yPrime, 2);
    denom = sqrt(sum(xm0.^2, 2) .* sum(yp0.^2, 2));
    num = sum(xm0 .* yp0, 2);
    r = zeros(J, 1);
    valid = denom > 1e-12;
    r(valid) = num(valid) ./ denom(valid);
    dVals(:, m) = r;
end

d = mean(dVals(:));
end
