clear;clc;close all;

N = 1000;
alpha = 0.5;

he = zeros(1,N+1);
he(1) = 1;
he(N+1) = alpha;

[he(1) he(N+1)]

figure
stem(0:N,he)
grid on
title('he[n]')
xlabel('n')
