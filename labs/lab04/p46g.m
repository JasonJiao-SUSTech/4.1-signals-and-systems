clear;clc;close all;
load ctftmod.mat
m1 = 2*lsim(bf,af,x.*cos(2*pi*f1*t),t);
m2 = 2*lsim(bf,af,x.*sin(2*pi*f2*t),t);
m3 = 2*lsim(bf,af,x.*sin(2*pi*f1*t),t);
figure
plot(t,m2)
grid on
title('m_2(t) recovered from x(t)')
xlabel('t')
figure
plot(t,m3)
grid on
title('m_3(t) recovered from x(t)')
xlabel('t')
% polarity convention: positive peak -> '-', negative peak -> '.'
sig = {m1,m2,m3};
name = {'m1','m2','m3'};
sym = cell(1,3);
for i = 1:3
    s = '';
    for k = 1:4
        seg = (k-1)*2000+(1:2000);
        if max(sig{i}(seg)) > 10
            s = [s '-'];
        elseif min(sig{i}(seg)) < -10
            s = [s '.'];
        end
    end
    sym{i} = s;
    fprintf('%s = %s\n', name{i}, s);
end
code   = {'-..','...','.--.'};
letter = {'D','S','P'};
word = '';
for i = 1:3
    j = find(strcmp(code,sym{i}));
    word = [word letter{j}];
end
fprintf('message: %s\n', word);
