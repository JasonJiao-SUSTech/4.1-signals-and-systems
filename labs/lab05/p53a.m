clear;clc;close all;
files = {'C_01_01(1).wav','C_01_02(1).wav'};
fcs = [100 200 300];
fs = 16000;
% ---- 三个滤波器的幅频特性（与具体语音无关） ----
figure
for k = 1:3
    [b,a] = butter(2, fcs(k)/(fs/2));
    [h,f] = freqz(b,a,4096,fs);
    subplot(1,3,k)
    plot(f,20*log10(abs(h))); grid on; axis([0 600 -60 3])
    title(sprintf('2nd-order, f_c = %d Hz', fcs(k)))
    xlabel('f / Hz'); ylabel('|H| / dB')
end
% ---- 两条语音各自的包络 ----
for kk = 1:2
    [x,fs] = audioread(files{kk});
    x = x(:)';
    t = (0:length(x)-1)/fs;
    xf = abs(x);
    env = zeros(3,length(x));
    for k = 1:3
        [b,a] = butter(2, fcs(k)/(fs/2));
        env(k,:) = filter(b,a,xf);
    end
    figure
    subplot(2,1,1)
    plot(t,x,'Color',[0.75 0.75 0.75]); hold on
    plot(t,env(1,:),'b-',t,env(2,:),'r--',t,env(3,:),'k-.'); grid on
    legend('x(t)','f_c = 100 Hz','f_c = 200 Hz','f_c = 300 Hz')
    title(sprintf('speech %d: envelopes, 2nd-order butterworth', kk)); xlabel('t / s')
    subplot(2,1,2)
    idx = t>=0.4 & t<=1.4;
    plot(t(idx),x(idx),'Color',[0.75 0.75 0.75]); hold on
    plot(t(idx),env(1,idx),'b-',t(idx),env(2,idx),'r--',t(idx),env(3,idx),'k-.'); grid on
    legend('x(t)','f_c = 100 Hz','f_c = 200 Hz','f_c = 300 Hz')
    title('zoom: 0.4 - 1.4 s'); xlabel('t / s')
    c = corrcoef(env');
    fprintf('speech %d: max=[%.4f %.4f %.4f] std=[%.4f %.4f %.4f]\n', kk, ...
            max(env(1,:)), max(env(2,:)), max(env(3,:)), ...
            std(env(1,:)), std(env(2,:)), std(env(3,:)));
    fprintf('speech %d: c12=%.4f, c13=%.4f, c23=%.4f\n', kk, c(1,2), c(1,3), c(2,3));
end
