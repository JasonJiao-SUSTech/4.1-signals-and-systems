clear;clc;close all;

b1 = [1];
a1 = [1 -0.8];
b2 = [1];
a2 = [1 0.8];

w = linspace(0,2*pi,1024);

H1 = 1./(1-0.8*exp(-j*w));
H2 = 1./(1+0.8*exp(-j*w));

figure
plot(w,abs(H1))
grid on
title('|H1|')
xlabel('\omega')

figure
plot(w,abs(H2))
grid on
title('|H2|')
xlabel('\omega')

[max(abs(H1)) max(abs(H2))]
