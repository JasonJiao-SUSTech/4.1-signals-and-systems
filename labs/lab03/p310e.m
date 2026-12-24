clear;clc;close all;

N = 40;
n = 0:N-1;
x = (0.9).^n;
h = (0.5).^n;

tic
c = conv([x x],h);
tc = toc;

y = c(N+1:2*N);
f40c = 2*N^2;

figure
stem(0:N-1,y)
grid on
title('y[n]')
xlabel('n')

[max(y) min(y)]
f40c
tc
