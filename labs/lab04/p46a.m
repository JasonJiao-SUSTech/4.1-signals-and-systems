clear;clc;close all;
load ctftmod.mat
z = [dash dash dot dot];
figure
plot(t(1:length(z)),z)
grid on
title('z(t): the letter Z in Morse code')
xlabel('t')
length(z)
max(abs(z))
