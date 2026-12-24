clear;clc;close all;

n = -5:10;

x1 = zeros(1,16);
x1(6) = 1;
x2 = 2*x1;

y1 = sin(pi/2*x1);
y2 = sin(pi/2*x2);
y3 = sin(pi/2*(x1+x2));

y1
y2
y3

figure
stem(n,x1)
grid on
title('x1[n]')

figure
stem(n,x2)
grid on
title('x2[n]')

figure
stem(n,y1)
grid on
title('y1[n]')

figure
stem(n,y2)
grid on
title('y2[n]')

figure
stem(n,y3)
grid on
title('y3[n]')
