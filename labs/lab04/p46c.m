clear;clc;close all;
load ctftmod.mat
ydash = lsim(bf,af,dash,t(1:length(dash)));
ydot  = lsim(bf,af,dot ,t(1:length(dot)));
figure
plot(t(1:length(dash)),dash,t(1:length(dash)),ydash)
grid on
legend('dash(t)','ydash(t)')
title('dash(t) and its filtered output')
xlabel('t')
figure
plot(t(1:length(dot)),dot,t(1:length(dot)),ydot)
grid on
legend('dot(t)','ydot(t)')
title('dot(t) and its filtered output')
xlabel('t')
[max(abs(ydash)) max(abs(ydot))]
