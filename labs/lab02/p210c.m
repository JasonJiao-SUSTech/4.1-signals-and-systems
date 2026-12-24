clear;clc;close all;

N = 1000;
alpha = 0.5;

a = zeros(1,N+1);
a(1) = 1;
a(N+1) = alpha;

d = zeros(1,4001);
d(1) = 1;

her = filter(1,a,d);

her(1:1000:4001)

figure
stem(0:4000,her)
grid on
title('her[n]')
xlabel('n')
