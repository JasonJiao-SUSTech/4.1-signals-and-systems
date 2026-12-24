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

y1_20 = y1(21:40);
y2_20 = y2(21:40);

a_y1 = fft(y1_20)/N;
a_y2 = fft(y2_20)/N;

k = 0:N-1;
w = (2*pi/N)*k;

figure
stem(w,abs(a_y1))
grid on
title('|a_y1|')
xlabel('\omega_k')

figure
stem(w,abs(a_y2))
grid on
title('|a_y2|')
xlabel('\omega_k')

abs(a_y1(2))
abs(a_y2(2))
abs(a_y1(10))
abs(a_y2(10))
