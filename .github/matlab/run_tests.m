% Run src/matlab/test_galahad_all.m and fail if any package test failed.
%
% test_galahad_all prints its totals and then clears the workspace, so its
% output is captured and the totals are read from it. It does not report
% why a package raised an error, so those packages are run again, one at a
% time, to show the error.

out = evalc('test_galahad_all');
disp(out);

failures = regexp(out, 'Total failures:\s+(\d+)', 'tokens', 'once');
errors = regexp(out, 'Total fatal errors:\s+(\d+)', 'tokens', 'once');
if isempty(failures) || isempty(errors)
    error('test_galahad_all did not report its totals');
end
failures = str2double(failures{1});
errors = str2double(errors{1});

if errors > 0
    packages = regexp(out, '\*+ Testing (\w+) \*+', 'tokens');
    for i = 1:numel(packages)
        package = lower(packages{i}{1});
        try
            evalc(['test_galahad_' package]);
        catch exception
            fprintf('%s: %s\n', upper(package), exception.message);
        end
    end
end

if failures > 0 || errors > 0
    error('%d package test(s) failed and %d raised an error', ...
          failures, errors);
end
