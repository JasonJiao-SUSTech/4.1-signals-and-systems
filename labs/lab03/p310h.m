clear;clc;close all;

N = 80;
n = 0:N-1;
x = (0.9).^n;
h = (0.5).^n;

tic
X = fft(x);
H = fft(h);
Y = X.*H;
y = real(ifft(Y));
tf = toc;

f80f = 4.5*N*log2(N)+N;

figure
stem(0:N-1,y)
grid on
title('y[n]')
xlabel('n')

[max(y) min(y)]
f80f
tf
