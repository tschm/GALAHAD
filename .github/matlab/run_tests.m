function run_tests
% Run the package tests listed in src/matlab/test_galahad_all.m, one at a
% time, and fail if any of them fails or raises an error.
%
% Each test_galahad_<package>.m is a script that leaves the inform
% structure of its last solve in the workspace; a test fails if
% inform.status is nonzero. The tests are run here, rather than through
% test_galahad_all, so that the error each one raises is reported, and so
% that, should a package crash Matlab, the log shows which one it was.

all = fileread(which('test_galahad_all'));
packages = regexp(all, '(?m)^\s*test_galahad_(\w+)\s*$', 'tokens');
packages = unique(cellfun(@(c) c{1}, packages, 'UniformOutput', false), ...
                  'stable');

failed = {};
for i = 1:numel(packages)
    package = packages{i};
    fprintf('******* Testing %s *******\n', upper(package));
    [ok, message] = run_one(['test_galahad_' package]);
    if ok
        fprintf('******* %s: ok\n', upper(package));
    else
        fprintf('******* %s: FAILED: %s\n', upper(package), message);
        failed{end + 1} = upper(package); %#ok<AGROW>
    end
end

fprintf('\n%d of %d package tests passed\n', ...
        numel(packages) - numel(failed), numel(packages));
if ~isempty(failed)
    error('failed: %s', strjoin(failed, ', '));
end
end

function [ok, message] = run_one(test)
% Run the test script in a workspace of its own and check inform.status.
% The scripts start with clear, so nothing set before eval survives it.
try
    eval(test);
    if ~exist('inform', 'var')
        ok = false;
        message = 'no inform structure was left by the test';
    elseif inform.status ~= 0
        ok = false;
        message = sprintf('inform.status = %d', inform.status);
    else
        ok = true;
        message = '';
    end
catch exception
    ok = false;
    message = exception.message;
end
end
