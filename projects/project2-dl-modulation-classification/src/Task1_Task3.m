%% Project 2 - Task 1/3: CNN modulation recognition and baseband spectra
% Run from this folder in MATLAB with Communications and Deep Learning Toolboxes.
clear; close all; clc;
root = fileparts(mfilename('fullpath'));
dataDir = fullfile(root,'老师给的资料','Modulation Classification with Deep Learning');
addpath(dataDir);
netFile = fullfile(dataDir,'trainedModulationClassificationNetwork.mat');
if ~isfile(netFile), error('Cannot find trained network: %s',netFile); end
S = load(netFile); names = fieldnames(S); trainedNet = S.(names{1});
if ~isa(trainedNet,'SeriesNetwork') && ~isa(trainedNet,'DAGNetwork')
    error(['The supplied MAT file declares a SeriesNetwork but MATLAB restored it as %s. ' ...
        'This is a compatibility/serialization issue in the provided artifact. ' ...
        'Open and run the supplied MathWorks live script to train or export a compatible network, ' ...
        'then replace trainedModulationClassificationNetwork.mat.'],class(trainedNet));
end
modulationTypes = trainedNet.Layers(end).Classes;
rng(7); sps = 8; spf = 1024; beta = 0.35; span = 4;
filterCoeffs = rcosdesign(beta,span,sps,'sqrt');
targets = ["QPSK","8-PSK","64-QAM"];
figure('Name','Project2: signal and spectrum','Color','w');
for k = 1:numel(targets)
    targetModType = targets(k);
    switch targetModType
        case "QPSK", M=4; syms=pskmod(randi([0 M-1],spf,1),M,pi/4,'gray');
        case "8-PSK", M=8; syms=pskmod(randi([0 M-1],spf,1),M,0,'gray');
        case "64-QAM", M=64; syms=qammod(randi([0 M-1],spf,1),M,'UnitAveragePower',true);
    end
    tx = filter(filterCoeffs,1,upsample(syms,sps));
    t = (0:numel(tx)-1)/sps;
    % Tx baseband spectrum from FFT, displayed in normalized cycles/sample.
    Nfft = 2^nextpow2(numel(tx)); X = fftshift(fft(tx,Nfft));
    f = (-Nfft/2:Nfft/2-1)/Nfft;
    subplot(3,2,2*k-1); plot(t(1:min(1000,end)),real(tx(1:min(1000,end)))); hold on;
    plot(t(1:min(1000,end)),imag(tx(1:min(1000,end)))); grid on; xlabel('Symbol periods'); ylabel('Amplitude');
    title(targetModType + " baseband waveform"); legend('I','Q');
    subplot(3,2,2*k); plot(f,20*log10(abs(X)/max(abs(X))+eps)); grid on; xlim([-0.5 0.5]); ylim([-80 5]);
    xlabel('Normalized frequency (cycles/sample)'); ylabel('Magnitude (dB)'); title(targetModType + " FFT spectrum");
    % Evaluate generated frames using the supplied trained CNN.
    frames = helperModClassGetNNFrames(tx);
    [pred,scores] = classify(trainedNet,frames);
    fprintf('\nTarget: %s | mean prediction: %s\n',targetModType,string(mode(pred)));
    helperModClassPlotScores(scores,modulationTypes);
end
sgtitle('Root-raised-cosine filtered QPSK / 8-PSK / 64-QAM');
