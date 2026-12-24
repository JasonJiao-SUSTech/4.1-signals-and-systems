clear;clc;close all;

N = 20;

a_x = zeros(1,N);
a_x(2) = 3/4;
a_x(20) = 3/4;
a_x(10) = -1/2;
a_x(12) = -1/2;

k = 0:N-1;
w = (2*pi/N)*k;

a_x

figure
stem(w,a_x)
grid on
title('a_x[k]')
xlabel('\omega_k')
