function opts = default_options(problem, user_opts)
% DEFAULT_OPTIONS Build the default solver options for a problem.

defaults = struct();
defaults.max_iter = problem.default_max_iter;
defaults.alpha = problem.default_alpha;
defaults.tol_stationarity = problem.default_stationarity_tol;
defaults.stop_patience = 1;
defaults.update_scale = 1 / problem.N;
defaults.eig_cluster_abs_tol = 1e-5;
defaults.eig_cluster_rel_tol = 1e-8;
defaults.active_tol = 1e-10;
defaults.verbose = false;
defaults.sdpt3 = struct();

if nargin < 2 || isempty(user_opts)
    opts = defaults;
    return;
end

opts = defaults;
fields = fieldnames(user_opts);
for k = 1:numel(fields)
    name = fields{k};
    value = user_opts.(name);
    if isempty(value)
        continue;
    end

    if strcmp(name, 'sdpt3') && isstruct(value)
        opts.sdpt3 = local_merge_structs(opts.sdpt3, value);
    else
        opts.(name) = value;
    end
end
end

function out = local_merge_structs(base, override)
out = base;
fields = fieldnames(override);
for k = 1:numel(fields)
    out.(fields{k}) = override.(fields{k});
end
end
