clear;clc;close all;
tau = 0.01;
T = 10;
t = 0:tau:T-tau;
N = T/tau;
y = exp(-2*abs(t-5));
Y = fftshift(tau*fft(y));
w = -(pi/tau) + (0:N-1)*(2*pi/(N*tau));
X = Y.*exp(1j*w*5);
figure
plot(w,abs(Y),'b-',w,abs(X),'r--')
grid on
legend('|Y(j\omega)|','|X(j\omega)|')
title('magnitude of Y and X')
xlabel('\omega')
figure
plot(w,unwrap(angle(Y)),w,unwrap(angle(X)),w,-5*w)
grid on
legend('\angle Y','\angle X','-5\omega')
title('unwrapped phase of Y and X')
xlabel('\omega')
max(abs(abs(Y)-abs(X)))
