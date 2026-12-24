clear;clc;close all;
%% Lab 1 - 2.10 Echo Cancellation via Inverse Filtering
%  Use: lineup.mat -> y (N=1000, alpha=0.5); lineup_n.mat -> y_n (unknown N, alpha)
if ~exist('figs','dir'); mkdir('figs'); end
% white background to match report style
set(0,'DefaultFigureColor','w');
set(0,'DefaultAxesColor','w');
set(0,'DefaultAxesGridColor',[0.8 0.8 0.8]);
set(0,'DefaultAxesGridAlpha',1);
set(0,'DefaultAxesXColor',[0 0 0]);
set(0,'DefaultAxesYColor',[0 0 0]);
set(0,'DefaultAxesZColor',[0 0 0]);
set(0,'DefaultTextColor',[0 0 0]);
set(0,'DefaultLegendTextColor',[0 0 0]);

%% ===== Known parameters for 2.10(a-e) =====
N = 1000;
alpha = 0.5;
load lineup.mat            % gives y, y2, y3  (only y used)
y = y(:);                  % column
fs = 8192;
fprintf('Loaded lineup: length(y)=%d\n', length(y));

%% ===== (a) Impulse response he of echo system y[n]=x[n]+alpha x[n-N], 0<=n<=1000 =====
he = zeros(N+1,1);        % n = 0..1000
he(1)   = 1;              % delta[n]
he(N+1) = alpha;          % alpha*delta[n-N]
fprintf('(a) he: he(1)=%.4f, he(N+1)=%.4f, nonzeros at n=%d,%d\n', ...
        he(1), he(N+1), 0, N);

figure('Visible','off','Color','w','Position',[100 100 900 350]);
stem(0:N, he,'filled','.','Color',[0 0.45 0.74],'MarkerSize',6); grid on;
xlabel('n'); ylabel('h_e[n]');
title('(a) Echo system impulse response h_e[n] = \delta[n]+\alpha\delta[n-N], N=1000,\alpha=0.5');
xlim([-50 1050]);
print(gcf,'-dpng','-r150','figs/p210a_he.png');

%% ===== (c) Impulse response her of inverse system, via filter, 4001 samples =====
d = [1 zeros(1,4000)];                 % impulse input
a_coef = [1 zeros(1,N-1) alpha];       % denominator: z[n]+alpha z[n-N]=y[n]
her = filter(1, a_coef, d);           % 4001 samples
her = her(:);
fprintf('(c) her nonzeros:');
nz = find(abs(her)>1e-9);
for k=1:numel(nz); fprintf('  n=%d: %.4f', nz(k)-1, her(nz(k))); end
fprintf('\n');

figure('Visible','off','Color','w','Position',[100 100 900 350]);
stem(0:4000, her,'filled','.','Color',[0 0.45 0.74],'MarkerSize',5); grid on;
xlabel('n'); ylabel('h_{er}[n]');
title('(c) Echo-removal impulse response h_{er}[n] (4001 samples, truncated)');
xlim([-100 4100]);
print(gcf,'-dpng','-r150','figs/p210c_her.png');

%% ===== (d) Remove echo from y using z=filter(1,a,y) =====
z = filter(1, a_coef, y);
fprintf('(d) length(y)=%d, length(z)=%d\n', length(y), length(z));

figure('Visible','off','Color','w','Position',[100 100 900 300]);
plot(0:length(y)-1, y,'Color',[0 0.45 0.74]); grid on;
xlabel('n (sample)'); ylabel('y[n]');
title('(d)-1 Echoed speech y[n] = x[n] + \alpha x[n-N]');
print(gcf,'-dpng','-r150','figs/p210d_y.png');

figure('Visible','off','Color','w','Position',[100 100 900 300]);
plot(0:length(z)-1, z,'Color',[0.85 0.33 0.10]); grid on;
xlabel('n (sample)'); ylabel('z[n]');
title('(d)-2 Echo-removed output z[n]');
print(gcf,'-dpng','-r150','figs/p210d_z.png');

% zoom a segment around the echo region for visual comparison
figure('Visible','off','Color','w','Position',[100 100 900 400]);
subplot(2,1,1); plot(0:length(y)-1, y,'Color',[0 0.45 0.74]); grid on;
xlim([2000 4000]); ylabel('y[n]'); title('Zoom 2000<n<4000: echoed vs cleaned');
subplot(2,1,2); plot(0:length(z)-1, z,'Color',[0.85 0.33 0.10]); grid on;
xlim([2000 4000]); ylabel('z[n]'); xlabel('n (sample)');
print(gcf,'-dpng','-r150','figs/p210d_zoom.png');

%% ===== (e) Cascade overall impulse response hoa = conv(he,her) =====
hoa = conv(he, her);
fprintf('(e) length(hoa)=%d\n', length(hoa));
fprintf('(e) hoa(1)=%.4f (expect 1)\n', hoa(1));
fprintf('(e) hoa at n=1000,2000,3000,4000: %.4f %.4f %.4f %.4f\n', ...
        hoa(1001), hoa(2001), hoa(3001), hoa(4001));
fprintf('(e) residual at n=5000: %.4f (expect 0.5*0.0625=0.03125)\n', hoa(5001));

figure('Visible','off','Color','w','Position',[100 100 900 350]);
stem(0:length(hoa)-1, hoa,'filled','.','Color',[0 0.45 0.74],'MarkerSize',5); grid on;
xlabel('n'); ylabel('h_{oa}[n]');
title('(e) Cascade impulse response h_{oa}=h_e*h_{er} (not exactly a unit impulse)');
print(gcf,'-dpng','-r150','figs/p210e_hoa.png');

%% ===== (f) Autocorrelation to estimate N and alpha =====
% --- validate method on known y (N=1000, alpha=0.5) ---
L = length(y);
lag = -(L-1):(L-1);
Ryy = conv(y, flipud(y));            % autocorrelation y[n]*y[-n]
c = L;                               % index of lag 0
R0 = Ryy(c);
% secondary peak in positive lags, skip near 0 (pitch region)
search = (lag>=200 & lag<=3000);
[~,idx] = max(Ryy(search));
lagPos = lag(search);
N_known_est = lagPos(idx);
R_N_known = Ryy(c + N_known_est);
r_known = R_N_known / R0;
fprintf('(f-val) known y: Ryy[0]=%.4e, secondary peak at lag=%d, Ryy[N]=%.4e, ratio=%.4f\n', ...
        R0, N_known_est, R_N_known, r_known);
% invert r = a/(1+a^2) -> smaller root a=(1-sqrt(1-4r^2))/(2r)
a_inv_known = (1 - sqrt(1-4*r_known^2))/(2*r_known);
fprintf('(f-val) inverted alpha = %.4f (true 0.5)\n', a_inv_known);

figure('Visible','off','Color','w','Position',[100 100 900 350]);
plot(lag, Ryy,'Color',[0 0.45 0.74]); grid on;
xlabel('lag n'); ylabel('R_{yy}[n]');
title('(f)-1 Autocorrelation R_{yy}[n] of known y (N=1000,\alpha=0.5): peaks at 0 and \pmN');
xlim([-3000 3000]);
hold on; plot([-N_known_est N_known_est], [R0 R0],'rx'); hold off;
print(gcf,'-dpng','-r150','figs/p210f_Ryy_known.png');

% --- estimate on y_n (unknown N, alpha) ---
load lineup_n.mat
yn = y_n(:);
L2 = length(yn);
lag2 = -(L2-1):(L2-1);
Ryy2 = conv(yn, flipud(yn));
c2 = L2;
R0_2 = Ryy2(c2);
search2 = (lag2>=200 & lag2<=3000);
[~,idx2] = max(Ryy2(search2));
lagPos2 = lag2(search2);
N_new = lagPos2(idx2);
R_N_new = Ryy2(c2 + N_new);
r_new = R_N_new / R0_2;
a_inv_new = (1 - sqrt(1-4*r_new^2))/(2*r_new);
fprintf('(f-new) y_n: length=%d, Ryy[0]=%.4e, secondary peak at lag=%d, Ryy[N]=%.4e, ratio=%.4f\n', ...
        L2, R0_2, N_new, R_N_new, r_new);
fprintf('(f-new) estimated N = %d, estimated alpha = %.4f (direct ratio=%.4f)\n', ...
        N_new, a_inv_new, r_new);

figure('Visible','off','Color','w','Position',[100 100 900 350]);
plot(lag2, Ryy2,'Color',[0.85 0.33 0.10]); grid on;
xlabel('lag n'); ylabel('R_{yy}[n]');
title(sprintf('(f)-2 Autocorrelation of y\\_n: secondary peak at lag=%d => N estimate', N_new));
xlim([-3000 3000]);
hold on; plot([-N_new N_new], [R0_2 R0_2],'kx'); hold off;
print(gcf,'-dpng','-r150','figs/p210f_Ryy_new.png');

% zoom around the new secondary peak
figure('Visible','off','Color','w','Position',[100 100 900 350]);
plot(lag2, Ryy2,'Color',[0.85 0.33 0.10]); grid on;
xlabel('lag n'); ylabel('R_{yy}[n]');
title(sprintf('(f)-3 Zoom around echo peak at lag=%d', N_new));
xlim([N_new-150 N_new+150]);
print(gcf,'-dpng','-r150','figs/p210f_Ryy_new_zoom.png');

fprintf('=== DONE ===\n');
