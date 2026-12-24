clear;clc;close all;

load lineup_new.mat
y = y_n(:)';

Ryy = conv(y,fliplr(y));
lag = -(length(y)-1):(length(y)-1);

figure
plot(lag,Ryy)
grid on
title('Ryy[n]')
xlabel('lag n')

m = length(y);
Rpos = Ryy(m:end);
n0 = 200;
[pk,idx] = max(Rpos(n0+1:end));
Nest = idx+n0-1

r = pk/Rpos(1);
alphaest = (1-sqrt(1-4*r^2))/(2*r)

figure
plot(0:2000,Rpos(1:2001))
grid on
title('Ryy[n], n = 0..2000')
xlabel('n')

x  = x(:)';
xd = [zeros(1,Nest) x(1:end-Nest)];
e  = y-x;
alpha2 = sum(e.*xd)/sum(xd.*xd)
