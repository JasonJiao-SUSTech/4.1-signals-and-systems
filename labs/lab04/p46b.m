clear;clc;close all;
load ctftmod.mat
f = logspace(0,3,4000);
w = 2*pi*f;
H = freqs(bf,af,w);
figure
semilogx(f,20*log10(abs(H)))
grid on
title('Lowpass filter |H(j\omega)|')
xlabel('f / Hz')
ylabel('|H| / dB')
Hc = abs(freqs(bf,af,2*pi*[f1 f2]));
H200 = Hc(1);
H400 = Hc(2);
[H200 H400]
fc = f(find(abs(H) > 1/sqrt(2),1,'last'));
fc
