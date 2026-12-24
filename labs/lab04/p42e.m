clear;clc;close all;
tau = 0.01;
T = 10;
t = 0:tau:T-tau;
N = T/tau;
y = exp(-2*abs(t-5));
Y = fftshift(tau*fft(y));
w = -(pi/tau) + (0:N-1)*(2*pi/(N*tau));
X = Y.*exp(1j*w*5);
abs(X(501))
max(abs(X))
max(abs(imag(X)))
