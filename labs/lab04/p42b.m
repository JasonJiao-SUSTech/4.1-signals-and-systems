clear;clc;close all;
tau = 0.01;
T = 10;
t = 0:tau:T-tau;
N = T/tau;
y = exp(-2*abs(t-5));
figure
plot(t,y)
grid on
title('y(t) = x(t-5), \tau = 0.01')
xlabel('t')
length(t)
max(y)
