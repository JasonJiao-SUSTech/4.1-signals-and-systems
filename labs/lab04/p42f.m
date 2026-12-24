clear;clc;close all;
tau = 0.01;
T = 10;
t = 0:tau:T-tau;
N = T/tau;
y = exp(-2*abs(t-5));
Y = fftshift(tau*fft(y));
w = -(pi/tau) + (0:N-1)*(2*pi/(N*tau));
X = Y.*exp(1j*w*5);
Xa = 4./(4+w.^2);
figure
plot(w,abs(X),'b-',w,Xa,'r--')
grid on
legend('fft approximation','4/(4+\omega^2)')
title('|X(j\omega)|: fft vs analytic')
xlabel('\omega')
figure
plot(w,angle(X))
grid on
title('\angle X(j\omega)')
xlabel('\omega')
figure
semilogy(w,abs(X),'b-',w,Xa,'r--')
grid on
legend('fft approximation','4/(4+\omega^2)')
title('|X(j\omega)| on a logarithmic scale')
xlabel('\omega')
max(abs(abs(X)-Xa))
abs(X(1))
Xa(1)
