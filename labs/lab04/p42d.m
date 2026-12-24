clear;clc;close all;
tau = 0.01;
T = 10;
t = 0:tau:T-tau;
N = T/tau;
y = exp(-2*abs(t-5));
Y = fftshift(tau*fft(y));
w = -(pi/tau) + (0:N-1)*(2*pi/(N*tau));
[w(1) w(501) w(end)]
w(2)-w(1)
