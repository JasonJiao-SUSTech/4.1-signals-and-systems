clear;clc;close all;

Nlist = [8 32 64 128 256];
dtfscomps = zeros(1,5);
tdtfs = zeros(1,5);

for i = 1:5
    N = Nlist(i);
    x = (0.9).^(0:N-1);
    tic
    a = dtfs(x,0);
    tdtfs(i) = toc;
    dtfscomps(i) = 2*N^2;
end

Nlist
dtfscomps
tdtfs
