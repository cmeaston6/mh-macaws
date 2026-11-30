function q1_defaults(options)

arguments
    options.x0 (1,1) double...
        {   mustBeInteger,...
            mustBeNonnegative   } = 0

    options.Anchor (1,1) string = "start"

    options.Integrate (1,1) logical...
        {   mustBeNumericOrLogical   } = 1

    options.Bins (1,1) double...
        {   mustBeInteger,...
            mustBeNonnegative   } = 0

    options.Quartile (1,1) double...
        {   mustBeBetween(options.Quartile, 0, 0.5)   } = 0.25

    options.Seed (1,1) double...
        {   mustBeInteger   } = 1
end

while true
    inp = input("Input sample count (or q to terminate): ", "s");
    
    if strcmpi(strtrim(inp), "q")
        close
        exit;
    end

    n = str2double(inp);

    if isfinite(n) && n > 0 && mod(n,1) == 0
        break;
    end
    fprintf("Input, '%s', is not a valid sample size\n", string(inp))
end
if options.Bins == 0
    options.Bins = max(1,round(n/1000));
end


% ------
% Specifying question parameters
% ------

unconstrainedF = @(x) exp(-5 * (x-0.5).^2) .* cos(3*pi*x) + 1;
domain = @(x) (x>=0).*(x<=1);

f = @(x) domain(x) .* unconstrainedF(x);

opts = {   'Domain', [0,1],...
           'Anchor', options.Anchor,...
           'Integrate', options.Integrate   };


% ------
% Generate random samples with Metropolis Hastings
% ------

% Bring in the core functions folder
dir = fileparts(mfilename('fullpath'));
cd(dir); cd('..');
addpath('./core')

% Set seed for reproducible figure
rng(options.Seed);

samples = metropolis_hastings(f,options.x0,n);

figure;
plot_posterior(f,samples,options.Bins,opts{:});
figure;
plot_trace(samples,options.Quartile);