function [y, edges, envs, bands, info] = toneVocoder(x, fs, N, fcut, flow, fhigh, varargin)

p = inputParser;
addParameter(p, 'Spacing', 'greenwood', @(s) any(validatestring(s, {'greenwood', 'linear'})));
addParameter(p, 'Carrier', 'sine', @(s) any(validatestring(s, {'sine', 'noise'})));
addParameter(p, 'FilterMode', 'ba', @(s) any(validatestring(s, {'ba', 'sos'})));
addParameter(p, 'BPOrder', 4, @(v) isscalar(v) && v >= 1);
addParameter(p, 'LPOrder', 2, @(v) isscalar(v) && v >= 1);
addParameter(p, 'Seed', 42, @(v) isscalar(v));
parse(p, varargin{:});
opt = p.Results;

x = double(x(:)');
L = numel(x);
t = (0:L-1) / fs;

if strcmpi(opt.Spacing, 'greenwood')
    dmin = log10(flow / 165.4 + 1) / 0.06;
    dmax = log10(fhigh / 165.4 + 1) / 0.06;
    d = linspace(dmin, dmax, N + 1);
    edges = 165.4 * (10.^(0.06 * d) - 1);
else
    edges = linspace(flow, fhigh, N + 1);
end

if strcmpi(opt.FilterMode, 'sos')
    [zLP, pLP, kLP] = butter(opt.LPOrder, fcut / (fs / 2), 'low');
    [sosLP, gLP] = zp2sos(zLP, pLP, kLP);
else
    [bLP, aLP] = butter(opt.LPOrder, fcut / (fs / 2), 'low');
end

if strcmpi(opt.Carrier, 'noise')
    prevRng = rng;
    rng(opt.Seed, 'twister');
    noiseBank = randn(N, L);
    rng(prevRng);
end

ySum = zeros(1, L);
envs = zeros(N, L);
bands = zeros(N, L);
centers = zeros(1, N);

for k = 1:N
    W = [edges(k), edges(k + 1)] / (fs / 2);

    if strcmpi(opt.FilterMode, 'sos')
        [zBP, pBP, kBP] = butter(opt.BPOrder, W, 'bandpass');
        [sosBP, gBP] = zp2sos(zBP, pBP, kBP);
        band = sosfilt(sosBP, x) * gBP;
    else
        [bBP, aBP] = butter(opt.BPOrder, W, 'bandpass');
        band = filter(bBP, aBP, x);
    end

    rect = abs(band);
    if strcmpi(opt.FilterMode, 'sos')
        env = sosfilt(sosLP, rect) * gLP;
    else
        env = filter(bLP, aLP, rect);
    end
    env = max(env, 0);

    fc = (edges(k) + edges(k + 1)) / 2;
    centers(k) = fc;
    if strcmpi(opt.Carrier, 'sine')
        yBand = env .* sin(2 * pi * fc * t);
    else
        modNoise = env .* noiseBank(k, :);
        if strcmpi(opt.FilterMode, 'sos')
            yBand = sosfilt(sosBP, modNoise) * gBP;
        else
            yBand = filter(bBP, aBP, modNoise);
        end
    end

    bands(k, :) = band;
    envs(k, :) = env;
    ySum = ySum + yBand;
end

inNorm = norm(x);
outNorm = norm(ySum);
if outNorm > 0 && isfinite(outNorm)
    y = ySum / outNorm * inNorm;
else
    y = zeros(1, L);
end

info = struct();
info.energyRatio = sum(y.^2) / (sum(x.^2) + eps);
info.peak = max(abs(y));
info.centers = centers;
info.spacing = opt.Spacing;
info.carrier = opt.Carrier;
info.filterMode = opt.FilterMode;
info.bpOrder = opt.BPOrder;
info.lpOrder = opt.LPOrder;
end
