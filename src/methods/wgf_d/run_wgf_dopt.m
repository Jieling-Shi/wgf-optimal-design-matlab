function result = run_wgf_dopt(problem, opts)
% RUN_WGF_DOPT Run a D-optimal WGF experiment and return a structured result.

if nargin < 2 || isempty(opts)
    opts = struct();
end

local_validate_problem(problem);
opts = local_apply_defaults(problem, opts);
opts.max_iter = local_validate_positive_integer(opts.max_iter, 'max_iter');
opts.alpha = local_prepare_alpha_schedule(opts.alpha, opts.max_iter);
elapsed_per_iter = [];

solver_tic = tic;
switch lower(problem.domain)
    case 'ball'
        [rhoM_opt, t, fvals_each, elapsed_per_iter] = dopt_ball_fixed( ...
            problem.f, problem.df, problem.dof, problem.dox, ...
            problem.x0, problem.N, problem.radius, ...
            opts.max_iter, opts.tol, opts.alpha);
    case 'cube'
        [rhoM_opt, t, fvals_each, elapsed_per_iter] = dopt_cube_fixed( ...
            problem.f, problem.df, problem.dof, problem.dox, ...
            problem.x0, problem.N, problem.lb, problem.ub, ...
            opts.max_iter, opts.tol, opts.alpha);
    otherwise
        error('run_wgf_dopt: unsupported domain "%s".', problem.domain);
end
elapsed_total = toc(solver_tic);
valid_elapsed = elapsed_per_iter(isfinite(elapsed_per_iter));
elapsed_setup = max(elapsed_total - sum(valid_elapsed), 0);

if numel(t) < opts.max_iter && ~isempty(t) && t(end) < opts.tol
    stop_reason = 'tol';
else
    stop_reason = 'max_iter';
end

result = struct();
result.method = 'WGF';
result.criterion = 'D';
result.problem_name = problem.name;
result.domain = problem.domain;
result.iter = (1:numel(fvals_each)).';
result.current_curve = fvals_each(:);
result.meta = struct( ...
    'rhoM_opt', rhoM_opt, ...
    'step_norm', t(:), ...
    'tol', opts.tol, ...
    'stop_reason', stop_reason, ...
    'max_iter', opts.max_iter, ...
    'elapsed_total', elapsed_total, ...
    'elapsed_per_iter', elapsed_per_iter(:), ...
    'elapsed_setup', elapsed_setup);
end

function opts = local_apply_defaults(problem, opts_in)
defaults = struct();
defaults.max_iter = problem.default_max_iter;
defaults.tol = problem.default_tol;
defaults.alpha = problem.default_alpha;

opts = defaults;
fields = fieldnames(opts_in);
for k = 1:numel(fields)
    name = fields{k};
    value = opts_in.(name);
    if ~isempty(value)
        opts.(name) = value;
    end
end
end

function local_validate_problem(problem)
required_fields = { ...
    'name', 'domain', 'dox', 'dof', 'f', 'df', 'x0', 'N', ...
    'default_alpha', 'default_max_iter', 'default_tol'};

for k = 1:numel(required_fields)
    name = required_fields{k};
    if ~isfield(problem, name)
        error('run_wgf_dopt: missing required problem field "%s".', name);
    end
end

if size(problem.x0, 1) ~= problem.N || size(problem.x0, 2) ~= problem.dox
    error('run_wgf_dopt: problem.x0 must be of size N-by-dox.');
end
end

function value = local_validate_positive_integer(value, name)
if ~isscalar(value) || ~isfinite(value) || value < 1 || round(value) ~= value
    error('run_wgf_dopt: opts.%s must be a positive integer.', name);
end
end

function alpha = local_prepare_alpha_schedule(alpha_in, max_iter)
if isempty(alpha_in)
    error('run_wgf_dopt: opts.alpha must be provided or available in defaults.');
end

if isscalar(alpha_in)
    alpha = repmat(alpha_in, max_iter, 1);
    return;
end

alpha_in = alpha_in(:);
if numel(alpha_in) < max_iter
    error('run_wgf_dopt: alpha schedule length is smaller than opts.max_iter.');
end

alpha = alpha_in(1:max_iter);
end
