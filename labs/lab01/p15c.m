clear;clc;close all;

a = 1;
n = 0:30;

x1 = ones(1,31);
x2 = 2*ones(1,31);

y1 = diffeqn(a,x1,-1);
y2 = diffeqn(a,x2,-1);
d = 2*y1 - y2;

y1
y2
d

figure
stem(n,y1)
grid on
title('y1[n]')

figure
stem(n,y2)
grid on
title('y2[n]')

figure
stem(n,d)
grid on
title('2*y1[n] - y2[n]')
