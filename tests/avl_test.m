% TEST SUITE RUN FUNCTIONS CREATED BY GENERATIVE AI

function avl_test()

dir = fileparts(mfilename('fullpath'));
cd(dir); cd('..');
addpath('./core')

results = struct('name', {}, 'ok', {}, 'msg', {});
rng(1);

run('Valid random 20-AVL', @() verifyAVL(makeAVL(randperm(50,20))))


nFail = sum(~[results.ok]);
fprintf('\n%d tests, %d passed, %d failed\n', numel(results), numel(results)-nFail, nFail);
if nFail > 0
    error('mh_test:failures', '%d test(s) failed.', nFail);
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
    ws = warning('off', 'all');
    try
        fcn();
        [msg, ~] = lastwarn;
        record(name, ~isempty(msg), 'expected a warning, none issued');
    catch e
        record(name, false, ['error instead of warning: ' e.message]);
    end
    warning(ws);
end

function record(name, ok, msg)
    results(end+1) = struct('name', name, 'ok', ok, 'msg', msg);
    if ok
        fprintf('  PASS  %s\n', name);
    else
        fprintf('  FAIL  %s  (%s)\n', name, msg);
    end
end

function verifyAVL(avl)
    function logical = recurse(subtree)
        if isempty(subtree); logical = 1; return; end

        left = 1; right = 1;
        if ~isempty(subtree.Left)
            left = (subtree.Value > subtree.Left.Value);
        end
        if ~isempty(subtree.Right)
            right = (subtree.Value <= subtree.Right.Value);
        end

        logical = left && right...
                  && recurse(subtree.Left)...
                  && recurse(subtree.Right);
    end

    root = avl.Root;
    if ~isempty(root)
        assert(recurse(root));
    end
end

function avl = makeAVL(perms)
    avl = AVL();
    for i = 1:length(perms)
        avl.Add(perms(i));
    end
end

end