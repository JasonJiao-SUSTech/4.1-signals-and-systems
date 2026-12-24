clear;clc;close all;

N = 20;

a_x = zeros(1,N);
a_x(2) = 3/4;
a_x(20) = 3/4;
a_x(10) = -1/2;
a_x(12) = -1/2;

x_20 = real(N*ifft(a_x));

x = [x_20 x_20 x_20 x_20 x_20 x_20];
n = -20:99;

figure
stem(n,x)
grid on
title('x[n]')
xlabel('n')

[max(x) min(x)]
