function samples = metropolis_hastings(f, x0, n, options)

% ------
% Explicit argument typing
% ------
arguments
    % The target density, f
    f (1,1) function_handle

    % The initial value (set), x0
    x0 (:,1) double...
        {   mustBeFinite,...
            mustBeReal,...
            mustBeNumeric,...
            mustBeNonempty   }

    % The desired sample size, n
    n (1,1) double...
        {   mustBePositive,...
            mustBeReal,...
            mustBeInteger   } = 1

    % The proposal dist sampler and pdf
    % Defaults later to unit-var n-dist (which is conditionally symmetric)
    options.ProposalSampler function_handle = function_handle.empty
    options.ProposalPDF function_handle = function_handle.empty

    % The desired burn-in, defaults to to 10% of n
    options.Burnin (1,1) double...
        {   mustBeNonnegative,...                                                                                                                                           
            mustBeReal,...
            mustBeInteger   } = floor(0.1*n)
end


% ------
% Precautionary check on the proposal functions
% ------
samplerExists = ~isempty(options.ProposalSampler);
pdfExists = ~isempty(options.ProposalPDF);

% Warn if sampler and pdf matching is unclear
if xor(samplerExists, pdfExists)
    warning...
        (   'MetropolisHastings:Parameters:Proposal',...
            'Providing only ProposalSampler OR ProposalPDF is unsafe.'   )
end

% Set defaults if proposals not provided
if samplerExists; sampler = options.ProposalSampler;
else; sampler = @(cond) cond + randn(size(x0)); end

if pdfExists; pdf = options.ProposalPDF;
else; pdf = @(x,cond) 1; end

% Warn if x0 has 0 density
if f(x0) == 0
    warning...
        (   'MetropolisHastings:Parameters:ZeroDensity',...
            'The provided target density gives 0 density at x0.'   )
end


% ------
% Sanity check on the proposal and target density functions
% ------

% Check sampler takes 1 argument
assert...
    (   nargin(sampler) == 1,...
        'MetropolisHastings:Parameters:ProposalSampler',...
        'ProposalSampler must take 1 input argument'   )

testSample = sampler(x0); testSample = testSample(:);
% Check sampler returns a vector of correct size
assert...
    (   isequal(size(testSample), size(x0)),...
        'MetropolisHastings:Parameters:ProposalSampler',...
        'ProposalSampler must return a vector of size matching x0'   )

testDensity = f(testSample);
% Check target density function returns a scalar
assert...
    (   isscalar(testDensity) && isnumeric(testDensity)...
        && isreal(testDensity) && isfinite(testDensity),...
        'MetropolisHastings:Parameters:TargetDensity',...
        'Target density function must return a scalar value'  )

% Check proposal pdf takes 2 arguments
assert...
    (   nargin(pdf) == 2,...
        'MetropolisHastings:Parameters:ProposalPDF',...
        'ProposalPDF must take 2 arguments'   )

testPDF = pdf(x0,testSample);
% Check proposal pdf returns a scalar
assert...
    (   isscalar(testPDF) && isnumeric(testPDF)...
        && isreal(testPDF) && isfinite(testPDF),...
        'MetropolisHastings:Parameters:ProposalPDF',...
        'ProposalPDF must return a scalar value'   )


% ------
% Perform the Metropolis Hastings Algorithm
% ------
samples = zeros(length(x0),n);
lastSample = x0;
lastF = f(x0);


% Iterate from 1-burn to n, to avoid leaving burnin values in samples
for i = 1-options.Burnin:n
    % Generate candidate and target density
    cand = sampler(lastSample); cand = cand(:);
    newF = f(cand);

    % Compute ratios (preamble to acceptance ratio)
    metropolisRatio = newF / lastF;
    hastingsRatio = pdf(lastSample,cand) / pdf(cand,lastSample);

    % Determine candidate acceptance
    acceptanceRatio = metropolisRatio * hastingsRatio;
    accept = acceptanceRatio > rand();

    % Update lastSample and add to samples if not in burnin
    if accept; lastSample = cand; lastF = newF; end
    if i > 0; samples(:,i) = lastSample; end
end