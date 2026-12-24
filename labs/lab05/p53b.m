clear;clc;close all;
files = {'C_01_01(1).wav','C_01_02(1).wav'};
fs = 16000;
fc = 200;
n_list = [2 6];
% ---- 两种阶数的幅频特性（与具体语音无关） ----
figure
for k = 1:2
    [b,a] = butter(n_list(k), fc/(fs/2));
    [h,f] = freqz(b,a,4096,fs);
    subplot(1,2,k)
    plot(f,20*log10(abs(h))); grid on; axis([0 600 -80 3])
    title(sprintf('%d-order, f_c = %d Hz', n_list(k), fc))
    xlabel('f / Hz'); ylabel('|H| / dB')
end
% ---- 两条语音各自用 2 阶、6 阶提取的包络 ----
for kk = 1:2
    [x,fs] = audioread(files{kk});
    x = x(:)';
    t = (0:length(x)-1)/fs;
    xf = abs(x);
    [b2,a2] = butter(2, fc/(fs/2));
    [b6,a6] = butter(6, fc/(fs/2));
    e2 = filter(b2,a2,xf);
    e6 = filter(b6,a6,xf);
    figure
    subplot(2,1,1)
    plot(t,x,'Color',[0.75 0.75 0.75]); hold on
    plot(t,e2,'b-',t,e6,'r--'); grid on
    legend('x(t)','2nd-order','6th-order')
    title(sprintf('speech %d: envelopes, f_c = 200 Hz', kk)); xlabel('t / s')
    subplot(2,1,2)
    idx = t>=0.4 & t<=1.4;
    plot(t(idx),x(idx),'Color',[0.75 0.75 0.75]); hold on
    plot(t(idx),e2(idx),'b-',t(idx),e6(idx),'r--'); grid on
    legend('x(t)','2nd-order','6th-order')
    title('zoom: 0.4 - 1.4 s'); xlabel('t / s')
    c = corrcoef(e2,e6);
    fprintf('speech %d: max=[%.4f %.4f] std=[%.4f %.4f] maxdiff=%.4f corr=%.4f\n', ...
            kk, max(e2), max(e6), std(e2), std(e6), max(abs(e2-e6)), c(1,2));
end
