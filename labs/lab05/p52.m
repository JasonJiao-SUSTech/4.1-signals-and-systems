clear;clc;close all;
files = {'C_01_01(1).wav','C_01_02(1).wav'};
nfft = 512;
snr_target = -5;
ssn = cell(1,2); y = cell(1,2); x_all = cell(1,2);
for k = 1:2
    [x,fs] = audioread(files{k});
    x = x(:)';
    sig = repmat(x,1,10);
    [Pxx,f] = pwelch(sig, hamming(nfft), nfft/2, nfft, fs);
    b = fir2(3000, f/(fs/2), sqrt(Pxx/max(Pxx)));
    noise = 1-2*rand(1,length(x));
    n = filter(b,1,noise);
    n = n/norm(n)*norm(x)*10^(-snr_target/20);   % 噪声能量调到 -5 dB
    snr1 = 20*log10(norm(x)/norm(n));
    yy = x + n;
    a = norm(x)/norm(yy);                        % 能量归一化系数
    yy = yy/norm(yy)*norm(x);                    % y 的能量 = x 的能量
    snr2 = 20*log10(norm(a*x)/norm(a*n));
    ssn{k} = n; y{k} = yy; x_all{k} = x;
    fprintf('%s: snr1=%.2f dB, snr2=%.2f dB, a=%.4f, |x|=%.4f, |y|=%.4f\n', ...
            files{k}, snr1, snr2, a, norm(x), norm(yy));
end
fs = 16000;
t1 = (0:length(x_all{1})-1)/fs;
t2 = (0:length(x_all{2})-1)/fs;
figure
subplot(2,1,1)
plot(t1,x_all{1},'b-',t1,y{1},'r-'); grid on
legend('x_1(t)','y_1(t)'); title('speech 1: clean vs noisy (SNR = -5 dB)'); xlabel('t / s')
subplot(2,1,2)
plot(t2,x_all{2},'b-',t2,y{2},'r-'); grid on
legend('x_2(t)','y_2(t)'); title('speech 2: clean vs noisy (SNR = -5 dB)'); xlabel('t / s')
figure
subplot(2,1,1)
plot(t1,ssn{1}); grid on; title('SSN added to speech 1'); xlabel('t / s')
subplot(2,1,2)
plot(t2,ssn{2}); grid on; title('SSN added to speech 2'); xlabel('t / s')
