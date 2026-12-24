clear;clc;close all;
load ctftmod.mat
ud = x.*cos(2*pi*f1*t);
m1 = 2*lsim(bf,af,ud,t);
figure
plot(t,m1)
grid on
title('m_1(t) recovered from x(t)')
xlabel('t')
for k = 1:4
    seg = (k-1)*2000+(1:2000);
    [mx,ix] = max(m1(seg));
    [mn,in] = min(m1(seg));
    fprintf('slot %d: max %7.2f at t = %.3f, min %7.2f at t = %.3f\n', ...
            k, mx, t(seg(ix)), mn, t(seg(in)));
end
