function problem = load_cached_problem(problem_group, problem_name)
% LOAD_CACHED_PROBLEM Load and cache a problem definition for PSO wrappers.

persistent problem_cache

if isempty(problem_cache)
    problem_cache = struct();
end

cache_key = matlab.lang.makeValidName(sprintf('%s_%s', problem_group, problem_name));
if ~isfield(problem_cache, cache_key)
    problem_cache.(cache_key) = load_problem_definition(problem_group, problem_name);
end

problem = problem_cache.(cache_key);
end
