clear;clc;close all;

a = 1;
n = 0:30;

x1 = zeros(1,31);
x1(1) = 1;
x2 = ones(1,31);

y1 = diffeqn(a,x1,0);
y2 = diffeqn(a,x2,0);

y1
y2

figure
stem(n,y1)
grid on
title('x1[n] = delta[n]')

figure
stem(n,y2)
grid on
title('x2[n] = u[n]')
