clear; clc;
root = fileparts(mfilename('fullpath'));
audioDir = fullfile(root, 'MATLAB_Results', 'audio');
if ~exist(audioDir, 'dir')
    error('未找到音频目录 %s，请先运行 Project1_Main 生成合成音频。', audioDir);
end

refs = containers.Map( ...
    {'C0101', 'C0102', 'rec1212', 'rec1214'}, ...
    {'寄挂号信到北京要多少钱 (11字)', '学校马上要开学了 (8字)', ...
     '现在是12月12号 (9字)', '今天是12月14号 (9字)'});

fprintf('=== Project 1 真人盲听记录工具 ===\n');
fprintf('建议佩戴耳机，安静环境下完成。每段音频最多可重播。\n');
fprintf('请选择要测试的任务：\n');
fprintf('  1 - Task 1 (干净语音, LPF=50 Hz, N=1/2/4/6/8)\n');
fprintf('  2 - Task 2 (干净语音, N=4, LPF=20/50/100/400 Hz)\n');
fprintf('  3 - Task 3 (-5 dB SSN, LPF=50 Hz, N=2/4/6/8/16)\n');
fprintf('  4 - Task 4 (-5 dB SSN, N=6, LPF=20/50/100/400 Hz)\n');
fprintf('  5 - 扩展 1 (自录音频 rec_1212 / rec_1214)\n');
choice = input('请输入任务编号 (1-5): ');

switch choice
    case 1, pat = '*_Task1_*.wav';
    case 2, pat = '*_Task2_*.wav';
    case 3, pat = '*_Task3_*.wav';
    case 4, pat = '*_Task4_*.wav';
    case 5, pat = 'ext1_*.wav';
    otherwise, error('无效选择。');
end

files = dir(fullfile(audioDir, pat));
keep = ~endsWith({files.name}, '_ref.wav');
files = files(keep);
if isempty(files), error('未找到匹配文件：%s', pat); end

rng('shuffle');
perm = randperm(numel(files));
results = cell(numel(files), 3);

for i = 1:numel(files)
    idx = perm(i);
    fname = files(idx).name;
    [y, fs] = audioread(fullfile(audioDir, fname));
    fprintf('\n[%d/%d] 正在播放匿名音频 #%d ...\n', i, numel(files), i);
    sound(y, fs);
    while true
        rep = input('听完了吗？输入 r 重播，或直接回车填写记录: ', 's');
        if strcmpi(rep, 'r')
            sound(y, fs);
        else
            break;
        end
    end
    nCorrect = input('  听懂了几个字？（整数）: ');
    note = input('  主观听感简述（如模糊/机械音/噪声掩蔽）: ', 's');
    results(idx, :) = {fname, nCorrect, note};
end

fprintf('\n=== 盲听汇总（已按文件名顺序揭晓，请填入报告听辨记录表）===\n');
for i = 1:numel(files)
    fname = results{i, 1};
    parts = split(fname, '_');
    key = parts{1};
    if strcmp(key, 'ext1'), key = parts{2}; end
    refTxt = '';
    if isKey(refs, key), refTxt = refs(key); end
    fprintf('%-32s | 识别字数: %2d | 参考: %s | 听感: %s\n', ...
        fname, results{i, 2}, refTxt, results{i, 3});
end
