%% Project 2 extension: 70/15/15 split and confusion matrix
% The official MathWorks live script generates the labeled frame datastore.
% Set its "Train network now" option, then use this script's split/training
% block with the generated frame arrays (rxFrames, rxLabels).
clear; close all; clc;
% Run ModulationClassificationWithDeepLearningExample.mlx first and follow
% its data-generation section. Expected data: complex frames [1024 x N],
% categorical labels [N x 1]. The split is stratified and reproducible.
if ~exist('rxFrames','var') || ~exist('rxLabels','var')
    error(['Generate rxFrames and rxLabels using the provided live script first. ' ...
           'This explicit stop prevents reporting invented training results.']);
end
rng(2026);
rxLabels = categorical(rxLabels(:));
cv1 = cvpartition(rxLabels,'HoldOut',0.30); % 70% training pool, 30% holdout
trainIdx = training(cv1); holdIdx = test(cv1);
cv2 = cvpartition(rxLabels(holdIdx),'HoldOut',0.50); % 15% validation / 15% test
holdIds = find(holdIdx); validIdx = false(size(trainIdx)); testIdx = validIdx;
validIdx(holdIds(training(cv2))) = true; testIdx(holdIds(test(cv2))) = true;
% Convert complex frames to the [1 x samples x I/Q] image format.
X = localIQ(rxFrames);
classes = categories(rxLabels); sps = 8; spf = size(rxFrames,1);
layers = helperModClassCNN(categorical(classes),sps,spf);
opts = trainingOptions('adam','InitialLearnRate',1e-3,'MaxEpochs',12, ...
    'MiniBatchSize',256,'Shuffle','every-epoch','Plots','training-progress', ...
    'Verbose',false,'ValidationData',{X(:,:,:,validIdx),rxLabels(validIdx)}, ...
    'ValidationFrequency',max(1,floor(sum(trainIdx)/256)), ...
    'ExecutionEnvironment','auto');
net = trainNetwork(X(:,:,:,trainIdx),rxLabels(trainIdx),layers,opts);
pred = classify(net,X(:,:,:,testIdx));
figure('Name','Held-out test confusion matrix'); confusionchart(rxLabels(testIdx),pred);
acc = mean(pred == rxLabels(testIdx)); fprintf('Independent test accuracy: %.2f%% (%d/%d)\n',100*acc,sum(pred==rxLabels(testIdx)),numel(pred));
save('trainedNet_Extension.mat','net','acc','classes','sps','spf');
function X = localIQ(z)
% Complex column frames -> image input, I/Q as two channels.
N=size(z,2); L=size(z,1); X=zeros(1,L,2,N,'single');
X(1,:,1,:)=reshape(single(real(z)),1,L,1,N);
X(1,:,2,:)=reshape(single(imag(z)),1,L,1,N);
end
