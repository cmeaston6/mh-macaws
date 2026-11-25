% ------
% Specifying question parameters
% ------

unconstrainedF = @(x) exp(-5 * (x-0.5).^2) .* cos(3*pi*x) + 1;
domain = @(x) (x>=0).*(x<=1);

f = @(x) domain(x) .* unconstrainedF(x);
x0 = 0;
n = 10000;

opts = {   'Domain', [0,1],...
           'Anchor', 'start',...
           'Integrate', 1   };


% ------
% Generate random samples with Metropolis Hastings
% ------

% Bring in the core functions folder
dir = fileparts(mfilename('fullpath'));
cd(dir); cd('..');
addpath('./core')

% Set seed for reproducible figure
rng(1);

samples = metropolis_hastings(f,x0,n);

figure;
plot_posterior(f,samples,10,opts{:});
figure;
plot_trace(samples,0.25);