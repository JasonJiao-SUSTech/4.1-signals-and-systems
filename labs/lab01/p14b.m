clear;clc;close all;

nx = -5:9;
x = zeros(1,15);
for k = 1:15
    if nx(k) >= 0
        x(k) = 1;
    end
end

ny = -6:9;
y = zeros(1,16);
for k = 1:16
    if ny(k) >= 0
        y(k) = y(k) + 1;
    end
    if ny(k)+1 >= 0
        y(k) = y(k) + 1;
    end
end

x
y

figure
stem(nx,x)
grid on
title('x[n] = u[n]')

figure
stem(ny,y)
grid on
title('y[n] = x[n] + x[n+1]')
