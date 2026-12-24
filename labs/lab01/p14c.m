clear;clc;close all;

n = 0:30;

x = exp(-n);
y = log(x);

x
y

figure
stem(n,x)
grid on
title('x[n] = exp(-n)')

figure
stem(n,y)
grid on
title('y[n] = log(x[n])')
