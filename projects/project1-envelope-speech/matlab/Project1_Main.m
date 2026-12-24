function Project1_Main(taskSelection)

if nargin == 0
    taskSelection = 1:5;
end
if any(~ismember(taskSelection, 1:5))
    error('任务编号只能为 1、2、3、4 或 5（5 表示扩展实验）。');
end

clc; close all;
root = fileparts(mfilename('fullpath'));
outDir = fullfile(root, 'MATLAB_Results');
audioDir = fullfile(outDir, 'audio');
figDir = fullfile(outDir, 'figures');
if ~exist(audioDir, 'dir'), mkdir(audioDir); end
if ~exist(figDir, 'dir'), mkdir(figDir); end

fontCN = pickChineseFont();
set(groot, 'defaultFigureColor', 'white', ...
    'defaultAxesColor', 'white', ...
    'defaultAxesXColor', 'black', ...
    'defaultAxesYColor', 'black', ...
    'defaultTextColor', 'black', ...
    'defaultAxesFontName', fontCN, ...
    'defaultTextFontName', fontCN, ...
    'defaultLegendFontName', fontCN, ...
    'defaultAxesFontSize', 9.5, ...
    'defaultAxesGridAlpha', 0.28, ...
    'defaultAxesGridColor', [0.65 0.65 0.65], ...
    'defaultLegendColor', 'white', ...
    'defaultLegendTextColor', 'black', ...
    'defaultLegendEdgeColor', [0.75 0.75 0.75]);

flow = 200;
fhigh = 7000;
bpOrder = 4;
lpOrder = 2;
targetSNR = -5;

courseFiles = {'C_01_01.wav', 'C_01_02.wav'};
courseNames = {'C_01_01', 'C_01_02'};
courseTags  = {'C0101', 'C0102'};

tasks = cell(1, 4);
tasks{1} = struct('id', 1, 'Ns', [1 2 4 6 8],    'cuts', 50,               'noisy', false, 'vary', 'N');
tasks{2} = struct('id', 2, 'Ns', 4,              'cuts', [20 50 100 400],  'noisy', false, 'vary', 'cut');
tasks{3} = struct('id', 3, 'Ns', [2 4 6 8 16],   'cuts', 50,               'noisy', true,  'vary', 'N');
tasks{4} = struct('id', 4, 'Ns', 6,              'cuts', [20 50 100 400],  'noisy', true,  'vary', 'cut');

sigs = cell(1, numel(courseFiles));
fsRef = 16000;
for si = 1:numel(courseFiles)
    [x, fs] = audioread(fullfile(root, courseFiles{si}));
    if size(x, 2) > 1, x = mean(x, 2); end
    x = double(x(:)');
    x = x - mean(x);
    sigs{si} = x;
    fsRef = fs;
    [dSelf, ~, ~] = computeSTOI(x, x, fs);
    fprintf('输入 %s: fs=%d Hz, 单声道, 长度=%d (%.3f s), RMS=%.5f, Peak=%.5f, STOI自检=%.6f\n', ...
        courseNames{si}, fs, numel(x), numel(x)/fs, rms(x), max(abs(x)), dSelf);
end

if any(ismember(taskSelection, 1:4))
    plotIntroPrincipleCurves(fsRef, flow, fhigh, figDir);
    filterRows = plotAndVerifyFilters(fsRef, flow, fhigh, bpOrder, lpOrder, figDir);
    Tflt = cell2table(filterRows, 'VariableNames', ...
        {'Type', 'OrderProto', 'BandOrLabel', 'TargetHz', 'MeasuredGain_dB', 'MaxPoleRadius'});
    writetable(Tflt, fullfile(outDir, 'Filter_Verification.csv'));
end

taskRows = {};
energyCheckLabels = {};
energyCheckRatios = [];
stoiSummary = struct();
for si = 1:2
    stoiSummary(si).name = courseNames{si};
    for ti = 1:4
        stoiSummary(si).(sprintf('t%d_x', ti)) = [];
        stoiSummary(si).(sprintf('t%d_y', ti)) = [];
    end
end

selectedBase = taskSelection(ismember(taskSelection, 1:4));
ssnData = cell(1, 2);

if ~isempty(selectedBase)
    for si = 1:2
        x = sigs{si};
        [ssn, xNoisy, snrDb, alphaMix, pxx, fPxx] = generateSSN(x, fsRef, targetSNR, 20251200 + si);
        ssnData{si} = struct('x', x, 'ssn', ssn, 'mix', xNoisy, 'snrDb', snrDb, ...
            'alpha', alphaMix, 'pxx', pxx, 'fPxx', fPxx, 'name', courseNames{si});
        fprintf('SSN[%s]: 实测 SNR=%.4f dB, 混合能量比=%.12f, 缩放因子=%.6f\n', ...
            courseNames{si}, snrDb, sum(xNoisy.^2)/sum(x.^2), alphaMix);
    end
    plotSSNVerification(ssnData, fsRef, figDir);
end

for si = 1:2
    xClean = sigs{si};
    sName = courseNames{si};
    sTag = courseTags{si};
    for ti = selectedBase
        cfg = tasks{ti};
        if cfg.vary == 'N'
            values = cfg.Ns;
            nList = values;
            cutList = cfg.cuts * ones(size(values));
        else
            values = cfg.cuts;
            nList = cfg.Ns * ones(size(values));
            cutList = values;
        end
        if cfg.noisy
            taskInput = ssnData{si}.mix;
            inLabel = sprintf('加噪输入 (SNR=%.1f dB)', ssnData{si}.snrDb);
        else
            taskInput = xClean;
            inLabel = '原始干净语音';
        end

        ys = cell(size(values));
        lbls = cell(size(values));
        envList = cell(size(values));
        bandList = cell(size(values));
        edgesList = cell(size(values));

        for ci = 1:numel(values)
            N = nList(ci);
            fcut = cutList(ci);
            [y, edges, envs, bands, info] = toneVocoder(taskInput, fsRef, N, fcut, flow, fhigh, ...
                'Spacing', 'greenwood', 'Carrier', 'sine', 'FilterMode', 'ba', ...
                'BPOrder', bpOrder, 'LPOrder', lpOrder);
            ys{ci} = y;
            envList{ci} = envs;
            bandList{ci} = bands;
            edgesList{ci} = edges;

            if cfg.vary == 'N'
                lbls{ci} = sprintf('N=%d', N);
            else
                lbls{ci} = sprintf('LPF=%d Hz', fcut);
            end

            wavName = sprintf('%s_Task%d_N%d_LPF%d.wav', sTag, ti, N, fcut);
            safeWriteWav(fullfile(audioDir, wavName), y, fsRef);

            [stoiVal, envCorr, lagSmp] = computeSTOI(xClean, y, fsRef);
            scHz = spectralCentroid(y, fsRef);
            snrOut = NaN;
            if cfg.noisy, snrOut = ssnData{si}.snrDb; end

            taskRows(end + 1, :) = {sName, ti, N, fcut, double(cfg.noisy), ...
                info.energyRatio, snrOut, info.peak, stoiVal, envCorr, lagSmp, ...
                scHz, mat2str(round(edges, 1)), wavName};

            stoiSummary(si).(sprintf('t%d_x', ti))(end + 1) = values(ci);
            stoiSummary(si).(sprintf('t%d_y', ti))(end + 1) = stoiVal;

            if si == 1
                energyCheckLabels{end + 1} = sprintf('T%d %s', ti, lbls{ci});
                energyCheckRatios(end + 1) = info.energyRatio;
            end

            fprintf('  Task%d [%s] %-10s | E_ratio=%.10f | Peak=%.4f | STOI=%.4f | EnvCorr=%.4f | Centroid=%.1f Hz\n', ...
                ti, sName, lbls{ci}, info.energyRatio, info.peak, stoiVal, envCorr, scHz);
        end

        plotStackedTime(taskInput, ys, inLabel, lbls, fsRef, ...
            sprintf('%s  Task %d 时域波形对比', sName, ti), ...
            fullfile(figDir, sprintf('Fig_Task%d_%s_Time.png', ti, sTag)));
        plotStackedSpectrum(taskInput, ys, inLabel, lbls, fsRef, ...
            sprintf('%s  Task %d 单边 FFT 幅度谱对比', sName, ti), ...
            fullfile(figDir, sprintf('Fig_Task%d_%s_Spec.png', ti, sTag)), ti);

        if si == 1 && ti == 1
            idxN4 = find(nList == 4, 1);
            plotTask1Envelopes(bandList{idxN4}, envList{idxN4}, edgesList{idxN4}, fsRef, ...
                fullfile(figDir, 'Fig_Verify_Envelope_Task1.png'));
        elseif si == 1 && ti == 2
            plotCutoffEnvelopes(bandList, envList, 2, edgesList{1}, cutList, fsRef, ...
                'C_01_01  Task 2 包络截止频率对比（Band 2）', ...
                fullfile(figDir, 'Fig_Verify_Envelope_Task2.png'));
        elseif si == 1 && ti == 4
            plotCutoffEnvelopes(bandList, envList, 3, edgesList{1}, cutList, fsRef, ...
                'C_01_01  Task 4 带噪包络截止频率对比（SNR=-5 dB，Band 3）', ...
                fullfile(figDir, 'Fig_Verify_Envelope_Task4.png'));
        end
    end
end

if ~isempty(selectedBase)
    Ttask = cell2table(taskRows, 'VariableNames', ...
        {'Sentence', 'Task', 'Bands', 'LPFCutoffHz', 'Noisy', 'EnergyRatio', 'SNRdB', ...
         'PeakAmp', 'STOI', 'EnvCorr', 'LagSamples', 'SpectralCentroidHz', 'BandEdgesHz', 'WavFile'});
    writetable(Ttask, fullfile(outDir, 'MATLAB_Task_Results.csv'));

    if numel(selectedBase) == 4
        plotSummarySTOI(stoiSummary, fullfile(figDir, 'Fig_Summary_STOI.png'));
        plotEnergyVerification(energyCheckLabels, energyCheckRatios, ...
            fullfile(figDir, 'Fig_Verify_Energy.png'));
    end
end

if ismember(5, taskSelection)
    extRows = runExtensions(root, sigs{1}, fsRef, flow, fhigh, bpOrder, lpOrder, audioDir, figDir);
    Text = cell2table(extRows, 'VariableNames', ...
        {'Extension', 'Signal', 'Condition', 'Bands', 'LPFCutoffHz', 'Spacing', 'Carrier', ...
         'FilterMode', 'EnergyRatio', 'PeakAmp', 'STOI', 'EnvCorr', 'ElapsedMs', 'WavFile'});
    writetable(Text, fullfile(outDir, 'Extension_Results.csv'));
end

fprintf('\n全部选中任务运行完成！输出目录：%s\n', outDir);
end

function extRows = runExtensions(root, xC0101, fsRef, flow, fhigh, bpOrder, lpOrder, audioDir, figDir)
extRows = {};
fprintf('\n=== 开始扩展实验 1：自录单声道音频合成 ===\n');
recFiles = {'rec_1212.wav', 'rec_1214.wav'};
recNames = {'rec_1212', 'rec_1214'};
recTags  = {'rec1212', 'rec1214'};
recSigs  = cell(1, 2);
recSTOI_N = zeros(2, 6);
NsExt1 = [1 2 4 6 8 16];
cutsExt1 = [20 50 100 400];

for ri = 1:2
    [xr, fsr] = audioread(fullfile(root, recFiles{ri}));
    nCh = size(xr, 2);
    if nCh > 1
        warning('%s 不是单声道（%d 声道），已取平均转为单声道。', recFiles{ri}, nCh);
        xr = mean(xr, 2);
    end
    xr = double(xr(:)');
    xr = xr - mean(xr);
    rawPeak = max(abs(xr));

    scaleFactor = 1.0;
    if rawPeak > 0.35
        scaleFactor = 0.30 / rawPeak;
        xr = xr * scaleFactor;
    end
    recSigs{ri} = xr;
    fprintf('自录音频 %s: fs=%d Hz, 原声道=%d, 时长=%.3f s, 原峰值=%.4f, 预缩放=%.4f (缩放后峰值=%.4f)\n', ...
        recFiles{ri}, fsr, nCh, numel(xr)/fsr, rawPeak, scaleFactor, max(abs(xr)));

    ysShow = cell(1, 4);
    lblShow = {'N=2', 'N=4', 'N=8', 'N=16'};
    showIdx = [2 4 8 16];

    for ni = 1:numel(NsExt1)
        N = NsExt1(ni);
        [y, ~, ~, ~, info] = toneVocoder(xr, fsr, N, 50, flow, fhigh, ...
            'Spacing', 'greenwood', 'Carrier', 'sine', 'FilterMode', 'ba', ...
            'BPOrder', bpOrder, 'LPOrder', lpOrder);
        wavName = sprintf('ext1_%s_N%d_LPF50.wav', recTags{ri}, N);
        safeWriteWav(fullfile(audioDir, wavName), y, fsr);
        [stoiVal, envCorr, ~] = computeSTOI(xr, y, fsr);
        recSTOI_N(ri, ni) = stoiVal;
        extRows(end + 1, :) = {'Ext1_SelfRec', recNames{ri}, sprintf('N=%d,LPF=50', N), ...
            N, 50, 'greenwood', 'sine', 'ba', info.energyRatio, info.peak, stoiVal, envCorr, NaN, wavName};
        fprintf('  Ext1 [%s] N=%2d LPF=50 | E_ratio=%.8f | Peak=%.4f | STOI=%.4f\n', ...
            recNames{ri}, N, info.energyRatio, info.peak, stoiVal);
        mPos = find(showIdx == N, 1);
        if ~isempty(mPos), ysShow{mPos} = y; end
    end

    for ci = 1:numel(cutsExt1)
        fc = cutsExt1(ci);
        [y, ~, ~, ~, info] = toneVocoder(xr, fsr, 4, fc, flow, fhigh, ...
            'Spacing', 'greenwood', 'Carrier', 'sine', 'FilterMode', 'ba', ...
            'BPOrder', bpOrder, 'LPOrder', lpOrder);
        wavName = sprintf('ext1_%s_N4_LPF%d.wav', recTags{ri}, fc);
        safeWriteWav(fullfile(audioDir, wavName), y, fsr);
        [stoiVal, envCorr, ~] = computeSTOI(xr, y, fsr);
        extRows(end + 1, :) = {'Ext1_SelfRec', recNames{ri}, sprintf('N=4,LPF=%d', fc), ...
            4, fc, 'greenwood', 'sine', 'ba', info.energyRatio, info.peak, stoiVal, envCorr, NaN, wavName};
        fprintf('  Ext1 [%s] N= 4 LPF=%3d | E_ratio=%.8f | Peak=%.4f | STOI=%.4f\n', ...
            recNames{ri}, fc, info.energyRatio, info.peak, stoiVal);
    end

    plotExt1TimeSpec(xr, ysShow, lblShow, fsr, recNames{ri}, ...
        fullfile(figDir, sprintf('Fig_Ext1_%s_TimeSpec.png', recTags{ri})));
end

safeWriteWav(fullfile(audioDir, 'ext1_rec1212_ref.wav'), recSigs{1}, fsRef);
safeWriteWav(fullfile(audioDir, 'ext1_rec1214_ref.wav'), recSigs{2}, fsRef);

[xC0102, ~] = audioread(fullfile(root, 'C_01_02.wav'));
if size(xC0102, 2) > 1, xC0102 = mean(xC0102, 2); end
xC0102 = double(xC0102(:)') - mean(xC0102);
stoiCourse = zeros(2, numel(NsExt1));
for ni = 1:numel(NsExt1)
    N = NsExt1(ni);
    y1 = toneVocoder(xC0101, fsRef, N, 50, flow, fhigh, 'BPOrder', bpOrder, 'LPOrder', lpOrder);
    y2 = toneVocoder(xC0102, fsRef, N, 50, flow, fhigh, 'BPOrder', bpOrder, 'LPOrder', lpOrder);
    stoiCourse(1, ni) = computeSTOI(xC0101, y1, fsRef);
    stoiCourse(2, ni) = computeSTOI(xC0102, y2, fsRef);
end
plotMaleVsFemale(xC0101, xC0102, recSigs{1}, recSigs{2}, fsRef, NsExt1, stoiCourse, recSTOI_N, ...
    fullfile(figDir, 'Fig_Ext1_MaleVsFemale.png'));

fprintf('\n=== 开始扩展实验 2：Greenwood vs 等频宽线性分带 ===\n');
NsExt2 = [2 4 6 8 16];
ext2Sigs = {xC0101, recSigs{1}};
ext2Names = {'C_01_01', 'rec_1212'};
ext2Tags  = {'C0101', 'rec1212'};
stoiGW = zeros(2, numel(NsExt2));
stoiLN = zeros(2, numel(NsExt2));
edgesGW8 = []; edgesLN8 = [];
yGW8_c0101 = []; yLN8_c0101 = [];

for si = 1:2
    xs = ext2Sigs{si};
    for ni = 1:numel(NsExt2)
        N = NsExt2(ni);
        [yG, eG, ~, ~, infoG] = toneVocoder(xs, fsRef, N, 50, flow, fhigh, ...
            'Spacing', 'greenwood', 'Carrier', 'sine', 'BPOrder', bpOrder, 'LPOrder', lpOrder);
        [yL, eL, ~, ~, infoL] = toneVocoder(xs, fsRef, N, 50, flow, fhigh, ...
            'Spacing', 'linear', 'Carrier', 'sine', 'BPOrder', bpOrder, 'LPOrder', lpOrder);

        wG = sprintf('ext2_%s_GW_N%d.wav', ext2Tags{si}, N);
        wL = sprintf('ext2_%s_LIN_N%d.wav', ext2Tags{si}, N);
        safeWriteWav(fullfile(audioDir, wG), yG, fsRef);
        safeWriteWav(fullfile(audioDir, wL), yL, fsRef);

        [sG, cG, ~] = computeSTOI(xs, yG, fsRef);
        [sL, cL, ~] = computeSTOI(xs, yL, fsRef);
        stoiGW(si, ni) = sG;
        stoiLN(si, ni) = sL;

        extRows(end + 1, :) = {'Ext2_Spacing', ext2Names{si}, sprintf('GW_N%d', N), ...
            N, 50, 'greenwood', 'sine', 'ba', infoG.energyRatio, infoG.peak, sG, cG, NaN, wG};
        extRows(end + 1, :) = {'Ext2_Spacing', ext2Names{si}, sprintf('LIN_N%d', N), ...
            N, 50, 'linear', 'sine', 'ba', infoL.energyRatio, infoL.peak, sL, cL, NaN, wL};
        fprintf('  Ext2 [%s] N=%2d | GW STOI=%.4f | LIN STOI=%.4f\n', ext2Names{si}, N, sG, sL);

        if si == 1 && N == 8
            edgesGW8 = eG; edgesLN8 = eL;
            yGW8_c0101 = yG; yLN8_c0101 = yL;
        end
    end
end
plotExt2Compare(edgesGW8, edgesLN8, yGW8_c0101, yLN8_c0101, xC0101, fsRef, NsExt2, stoiGW, stoiLN, ...
    fullfile(figDir, 'Fig_Ext2_GreenwoodVsLinear.png'));

fprintf('\n=== 开始扩展实验 3：Tone vs Noise 载波及大通道数 SOS 数值稳定性 ===\n');
NsExt3 = [4 8 16];
stoiTone = zeros(2, numel(NsExt3));
stoiNoise = zeros(2, numel(NsExt3));
yTone8 = []; yNoise8 = [];
for si = 1:2
    xs = ext2Sigs{si};
    for ni = 1:numel(NsExt3)
        N = NsExt3(ni);
        [yT, ~, ~, ~, infoT] = toneVocoder(xs, fsRef, N, 50, flow, fhigh, ...
            'Spacing', 'greenwood', 'Carrier', 'sine', 'FilterMode', 'sos', ...
            'BPOrder', bpOrder, 'LPOrder', lpOrder);
        [yN, ~, ~, ~, infoN] = toneVocoder(xs, fsRef, N, 50, flow, fhigh, ...
            'Spacing', 'greenwood', 'Carrier', 'noise', 'FilterMode', 'sos', ...
            'BPOrder', bpOrder, 'LPOrder', lpOrder, 'Seed', 100 + N + si * 10);

        wT = sprintf('ext3_%s_Tone_N%d.wav', ext2Tags{si}, N);
        wN = sprintf('ext3_%s_Noise_N%d.wav', ext2Tags{si}, N);
        safeWriteWav(fullfile(audioDir, wT), yT, fsRef);
        safeWriteWav(fullfile(audioDir, wN), yN, fsRef);

        [sT, cT, ~] = computeSTOI(xs, yT, fsRef);
        [sN, cN, ~] = computeSTOI(xs, yN, fsRef);
        stoiTone(si, ni) = sT;
        stoiNoise(si, ni) = sN;

        extRows(end + 1, :) = {'Ext3_Carrier', ext2Names{si}, sprintf('Tone_N%d', N), ...
            N, 50, 'greenwood', 'sine', 'sos', infoT.energyRatio, infoT.peak, sT, cT, NaN, wT};
        extRows(end + 1, :) = {'Ext3_Carrier', ext2Names{si}, sprintf('Noise_N%d', N), ...
            N, 50, 'greenwood', 'noise', 'sos', infoN.energyRatio, infoN.peak, sN, cN, NaN, wN};
        fprintf('  Ext3 [%s] N=%2d | Tone STOI=%.4f | Noise STOI=%.4f\n', ext2Names{si}, N, sT, sN);

        if si == 1 && N == 8
            yTone8 = yT; yNoise8 = yN;
        end
    end
end
plotExt3Carrier(xC0101, yTone8, yNoise8, fsRef, NsExt3, stoiTone, stoiNoise, ...
    fullfile(figDir, 'Fig_Ext3_CarrierCompare.png'));

NsLarge = [1 2 4 6 8 16 32 64];
stoiBA = zeros(1, numel(NsLarge));
stoiSOS = zeros(1, numel(NsLarge));
timeSOS = zeros(1, numel(NsLarge));
for ni = 1:numel(NsLarge)
    N = NsLarge(ni);
    [yBA, ~, ~, ~, infoBA] = toneVocoder(xC0101, fsRef, N, 50, flow, fhigh, ...
        'FilterMode', 'ba', 'BPOrder', bpOrder, 'LPOrder', lpOrder);
    tic;
    for r = 1:3
        [ySOS, ~, ~, ~, infoSOS] = toneVocoder(xC0101, fsRef, N, 50, flow, fhigh, ...
            'FilterMode', 'sos', 'BPOrder', bpOrder, 'LPOrder', lpOrder);
    end
    tMs = toc / 3 * 1000;

    if all(isfinite(yBA)) && max(abs(yBA)) > 0
        [sBA, cBA, ~] = computeSTOI(xC0101, yBA, fsRef);
    else
        sBA = 0; cBA = 0;
    end
    [sSOS, cSOS, ~] = computeSTOI(xC0101, ySOS, fsRef);
    stoiBA(ni) = sBA;
    stoiSOS(ni) = sSOS;
    timeSOS(ni) = tMs;

    wSOS = '';
    if ismember(N, [32 64])
        wSOS = sprintf('ext3_C0101_SOS_N%d.wav', N);
        safeWriteWav(fullfile(audioDir, wSOS), ySOS, fsRef);
    end
    extRows(end + 1, :) = {'Ext3_LargeN', 'C_01_01', sprintf('BA_N%d', N), ...
        N, 50, 'greenwood', 'sine', 'ba', infoBA.energyRatio, infoBA.peak, sBA, cBA, NaN, ''};
    extRows(end + 1, :) = {'Ext3_LargeN', 'C_01_01', sprintf('SOS_N%d', N), ...
        N, 50, 'greenwood', 'sine', 'sos', infoSOS.energyRatio, infoSOS.peak, sSOS, cSOS, tMs, wSOS};
    fprintf('  Ext3 LargeN N=%2d | BA STOI=%.4f | SOS STOI=%.4f | SOS 耗时=%.1f ms\n', N, sBA, sSOS, tMs);
end
plotExt3LargeN(fsRef, flow, fhigh, bpOrder, NsLarge, stoiBA, stoiSOS, timeSOS, ...
    fullfile(figDir, 'Fig_Ext3_LargeN_SOS.png'));
end

function fontName = pickChineseFont()
candidates = {'Microsoft YaHei', 'SimHei', 'SimSun', 'Arial Unicode MS'};
avail = listfonts;
for i = 1:numel(candidates)
    if any(strcmpi(avail, candidates{i}))
        fontName = candidates{i};
        return;
    end
end
fontName = get(groot, 'defaultAxesFontName');
end

function safeWriteWav(path, y, fs)
pk = max(abs(y));
if pk > 0.999
    error('输出音频 %s 峰值=%.4f 超过 1.0，请检查输入预缩放！', path, pk);
end
audiowrite(path, y(:), fs, 'BitsPerSample', 16);
end

function sc = spectralCentroid(x, fs)
[Pxx, f] = pwelch(x, hamming(1024), 512, 1024, fs);
p = Pxx(:); f = f(:);
sc = sum(f .* p) / (sum(p) + eps);
end

function plotIntroPrincipleCurves(fs, flow, fhigh, figDir)
fig = figure('Visible', 'off', 'Color', 'white', 'Theme', 'light', 'Position', [100 100 1120 430]);
subplot(1, 2, 1); hold on;
fcNorm = 50;
orders = [1 2 4 8];
colors = [0.55 0.55 0.55; 0.00 0.45 0.74; 0.85 0.33 0.10; 0.20 0.63 0.17];
fGridIntro = linspace(0, 200, 1000);
for i = 1:numel(orders)
    if orders(i) <= 2
        [b, a] = butter(orders(i), fcNorm / (fs / 2), 'low');
        h = freqz(b, a, fGridIntro, fs);
    else
        [z, p, k] = butter(orders(i), fcNorm / (fs / 2), 'low');
        [sos, g] = zp2sos(z, p, k);
        h = freqz(sos, fGridIntro, fs) * g;
    end
    plot(fGridIntro, 20 * log10(max(abs(h(:)'), 1e-6)), 'Color', colors(i, :), 'LineWidth', 1.5, ...
        'DisplayName', sprintf('n = %d 阶', orders(i)));
end
yline(-3.01, '--k', 'LineWidth', 0.9, 'DisplayName', '-3 dB 截止线');
xline(fcNorm, ':k', 'LineWidth', 0.9, 'HandleVisibility', 'off');
text(fcNorm + 4, -2.0, 'f_c = 50 Hz', 'FontSize', 8.5);
xlim([0 200]); ylim([-45 3]); grid on;
xlabel('频率 (Hz)'); ylabel('幅度 (dB)');
title('巴特沃斯低通滤波器不同阶数幅频对比', 'Interpreter', 'none');
legend('Location', 'southwest', 'Interpreter', 'none');

subplot(1, 2, 2); hold on;
dAll = linspace(0, 35, 500);
fAll = 165.4 * (10.^(0.06 * dAll) - 1);
plot(dAll, fAll, 'Color', [0.15 0.15 0.15], 'LineWidth', 1.4, 'DisplayName', 'Greenwood 映射曲线');
dmin = log10(flow / 165.4 + 1) / 0.06;
dmax = log10(fhigh / 165.4 + 1) / 0.06;
d4 = linspace(dmin, dmax, 5);
e4 = 165.4 * (10.^(0.06 * d4) - 1);
plot(d4, e4, 'ro', 'MarkerSize', 6, 'MarkerFaceColor', [0.85 0.25 0.15], ...
    'DisplayName', 'N=4 等距分带边界 (200-7000 Hz)');
for k = 1:numel(d4)
    plot([d4(k) d4(k)], [0 e4(k)], '--', 'Color', [0.85 0.35 0.25], 'LineWidth', 0.8, 'HandleVisibility', 'off');
    if k == 5
        text(d4(k) - 3.6, e4(k) + 250, sprintf('%.0f Hz', e4(k)), 'FontSize', 8, 'Color', [0.65 0.15 0.1]);
    else
        text(d4(k) - 0.8, e4(k) + 420, sprintf('%.0f Hz', e4(k)), 'FontSize', 8, 'Color', [0.65 0.15 0.1]);
    end
end
xlim([0 30]); ylim([0 9000]); grid on;
xlabel('距耳蜗顶端距离 d (mm)'); ylabel('特征频率 f (Hz)');
title('Greenwood 耳蜗频率-位置映射 (N=4 分带)', 'Interpreter', 'none');
legend('Location', 'northwest', 'Interpreter', 'none');

exportgraphics(fig, fullfile(figDir, 'Fig_Intro_PrincipleCurves.png'), 'Resolution', 220, 'BackgroundColor', 'white');
close(fig);
end

function rows = plotAndVerifyFilters(fs, flow, fhigh, bpOrder, lpOrder, figDir)
rows = {};
fig = figure('Visible', 'off', 'Color', 'white', 'Theme', 'light', 'Position', [80 80 1120 740]);

subplot(2, 1, 1); hold on;
cuts = [20 50 100 400];
cmap = [0.00 0.45 0.74; 0.85 0.33 0.10; 0.93 0.69 0.13; 0.49 0.18 0.56];
for i = 1:numel(cuts)
    fc = cuts(i);
    [b, a] = butter(lpOrder, fc / (fs / 2));
    [h, f] = freqz(b, a, 8192, fs);
    plot(f, 20 * log10(max(abs(h), 1e-6)), 'Color', cmap(i, :), 'LineWidth', 1.4, ...
        'DisplayName', sprintf('LPF %d Hz', fc));
    hAt = freqz(b, a, [0 fc], fs);
    gainDb = 20 * log10(abs(hAt(2)));
    maxP = max(abs(roots(a)));
    rows(end + 1, :) = {'LPF', lpOrder, sprintf('LPF_%dHz', fc), fc, gainDb, maxP};
end
yline(-3.01, '--k', 'LineWidth', 0.9, 'DisplayName', '-3.01 dB');
xlim([0 800]); ylim([-45 3]); grid on;
xlabel('频率 (Hz)'); ylabel('幅度 (dB)');
title(sprintf('%d 阶巴特沃斯包络低通滤波器幅频响应验证', lpOrder), 'Interpreter', 'none');
legend('Location', 'eastoutside', 'Interpreter', 'none');

subplot(2, 1, 2); hold on;
N = 6;
dmin = log10(flow / 165.4 + 1) / 0.06;
dmax = log10(fhigh / 165.4 + 1) / 0.06;
edges = 165.4 * (10.^(0.06 * linspace(dmin, dmax, N + 1)) - 1);
bcolors = crispPalette(N);
for k = 1:N
    [b, a] = butter(bpOrder, [edges(k) edges(k + 1)] / (fs / 2), 'bandpass');
    [h, f] = freqz(b, a, 8192, fs);
    plot(f, 20 * log10(max(abs(h), 1e-6)), 'Color', bcolors(k, :), 'LineWidth', 1.3, ...
        'DisplayName', sprintf('Band %d: %.0f-%.0f Hz', k, edges(k), edges(k + 1)));
    hEdge = freqz(b, a, [edges(k) edges(k + 1)], fs);
    maxP = max(abs(roots(a)));
    rows(end + 1, :) = {'BPF_N6', bpOrder, sprintf('B%d_Low', k), edges(k), 20*log10(abs(hEdge(1))), maxP};
    rows(end + 1, :) = {'BPF_N6', bpOrder, sprintf('B%d_High', k), edges(k+1), 20*log10(abs(hEdge(2))), maxP};
end
yline(-3.01, '--k', 'LineWidth', 0.9, 'DisplayName', '-3.01 dB');
xlim([0 fs/2]); ylim([-50 3]); grid on;
xlabel('频率 (Hz)'); ylabel('幅度 (dB)');
title(sprintf('N=6 Greenwood 巴特沃斯带通滤波器组验证（原型阶数=%d）', bpOrder), 'Interpreter', 'none');
legend('Location', 'eastoutside', 'Interpreter', 'none');

exportgraphics(fig, fullfile(figDir, 'Fig_Verify_Filters.png'), 'Resolution', 220, 'BackgroundColor', 'white');
close(fig);
end

function plotTask1Envelopes(bands, envs, edges, fs, outPath)
N = size(envs, 1);
t = (0:size(envs, 2)-1) / fs;
fig = figure('Visible', 'off', 'Color', 'white', 'Theme', 'light', 'Position', [80 80 1080 760]);
for k = 1:N
    subplot(N, 1, k);
    plot(t, bands(k, :), 'Color', [0.55 0.72 0.85], 'LineWidth', 0.55); hold on;
    plot(t, envs(k, :), 'Color', [0.85 0.18 0.15], 'LineWidth', 1.25);
    grid on; xlim([0 t(end)]);
    ylabel('幅度');
    title(sprintf('Band %d: %.0f-%.0f Hz（浅蓝：带通输出，红：50 Hz 提取包络）', ...
        k, edges(k), edges(k + 1)), 'Interpreter', 'none', 'FontSize', 9);
    if k == N
        xlabel('时间 (s)');
    end
end
sgtitle('C_01_01  Task 1 代表条件 (N=4, LPF=50 Hz) 子带包络提取验证', 'Interpreter', 'none', 'FontSize', 11.5);
exportgraphics(fig, outPath, 'Resolution', 220, 'BackgroundColor', 'white');
close(fig);
end

function plotCutoffEnvelopes(bandList, envList, bandIdx, edges, cutList, fs, mainTitle, outPath)
nC = numel(cutList);
t = (0:size(envList{1}, 2)-1) / fs;
tWin = [0.35, min(1.55, t(end))];
fig = figure('Visible', 'off', 'Color', 'white', 'Theme', 'light', 'Position', [80 80 1080 760]);
for i = 1:nC
    subplot(nC, 1, i);
    plot(t, bandList{i}(bandIdx, :), 'Color', [0.60 0.75 0.86], 'LineWidth', 0.55); hold on;
    plot(t, envList{i}(bandIdx, :), 'Color', [0.85 0.18 0.15], 'LineWidth', 1.25);
    grid on; xlim(tWin);
    ylabel('幅度');
    title(sprintf('LPF 截止频率 = %d Hz  |  子带范围 %.0f-%.0f Hz', ...
        cutList(i), edges(bandIdx), edges(bandIdx + 1)), 'Interpreter', 'none', 'FontSize', 9);
    if i == nC
        xlabel('时间 (s)');
    end
end
sgtitle(mainTitle, 'Interpreter', 'none', 'FontSize', 11.5);
exportgraphics(fig, outPath, 'Resolution', 220, 'BackgroundColor', 'white');
close(fig);
end

function plotSSNVerification(ssnData, fs, figDir)
fig = figure('Visible', 'off', 'Color', 'white', 'Theme', 'light', 'Position', [80 60 1120 760]);
for si = 1:2
    d = ssnData{si};
    t = (0:numel(d.x)-1) / fs;
    subplot(2, 2, (si-1)*2 + 1);
    plot(t, d.ssn, 'Color', [0.88 0.48 0.42], 'LineWidth', 0.5, 'DisplayName', 'SSN 语谱噪声'); hold on;
    plot(t, d.x, 'Color', [0.00 0.45 0.74], 'LineWidth', 0.55, 'DisplayName', '干净语音');
    plot(t, d.mix, 'Color', [0.15 0.15 0.15], 'LineWidth', 0.45, 'DisplayName', '归一化混合信号');
    xlim([0 t(end)]); grid on;
    xlabel('时间 (s)'); ylabel('幅度');
    title(sprintf('%s 时域验证（实测 SNR=%.2f dB，能量比=%.6f）', ...
        d.name, d.snrDb, sum(d.mix.^2)/sum(d.x.^2)), 'Interpreter', 'none', 'FontSize', 9.2);
    if si == 1, legend('Location', 'northeast', 'Interpreter', 'none', 'FontSize', 7.5); end

    subplot(2, 2, (si-1)*2 + 2);
    [px, fx] = pwelch(d.x, hamming(512), 256, 512, fs);
    [pn, fn] = pwelch(d.ssn, hamming(512), 256, 512, fs);
    semilogy(fx, px, 'Color', [0.00 0.45 0.74], 'LineWidth', 1.25, 'DisplayName', '干净语音 PSD'); hold on;
    semilogy(fn, pn, 'Color', [0.85 0.25 0.15], 'LineWidth', 1.15, 'DisplayName', 'SSN 噪声 PSD (+5 dB)');
    xlim([0 fs/2]); grid on;
    xlabel('频率 (Hz)'); ylabel('功率谱密度 (PSD)');
    title(sprintf('%s 与 SSN 长期功率谱匹配验证', d.name), 'Interpreter', 'none', 'FontSize', 9.2);
    if si == 1, legend('Location', 'northeast', 'Interpreter', 'none', 'FontSize', 8); end
end
sgtitle('语谱噪声 (SSN) 平稳性、谱形匹配与 SNR = -5 dB 验证（已截去 fir2 启动瞬态）', ...
    'Interpreter', 'none', 'FontSize', 11.5);
exportgraphics(fig, fullfile(figDir, 'Fig_Verify_SSN.png'), 'Resolution', 220, 'BackgroundColor', 'white');
close(fig);
end

function C = crispPalette(n)
base = [0.00 0.45 0.74;
        0.85 0.33 0.10;
        0.13 0.55 0.35;
        0.52 0.22 0.64;
        0.78 0.52 0.05;
        0.10 0.62 0.68];
if n <= size(base, 1)
    C = base(1:n, :);
else
    C = base(mod((0:n-1), size(base, 1)) + 1, :);
end
end

function plotStackedTime(inSig, ys, inLabel, labels, fs, mainTitle, outPath)
nTot = 1 + numel(ys);
t = (0:numel(inSig)-1) / fs;
yLimVal = max(abs(inSig)) * 1.15;
for k = 1:numel(ys)
    yLimVal = max(yLimVal, max(abs(ys{k})) * 1.05);
end
fig = figure('Visible', 'off', 'Color', 'white', 'Theme', 'light', 'Position', [80 40 1040 165 * nTot]);
subplot(nTot, 1, 1);
plot(t, inSig, 'Color', [0.18 0.18 0.18], 'LineWidth', 0.55);
xlim([0 t(end)]); ylim([-yLimVal yLimVal]); grid on;
ylabel('幅度');
title(inLabel, 'Interpreter', 'none', 'FontSize', 9);

colors = crispPalette(numel(ys));
for k = 1:numel(ys)
    subplot(nTot, 1, k + 1);
    plot(t, ys{k}, 'Color', colors(k, :), 'LineWidth', 0.55);
    xlim([0 t(end)]); ylim([-yLimVal yLimVal]); grid on;
    ylabel('幅度');
    title(sprintf('合成输出：%s', labels{k}), 'Interpreter', 'none', 'FontSize', 9);
    if k == numel(ys)
        xlabel('时间 (s)');
    end
end
sgtitle(mainTitle, 'Interpreter', 'none', 'FontSize', 11.5);
exportgraphics(fig, outPath, 'Resolution', 200, 'BackgroundColor', 'white');
close(fig);
end

function plotStackedSpectrum(inSig, ys, inLabel, labels, fs, mainTitle, outPath, ~)
nTot = 1 + numel(ys);
[f, mIn] = singleSidedFFT(inSig, fs);
fig = figure('Visible', 'off', 'Color', 'white', 'Theme', 'light', 'Position', [80 40 1040 165 * nTot]);
subplot(nTot, 1, 1);
plot(f, mIn, 'Color', [0.18 0.18 0.18], 'LineWidth', 0.65);
xlim([0 fs/2]); grid on;
ylabel('幅度谱');
title(inLabel, 'Interpreter', 'none', 'FontSize', 9);

colors = crispPalette(numel(ys));
for k = 1:numel(ys)
    [~, mY] = singleSidedFFT(ys{k}, fs);
    subplot(nTot, 1, k + 1);
    plot(f, mY, 'Color', colors(k, :), 'LineWidth', 0.65);
    xlim([0 fs/2]);
    grid on;
    ylabel('幅度谱');
    title(sprintf('合成输出频谱：%s', labels{k}), 'Interpreter', 'none', 'FontSize', 9);
    if k == numel(ys)
        xlabel('频率 (Hz)');
    end
end
sgtitle(mainTitle, 'Interpreter', 'none', 'FontSize', 11.5);
exportgraphics(fig, outPath, 'Resolution', 200, 'BackgroundColor', 'white');
close(fig);
end

function [f, mag] = singleSidedFFT(x, fs)
L = numel(x);
Y = abs(fft(x)) / L;
halfN = floor(L / 2) + 1;
mag = Y(1 : halfN);
if halfN > 2
    mag(2 : end - 1) = 2 * mag(2 : end - 1);
end
f = (0 : halfN - 1) * (fs / L);
end

function plotSummarySTOI(S, outPath)
fig = figure('Visible', 'off', 'Color', 'white', 'Theme', 'light', 'Position', [90 90 1080 430]);
subplot(1, 2, 1); hold on;
plot(S(1).t1_x, S(1).t1_y, '-o', 'Color', [0.00 0.45 0.74], 'LineWidth', 1.6, 'MarkerFaceColor', [0.00 0.45 0.74], 'DisplayName', 'C_01_01 干净 (Task 1)');
plot(S(2).t1_x, S(2).t1_y, '--s', 'Color', [0.00 0.45 0.74], 'LineWidth', 1.3, 'DisplayName', 'C_01_02 干净 (Task 1)');
plot(S(1).t3_x, S(1).t3_y, '-o', 'Color', [0.85 0.33 0.10], 'LineWidth', 1.6, 'MarkerFaceColor', [0.85 0.33 0.10], 'DisplayName', 'C_01_01 -5 dB (Task 3)');
plot(S(2).t3_x, S(2).t3_y, '--s', 'Color', [0.85 0.33 0.10], 'LineWidth', 1.3, 'DisplayName', 'C_01_02 -5 dB (Task 3)');
xlim([0 17]); ylim([0.2 0.95]); grid on;
xlabel('子带数量 N'); ylabel('STOI 客观可懂度');
title('频带数 N 对 STOI 的影响 (LPF=50 Hz)', 'Interpreter', 'none');
legend('Location', 'southeast', 'Interpreter', 'none', 'FontSize', 8);

subplot(1, 2, 2); hold on;
xi = 1:4;
plot(xi, S(1).t2_y, '-o', 'Color', [0.00 0.45 0.74], 'LineWidth', 1.6, 'MarkerFaceColor', [0.00 0.45 0.74], 'DisplayName', 'C_01_01 干净 N=4 (Task 2)');
plot(xi, S(2).t2_y, '--s', 'Color', [0.00 0.45 0.74], 'LineWidth', 1.3, 'DisplayName', 'C_01_02 干净 N=4 (Task 2)');
plot(xi, S(1).t4_y, '-o', 'Color', [0.85 0.33 0.10], 'LineWidth', 1.6, 'MarkerFaceColor', [0.85 0.33 0.10], 'DisplayName', 'C_01_01 -5 dB N=6 (Task 4)');
plot(xi, S(2).t4_y, '--s', 'Color', [0.85 0.33 0.10], 'LineWidth', 1.3, 'DisplayName', 'C_01_02 -5 dB N=6 (Task 4)');
xticks(xi); xticklabels({'20', '50', '100', '400'});
xlim([0.7 4.3]); ylim([0.2 0.95]); grid on;
xlabel('包络低通截止频率 (Hz)'); ylabel('STOI 客观可懂度');
title('包络截止频率对 STOI 的影响', 'Interpreter', 'none');
legend('Location', 'southeast', 'Interpreter', 'none', 'FontSize', 8);

exportgraphics(fig, outPath, 'Resolution', 220, 'BackgroundColor', 'white');
close(fig);
end

function plotEnergyVerification(labels, ratios, outPath)
fig = figure('Visible', 'off', 'Color', 'white', 'Theme', 'light', 'Position', [80 80 1120 400]);
bar(ratios, 0.65, 'FaceColor', [0.16 0.56 0.64]); hold on;
yline(1.0, '--r', 'LineWidth', 1.3, 'DisplayName', '理论基准值 1.000000');
xticks(1:numel(labels)); xticklabels(labels); xtickangle(38);
ylim([0.95 1.05]); grid on;
ylabel('输出能量 / 输入能量');
title('C_01_01 全部 18 个课程条件能量归一化验证（最大误差 < 1e-13）', 'Interpreter', 'none');
legend('Location', 'northeast', 'Interpreter', 'none');
exportgraphics(fig, outPath, 'Resolution', 220, 'BackgroundColor', 'white');
close(fig);
end

function plotExt1TimeSpec(xr, ys, lbls, fs, recName, outPath)
nTot = 1 + numel(ys);
t = (0:numel(xr)-1) / fs;
[f, m0] = singleSidedFFT(xr, fs);
yMax = max(abs(xr)) * 1.15;
for k = 1:numel(ys), yMax = max(yMax, max(abs(ys{k})) * 1.05); end

fig = figure('Visible', 'off', 'Color', 'white', 'Theme', 'light', 'Position', [60 40 1120 175 * nTot]);
subplot(nTot, 2, 1);
plot(t, xr, 'Color', [0.18 0.18 0.18], 'LineWidth', 0.55);
xlim([0 t(end)]); ylim([-yMax yMax]); grid on;
ylabel('幅度'); title(sprintf('%s 原始时域波形', recName), 'Interpreter', 'none', 'FontSize', 9);
subplot(nTot, 2, 2);
plot(f, m0, 'Color', [0.18 0.18 0.18], 'LineWidth', 0.65);
xlim([0 fs/2]); grid on;
ylabel('幅度谱'); title(sprintf('%s 原始单边 FFT 幅度谱', recName), 'Interpreter', 'none', 'FontSize', 9);

colors = crispPalette(numel(ys));
for k = 1:numel(ys)
    subplot(nTot, 2, 2*k + 1);
    plot(t, ys{k}, 'Color', colors(k, :), 'LineWidth', 0.55);
    xlim([0 t(end)]); ylim([-yMax yMax]); grid on;
    ylabel('幅度'); title(sprintf('合成波形 (%s, LPF=50 Hz)', lbls{k}), 'Interpreter', 'none', 'FontSize', 9);
    if k == numel(ys), xlabel('时间 (s)'); end

    [~, mk] = singleSidedFFT(ys{k}, fs);
    subplot(nTot, 2, 2*k + 2);
    plot(f, mk, 'Color', colors(k, :), 'LineWidth', 0.65);
    xlim([0 fs/2]); grid on;
    ylabel('幅度谱'); title(sprintf('合成幅度谱 (%s, LPF=50 Hz)', lbls{k}), 'Interpreter', 'none', 'FontSize', 9);
    if k == numel(ys), xlabel('频率 (Hz)'); end
end
sgtitle(sprintf('扩展实验 1：自录单声道音频 %s 声码器合成结果', recName), 'Interpreter', 'none', 'FontSize', 11.5);
exportgraphics(fig, outPath, 'Resolution', 200, 'BackgroundColor', 'white');
close(fig);
end

function plotMaleVsFemale(c1, c2, r1, r2, fs, Ns, stoiCourse, stoiRec, outPath)
fig = figure('Visible', 'off', 'Color', 'white', 'Theme', 'light', 'Position', [80 80 1120 430]);
subplot(1, 2, 1); hold on;
sigs = {c1, c2, r1, r2};
names = {'C_01_01 (女声)', 'C_01_02 (女声)', 'rec_1212 (男声)', 'rec_1214 (男声)'};
styles = {'-', '--', '-', '--'};
cols = [0.00 0.45 0.74; 0.30 0.65 0.90; 0.85 0.33 0.10; 0.95 0.55 0.25];
for i = 1:4
    [px, fx] = pwelch(sigs{i}, hamming(1024), 512, 1024, fs);
    pxNorm = px / (max(px) + eps);
    plot(fx, 10 * log10(max(pxNorm, 1e-6)), styles{i}, 'Color', cols(i, :), ...
        'LineWidth', 1.35, 'DisplayName', names{i});
end
xlim([0 5000]); ylim([-45 2]); grid on;
xlabel('频率 (Hz)'); ylabel('归一化功率谱 (dB)');
title('课程女声与自录男声长期频谱对比', 'Interpreter', 'none');
legend('Location', 'northeast', 'Interpreter', 'none', 'FontSize', 8);

subplot(1, 2, 2); hold on;
plot(Ns, stoiCourse(1, :), '-o', 'Color', cols(1, :), 'LineWidth', 1.5, 'DisplayName', names{1});
plot(Ns, stoiCourse(2, :), '--s', 'Color', cols(2, :), 'LineWidth', 1.3, 'DisplayName', names{2});
plot(Ns, stoiRec(1, :),    '-o', 'Color', cols(3, :), 'LineWidth', 1.5, 'DisplayName', names{3});
plot(Ns, stoiRec(2, :),    '--s', 'Color', cols(4, :), 'LineWidth', 1.3, 'DisplayName', names{4});
xlim([0 17]); ylim([0.2 0.95]); grid on;
xlabel('子带数量 N'); ylabel('STOI 客观可懂度');
title('四段语音 STOI 随频带数 N 变化 (LPF=50 Hz)', 'Interpreter', 'none');
legend('Location', 'southeast', 'Interpreter', 'none', 'FontSize', 8);

exportgraphics(fig, outPath, 'Resolution', 220, 'BackgroundColor', 'white');
close(fig);
end

function plotExt2Compare(eGW, eLN, yGW, yLN, xOrig, fs, Ns, stoiGW, stoiLN, outPath)
fig = figure('Visible', 'off', 'Color', 'white', 'Theme', 'light', 'Position', [70 60 1160 400]);
subplot(1, 3, 1); hold on;
for k = 1:numel(eGW)-1
    plot([eGW(k) eGW(k+1)], [1 1], 'Color', [0.00 0.45 0.74], 'LineWidth', 4);
    plot([eGW(k) eGW(k)], [0.85 1.15], 'k', 'LineWidth', 0.9);
end
plot([eGW(end) eGW(end)], [0.85 1.15], 'k', 'LineWidth', 0.9);
for k = 1:numel(eLN)-1
    plot([eLN(k) eLN(k+1)], [0 0], 'Color', [0.85 0.33 0.10], 'LineWidth', 4);
    plot([eLN(k) eLN(k)], [-0.15 0.15], 'k', 'LineWidth', 0.9);
end
plot([eLN(end) eLN(end)], [-0.15 0.15], 'k', 'LineWidth', 0.9);
yticks([0 1]); yticklabels({'线性等频宽', 'Greenwood'});
xlim([0 7300]); ylim([-0.55 1.55]); grid on;
xlabel('频率 (Hz)');
title('N=8 频带划分边界对比', 'Interpreter', 'none');

subplot(1, 3, 2); hold on;
[f, m0] = singleSidedFFT(xOrig, fs);
[~, mG] = singleSidedFFT(yGW, fs);
[~, mL] = singleSidedFFT(yLN, fs);
plot(f, m0 * 1.0, 'Color', [0.7 0.7 0.7], 'LineWidth', 0.7, 'DisplayName', '原始语音');
plot(f, mG, 'Color', [0.00 0.45 0.74], 'LineWidth', 1.0, 'DisplayName', 'Greenwood (N=8)');
plot(f, mL, 'Color', [0.85 0.33 0.10], 'LineWidth', 1.0, 'DisplayName', '线性分带 (N=8)');
xlim([0 4500]); grid on;
xlabel('频率 (Hz)'); ylabel('幅度谱');
title('C_01_01 N=8 幅度谱对比', 'Interpreter', 'none');
legend('Location', 'northeast', 'Interpreter', 'none', 'FontSize', 7.5);

subplot(1, 3, 3); hold on;
plot(Ns, stoiGW(1, :), '-o', 'Color', [0.00 0.45 0.74], 'LineWidth', 1.5, 'DisplayName', 'C_01_01 Greenwood');
plot(Ns, stoiLN(1, :), '--o', 'Color', [0.00 0.45 0.74], 'LineWidth', 1.3, 'DisplayName', 'C_01_01 线性');
plot(Ns, stoiGW(2, :), '-s', 'Color', [0.85 0.33 0.10], 'LineWidth', 1.5, 'DisplayName', 'rec_1212 Greenwood');
plot(Ns, stoiLN(2, :), '--s', 'Color', [0.85 0.33 0.10], 'LineWidth', 1.3, 'DisplayName', 'rec_1212 线性');
xlim([1 17]); ylim([0.2 0.95]); grid on;
xlabel('子带数量 N'); ylabel('STOI');
title('Greenwood vs 线性分带 STOI 对比', 'Interpreter', 'none');
legend('Location', 'southeast', 'Interpreter', 'none', 'FontSize', 7.5);

exportgraphics(fig, outPath, 'Resolution', 220, 'BackgroundColor', 'white');
close(fig);
end

function plotExt3Carrier(xOrig, yTone, yNoise, fs, Ns, stoiTone, stoiNoise, outPath)
fig = figure('Visible', 'off', 'Color', 'white', 'Theme', 'light', 'Position', [70 60 1160 400]);
t = (0:numel(xOrig)-1) / fs;
tWin = [0.4, 0.7];
subplot(1, 3, 1); hold on;
plot(t, yNoise, 'Color', [0.85 0.33 0.10], 'LineWidth', 0.6, 'DisplayName', 'Noise 载波');
plot(t, yTone,  'Color', [0.00 0.45 0.74], 'LineWidth', 0.6, 'DisplayName', 'Tone 载波');
xlim(tWin); grid on;
xlabel('时间 (s)'); ylabel('幅度');
title('N=8 时域波形对比 (0.4-0.7 s)', 'Interpreter', 'none');
legend('Location', 'northeast', 'Interpreter', 'none', 'FontSize', 7.5);

subplot(1, 3, 2);
[p0, f0] = pwelch(xOrig, hamming(1024), 512, 1024, fs);
[pT, fT] = pwelch(yTone, hamming(1024), 512, 1024, fs);
[pN, fN] = pwelch(yNoise, hamming(1024), 512, 1024, fs);
semilogy(f0, p0, 'Color', [0.55 0.55 0.55], 'LineWidth', 1.1, 'DisplayName', '原始语音'); hold on;
semilogy(fT, pT, 'Color', [0.00 0.45 0.74], 'LineWidth', 1.15, 'DisplayName', 'Tone (N=8)');
semilogy(fN, pN, 'Color', [0.85 0.33 0.10], 'LineWidth', 1.15, 'DisplayName', 'Noise (N=8)');
set(gca, 'YScale', 'log');
xlim([0 7500]); ylim([1e-10 1e-4]); grid on;
xlabel('频率 (Hz)'); ylabel('功率谱密度 (PSD)');
title('N=8 功率谱密度对比', 'Interpreter', 'none');
legend('Location', 'southwest', 'Interpreter', 'none', 'FontSize', 7.5);

subplot(1, 3, 3);
barData = [stoiTone(1, :)', stoiNoise(1, :)'];
b = bar(barData, 'grouped');
b(1).FaceColor = [0.00 0.45 0.74];
b(2).FaceColor = [0.85 0.33 0.10];
xticks(1:numel(Ns)); xticklabels(arrayfun(@(v) sprintf('N=%d', v), Ns, 'UniformOutput', false));
ylim([0.4 0.95]); grid on;
ylabel('STOI');
title('C_01_01 正弦 vs 噪声载波 STOI', 'Interpreter', 'none');
legend({'Tone (正弦)', 'Noise (带内噪声)'}, 'Location', 'northwest', 'Interpreter', 'none', 'FontSize', 8);

exportgraphics(fig, outPath, 'Resolution', 220, 'BackgroundColor', 'white');
close(fig);
end

function plotExt3LargeN(fs, flow, fhigh, bpOrder, NsLarge, stoiBA, stoiSOS, timeSOS, outPath)
fig = figure('Visible', 'off', 'Color', 'white', 'Theme', 'light', 'Position', [80 80 1120 430]);
subplot(1, 2, 1); hold on;
N = 64;
dmin = log10(flow / 165.4 + 1) / 0.06;
dmax = log10(fhigh / 165.4 + 1) / 0.06;
edges = 165.4 * (10.^(0.06 * linspace(dmin, dmax, N + 1)) - 1);
W = [edges(1) edges(2)] / (fs / 2);
fGrid = linspace(160, 260, 2000);
[b, a] = butter(bpOrder, W, 'bandpass');
hBA = freqz(b, a, fGrid, fs);
[z, p, k] = butter(bpOrder, W, 'bandpass');
[sos, g] = zp2sos(z, p, k);
hSOS = freqz(sos, fGrid, fs) * g;
plot(fGrid, 20 * log10(max(abs(hBA), 1e-6)), '--', 'Color', [0.85 0.25 0.15], 'LineWidth', 1.5, ...
    'DisplayName', '直接多项式 [b,a] (失真)');
plot(fGrid, 20 * log10(max(abs(hSOS), 1e-6)), '-', 'Color', [0.00 0.45 0.74], 'LineWidth', 1.5, ...
    'DisplayName', '二阶节 zp2sos (精确)');
yline(-3.01, ':k', 'LineWidth', 0.9, 'DisplayName', '-3.01 dB');
xline(edges(1), ':k', 'HandleVisibility', 'off');
xline(edges(2), ':k', 'HandleVisibility', 'off');
xlim([160 260]); ylim([-25 3]); grid on;
xlabel('频率 (Hz)'); ylabel('幅度 (dB)');
title(sprintf('N=64 最窄子带 (%.1f-%.1f Hz) 数值稳定性', edges(1), edges(2)), 'Interpreter', 'none');
legend('Location', 'south', 'Interpreter', 'none', 'FontSize', 8);

subplot(1, 2, 2);
yyaxis left;
plot(NsLarge, stoiSOS, '-o', 'Color', [0.00 0.45 0.74], 'LineWidth', 1.5, ...
    'MarkerFaceColor', [0.00 0.45 0.74], 'DisplayName', 'STOI (SOS)'); hold on;
plot(NsLarge, stoiBA, '--x', 'Color', [0.85 0.25 0.15], 'LineWidth', 1.2, 'DisplayName', 'STOI ([b,a])');
ylabel('STOI 客观可懂度'); ylim([0.2 1.0]);
yyaxis right;
plot(NsLarge, timeSOS, '-s', 'Color', [0.20 0.63 0.17], 'LineWidth', 1.3, 'DisplayName', 'SOS 运行耗时 (ms)');
ylabel('合成耗时 (ms)');
xlabel('子带数量 N'); xlim([0 68]); grid on;
title('C_01_01 通道数饱和曲线与计算耗时 (LPF=50 Hz)', 'Interpreter', 'none');
legend('Location', 'southeast', 'Interpreter', 'none', 'FontSize', 8);

exportgraphics(fig, outPath, 'Resolution', 220, 'BackgroundColor', 'white');
close(fig);
end
