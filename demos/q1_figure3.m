function q1_figure3()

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
n = 1000000;
k = 40;
sampler = @(cond) cond + 0.2*randn();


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
samples = metropolis_hastings(f,x0,n,ProposalPDF=@(~,~) 1,ProposalSampler=sampler);

fig = figure;
plot_posterior(f,samples,k,Integrate=true);

legend('Relative Freq. Hist.', 'Scaled Target Density Function')

figure_exporter("q1_histogram",fig,1,0.5)