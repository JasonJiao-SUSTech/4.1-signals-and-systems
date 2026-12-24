clear;clc;close all;

N = 1000;
alpha = 0.5;

he = zeros(1,N+1);
he(1) = 1;
he(N+1) = alpha;

a = zeros(1,N+1);
a(1) = 1;
a(N+1) = alpha;

d = zeros(1,4001);
d(1) = 1;
her = filter(1,a,d);

hoa = conv(he,her);

[hoa(1) hoa(5001)]

figure
stem(0:length(hoa)-1,hoa)
grid on
title('hoa[n]')
xlabel('n')
