% TEST SUITE CREATED BY GENERATIVE AI
% (Plan to rebuild, initial version is simply to test the mh algorithm)

function mh_test()
% MH_TEST  Short test suite for metropolis_hastings.m
% Expected layout: project/core/metropolis_hastings.m, project/tests/mh_test.m
% Output convention: S is d-by-N (rows = dimension of x0, columns = samples).

%% ---------------- CONFIG ----------------
mhFolder        = fullfile(fileparts(mfilename('fullpath')), '..', 'core');
targetIsLog     = false;  % true if f returns log-density
optionsAsStruct = false;  % true if options is a struct, false if name-value pairs
verbose         = true;   % print debug values in t_normal1d
%% ----------------------------------------

addpath(mhFolder);
cleanup = onCleanup(@() rmpath(mhFolder)); %#ok<NASGU>

results = struct('name', {}, 'ok', {}, 'msg', {});
rng(42);

wrap = @(pdf) wrapTarget(pdf, targetIsLog);

normPdf = @(x) exp(-0.5*sum(x(:).^2)) / (2*pi)^(numel(x)/2);
normF   = wrap(normPdf);

%% ===== 1. Expected results =====
run('1D standard normal: mean/std', @() t_normal1d());
run('2D shifted Gaussian: mean/std', @() t_normal2d());
run('3D Gaussian: dimensions and mean', @() t_normal3d());
run('Default proposal (no options) runs', @() t_default());
run('Custom sampler + PDF (Gamma(3,1) target)', @() t_gamma());
run('Burnin accepted and size sensible', @() t_burnin());
run('Reproducible with same rng seed', @() t_repro());

%% ===== 2. Incorrect sizes =====
x2 = [0; 0];
okSamp = @(x) x + randn(size(x));
okPdf  = @(x,y) normPdf(y - x);

runErr('Sampler returns scalar for vector input', ...
    @() mh(normF, x2, 100, 'ProposalSampler', @(x) randn(), 'ProposalPDF', okPdf));
runErr('Sampler returns wrong dimension', ...
    @() mh(normF, x2, 100, 'ProposalSampler', @(x) randn(3,1), 'ProposalPDF', okPdf));
runErr('Sampler returns non-numeric', ...
    @() mh(normF, x2, 100, 'ProposalSampler', @(x) 'a', 'ProposalPDF', okPdf));
runErr('Sampler returns NaN', ...
    @() mh(normF, x2, 100, 'ProposalSampler', @(x) nan(size(x)), 'ProposalPDF', okPdf));
runErr('Target returns vector instead of scalar', ...
    @() mh(@(x) [1; 1], x2, 100));
runErr('Target returns non-numeric', ...
    @() mh(@(x) 'a', x2, 100));
runErr('Target returns empty', ...
    @() mh(@(x) [], x2, 100));
runErr('Target takes no input', ...
    @() mh(@() 1, x2, 100));
runErr('ProposalPDF returns vector instead of scalar', ...
    @() mh(normF, x2, 100, 'ProposalSampler', okSamp, 'ProposalPDF', @(x,y) [1; 1]));
runErr('ProposalPDF takes one argument only', ...
    @() mh(normF, x2, 100, 'ProposalSampler', okSamp, 'ProposalPDF', @(x) 1));
runErr('x0 empty', ...
    @() mh(normF, [], 100));
runErr('x0 non-numeric', ...
    @() mh(normF, 'abc', 100));
runErr('x0 contains NaN', ...
    @() mh(normF, [NaN; 0], 100));
runErr('f not a function handle', ...
    @() mh(5, x2, 100));
runErr('Sampler not a function handle', ...
    @() mh(normF, x2, 100, 'ProposalSampler', 5, 'ProposalPDF', okPdf));

%% ===== 3. Sampler / PDF pairing warnings =====
runWarn('ProposalPDF without ProposalSampler', ...
    @() mh(normF, x2, 100, 'ProposalPDF', okPdf));
runWarn('ProposalSampler without ProposalPDF', ...
    @() mh(normF, x2, 100, 'ProposalSampler', okSamp));

%% ===== 4. Bad parameters =====
runErr('Negative n',            @() mh(normF, x2, -5));
runErr('Zero n',                @() mh(normF, x2, 0));
runErr('Non-integer n',         @() mh(normF, x2, 10.5));
runErr('NaN n',                 @() mh(normF, x2, NaN));
runErr('Inf n',                 @() mh(normF, x2, Inf));
runErr('Vector n',              @() mh(normF, x2, [10 20]));
runErr('Non-numeric n',         @() mh(normF, x2, 'ten'));
runErr('Negative Burnin',       @() mh(normF, x2, 100, 'Burnin', -1));
runErr('Burnin > n',            @() mh(normF, x2, 100, 'Burnin', 500));
runErr('Burnin == n',           @() mh(normF, x2, 100, 'Burnin', 100));
runErr('Non-integer Burnin',    @() mh(normF, x2, 100, 'Burnin', 2.5));
runErr('NaN Burnin',            @() mh(normF, x2, 100, 'Burnin', NaN));
runErr('Vector Burnin',         @() mh(normF, x2, 100, 'Burnin', [1 2]));
runErr('Unknown option name',   @() mh(normF, x2, 100, 'NotAnOption', 1));
runErr('Zero density at x0',    @() mh(wrap(@(x) 0*sum(x)), x2, 100));
runErr('Too few inputs',        @() metropolis_hastings(normF, x2));

%% ===== Summary =====
nFail = sum(~[results.ok]);
fprintf('\n%d tests, %d passed, %d failed\n', numel(results), numel(results)-nFail, nFail);
if nFail > 0
    error('mh_test:failures', '%d test(s) failed.', nFail);
end

%% ---------------- Nested helpers ----------------
    function samples = mh(f, x0, n, varargin)
        if optionsAsStruct
            opts = struct(varargin{:});
            samples = metropolis_hastings(f, x0, n, opts);
        else
            samples = metropolis_hastings(f, x0, n, varargin{:});
        end
    end

    function run(name, fcn)
        try
            fcn();
            record(name, true, '');
        catch e
            record(name, false, e.message);
        end
    end

    function runErr(name, fcn)
        % Passes only if an error is thrown
        try
            fcn();
            record(name, false, 'expected an error, none thrown');
        catch
            record(name, true, '');
        end
    end

    function runWarn(name, fcn)
        % Passes only if a warning is issued and no error is thrown
        lastwarn('');
        ws = warning('off', 'backtrace'); %#ok<NASGU>
        try
            fcn();
            [msg, ~] = lastwarn;
            record(name, ~isempty(msg), 'expected a warning, none issued');
        catch e
            record(name, false, ['error instead of warning: ' e.message]);
        end
    end

    function record(name, ok, msg)
        results(end+1) = struct('name', name, 'ok', ok, 'msg', msg);
        if ok
            fprintf('  PASS  %s\n', name);
        else
            fprintf('  FAIL  %s  (%s)\n', name, msg);
        end
    end

    function checkRows(S, n, burn, d)
        % S must be d-by-N with N = n or n-burn
        assert(size(S,1) == d, 'got %d rows, expected %d (dimension of x0)', size(S,1), d);
        c = size(S, 2);
        assert(any(c == [n, n - burn]), 'got %d columns, expected %d or %d', c, n, n - burn);
        assert(all(isfinite(S(:))), 'non-finite samples');
    end

    function t_normal1d()
        n = 30000; burn = 2000;
        S = mh(normF, 0, n, 'Burnin', burn);
        if verbose
            fprintf('    size(S)     = [%s]\n', num2str(size(S)));
            fprintf('    mean / std  = %.3f / %.3f (expected 0 / 1)\n', mean(S(:)), std(S(:)));
            fprintf('    min / max   = %.3f / %.3f\n', min(S(:)), max(S(:)));
            fprintf('    accept rate = %.3f\n', mean(diff(S(:)) ~= 0));
            fprintf('    first 5     = %s\n', num2str(S(1:5)));
        end
        checkRows(S, n, burn, 1);
        assert(abs(mean(S)) < 0.15, 'mean = %.3f', mean(S));
        assert(abs(std(S) - 1) < 0.15, 'std = %.3f', std(S));
    end

    function t_normal2d()
        mu = [1; -2];
        f2 = wrap(@(x) exp(-0.5*sum((x(:)-mu).^2)));
        n = 30000; burn = 2000;
        S = mh(f2, [0; 0], n, 'Burnin', burn);
        checkRows(S, n, burn, 2);
        m = mean(S, 2); s = std(S, 0, 2);
        assert(all(abs(m - mu) < 0.2), 'mean = [%.2f %.2f]', m);
        assert(all(abs(s - 1) < 0.2), 'std = [%.2f %.2f]', s);
    end

    function t_normal3d()
        mu = [0; 3; -1];
        f3 = wrap(@(x) exp(-0.5*sum((x(:)-mu).^2)));
        n = 40000; burn = 3000;
        S = mh(f3, [0; 0; 0], n, 'Burnin', burn);
        checkRows(S, n, burn, 3);
        m = mean(S, 2);
        assert(all(abs(m - mu) < 0.25), 'mean = [%.2f %.2f %.2f]', m);
    end

    function t_default()
        S = mh(normF, 0, 500);
        checkRows(S, 500, 0, 1);
    end

    function t_gamma()
        % Target x^2 e^-x on x>0 (mean 3); independent lognormal proposal
        g = wrap(@(x) (x>0) * (x^2 * exp(-x)));
        samp = @(x) exp(1 + randn());
        pdf  = @(x,y) 1./(y*sqrt(2*pi)) .* exp(-(log(y)-1).^2/2);
        n = 30000; burn = 2000;
        S = mh(g, 1, n, 'ProposalSampler', samp, 'ProposalPDF', pdf, 'Burnin', burn);
        checkRows(S, n, burn, 1);
        assert(all(S > 0), 'samples outside support');
        assert(abs(mean(S) - 3) < 0.3, 'mean = %.3f (expected 3)', mean(S));
    end

    function t_burnin()
        S = mh(normF, 0, 1000, 'Burnin', 200);
        checkRows(S, 1000, 200, 1);
        S0 = mh(normF, 0, 1000, 'Burnin', 0);
        checkRows(S0, 1000, 0, 1);
    end

    function t_repro()
        rng(7); A = mh(normF, 0, 200);
        rng(7); B = mh(normF, 0, 200);
        assert(isequal(A, B), 'same seed gave different output');
    end
end

function g = wrapTarget(pdf, isLog)
    if isLog
        g = @(x) log(pdf(x));
    else
        g = pdf;
    end
end
