clear;clc;close all;

N = 1000;
alpha = 0.5;

a = zeros(1,N+1);
a(1) = 1;
a(N+1) = alpha;

load lineup.mat
y = y(:)';
z = filter(1,a,y);

Ry = conv(y,fliplr(y));
Rz = conv(z,fliplr(z));
[Ry(8000)/Ry(7000) Rz(8000)/Rz(7000)]

sound(y,8192)
sound(z,8192)

figure
plot(y)
grid on
title('y[n]')
xlabel('n')

figure
plot(z)
grid on
title('z[n]')
xlabel('n')
