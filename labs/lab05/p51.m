clear;clc;close all;
files = {'C_01_01(1).wav','C_01_02(1).wav'};
nfft = 512;
X = cell(1,2); P = cell(1,2); Q = cell(1,2); Fr = cell(1,2); S = cell(1,2);
for k = 1:2
    [x,fs] = audioread(files{k});
    x = x(:)';
    sig = repmat(x,1,10);                        % 10 段串联
    [Pxx,f] = pwelch(sig, hamming(nfft), nfft/2, nfft, fs);
    b = fir2(3000, f/(fs/2), sqrt(Pxx/max(Pxx))); % 语谱滤波器
    noise = 1-2*rand(1,length(x));
    ssn = filter(b,1,noise);
    [Pssn,f2] = pwelch(ssn, hamming(nfft), nfft/2, nfft, fs);
    X{k} = x; P{k} = Pxx; Q{k} = Pssn; Fr{k} = f; S{k} = ssn;
    [~,ip] = max(Pxx);
    fprintf('%s: fs=%d, N=%d, b_len=%d, rms(noise)=%.4f, rms(ssn)=%.4f, maxPxx=%.3e, fpeak=%.0f Hz\n', ...
            files{k}, fs, length(x), length(b), sqrt(mean(noise.^2)), ...
            sqrt(mean(ssn.^2)), max(Pxx), f(ip));
end
fs = 16000;
t1 = (0:length(X{1})-1)/fs;
t2 = (0:length(X{2})-1)/fs;
figure
subplot(2,2,1)
plot(t1,X{1}); grid on; title('speech 1: C\_01\_01'); xlabel('t / s')
subplot(2,2,2)
plot(t2,X{2}); grid on; title('speech 2: C\_01\_02'); xlabel('t / s')
subplot(2,2,3)
semilogy(Fr{1},P{1}); grid on; title('PSD of speech 1'); xlabel('f / Hz'); ylabel('P_{xx}')
subplot(2,2,4)
semilogy(Fr{2},P{2}); grid on; title('PSD of speech 2'); xlabel('f / Hz'); ylabel('P_{xx}')
figure
subplot(2,1,1)
plot(t1,S{1}); grid on; title('SSN from speech 1'); xlabel('t / s')
subplot(2,1,2)
plot(t2,S{2}); grid on; title('SSN from speech 2'); xlabel('t / s')
figure
subplot(2,1,1)
semilogy(Fr{1},P{1},'b-',Fr{1},Q{1},'r--'); grid on
legend('speech 1','SSN 1'); title('PSD: speech 1 vs its SSN'); xlabel('f / Hz'); ylabel('P')
subplot(2,1,2)
semilogy(Fr{2},P{2},'b-',Fr{2},Q{2},'r--'); grid on
legend('speech 2','SSN 2'); title('PSD: speech 2 vs its SSN'); xlabel('f / Hz'); ylabel('P')
