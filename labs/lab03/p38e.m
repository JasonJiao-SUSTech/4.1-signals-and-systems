clear;clc;close all;

b1 = [1];
a1 = [1 -0.8];
b2 = [1];
a2 = [1 0.8];

N = 20;

a_x = zeros(1,N);
a_x(2) = 3/4;
a_x(20) = 3/4;
a_x(10) = -1/2;
a_x(12) = -1/2;

x_20 = real(N*ifft(a_x));
x = [x_20 x_20 x_20 x_20 x_20 x_20];

y1 = filter(b1,a1,x);
y2 = filter(b2,a2,x);

nn = 0:99;

figure
stem(nn,y1(21:120))
grid on
title('y1[n]')
xlabel('n')

figure
stem(nn,y2(21:120))
grid on
title('y2[n]')
xlabel('n')
