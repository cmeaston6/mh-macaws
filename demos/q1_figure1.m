function q1_figure1()

% ------
% Specifying question parameters
% ------

unconstrainedF = @(x) exp(-5 * (x-0.5).^2) .* cos(3*pi*x) + 1;
domain = @(x) (x>=0).*(x<=1);
f = @(x) domain(x) .* unconstrainedF(x);


% ------
% Specifying algorithm parameters
% ------
x0_1 = 0.35;
x0_2 = 0.65;
b = 0;
n = 1000;
sampler = @(cond) cond + 0.5*randn();


% ------
% Generate random samples with Metropolis Hastings
% ------

% Bring in the core functions folder
dir = fileparts(mfilename('fullpath'));
cd(dir); cd('..');
addpath('./core')

% Set seed for reproducible figure
rng(1);

% Plot our samples
set1 = metropolis_hastings(f,x0_1,n,Burnin=b, ProposalSampler=sampler);
set2 = metropolis_hastings(f,x0_2,n,Burnin=b, ProposalSampler=sampler);

fig = figure;
tiledlayout(1,2);
nexttile;
plot_trace(set1,0.1);
ax = nexttile;
plot_trace(set2,0.1);

legend(ax, {'Samples','Mean','Percentiles (10\%)'});

figure_exporter("q1_trace_1",fig,2,0.8);