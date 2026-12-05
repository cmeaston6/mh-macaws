function q1_figure2()

% ------
% Specifying question parameters
% ------

unconstrainedF = @(x) exp(-5 * (x-0.5).^2) .* cos(3*pi*x) + 1;
domain = @(x) (x>=0).*(x<=1);
f = @(x) domain(x) .* unconstrainedF(x);


% ------
% Specifying algorithm parameters
% ------
x0 = 0;
n = 1000;
b = 5000;
sampler1 = @(cond) cond + 0.05*randn();
sampler2 = @(cond) cond + 0.5*randn();
sampler3 = @(cond) cond + randn();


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
set1 = metropolis_hastings(f,x0,n,Burnin=b,ProposalSampler=sampler1);
set2 = metropolis_hastings(f,x0,n,Burnin=b,ProposalSampler=sampler2);
set3 = metropolis_hastings(f,x0,n,Burnin=b,ProposalSampler=sampler3);

fig = figure;
tiledlayout(1,3);
nexttile;
plot_trace(set1,0.5);
ax = nexttile;
plot_trace(set2,0.5);
nexttile;
plot_trace(set3,0.5);

legend(ax, {'Samples','Mean','Median'});

figure_exporter("q1_trace_2",fig,3,1);