clear;clc;close all;

Nlist = [8 32 64 128 256];
dtfscomps = zeros(1,5);
fftcomps = zeros(1,5);
tfft = zeros(1,5);

for i = 1:5
    N = Nlist(i);
    x = (0.9).^(0:N-1);
    tic
    X = fft(x);
    tfft(i) = toc;
    dtfscomps(i) = 2*N^2;
    fftcomps(i) = 1.5*N*log2(N);
end

figure
loglog(Nlist,dtfscomps,'-o')
hold on
loglog(Nlist,fftcomps,'-s')
grid on
legend('dtfs','fft')
xlabel('N')
title('operations vs N')

dtfscomps
fftcomps
tfft
