clear;clc;close all;
tau = 0.01;
T = 10;
t = 0:tau:T-tau;
N = T/tau;
y = exp(-2*abs(t-5));
Y = fftshift(tau*fft(y));
abs(Y(501))
max(abs(Y))
size(Y)
