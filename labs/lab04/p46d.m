clear;clc;close all;
load ctftmod.mat
tc = t(1:length(dash));
y  = dash.*cos(2*pi*f1*tc);
yo = lsim(bf,af,y,tc);
figure
plot(tc,y)
grid on
title('y(t) = dash(t)cos(2\pi f_1 t)')
xlabel('t')
figure
plot(tc,yo)
grid on
title('yo(t): output of the lowpass filter')
xlabel('t')
[max(abs(y)) max(abs(yo))]
