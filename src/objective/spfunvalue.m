function [value, info] = spfunvalue(problem, rhoM, opts)
% SPFUNVALUE Evaluate -max(diag(M_N^{-1})) with basic numerical safeguards.

if nargin < 3 || isempty(opts)
    opts = struct();
end

opts = local_apply_defaults(opts);
[M_N, fx, dfx] = compute_information_matrix(problem, rhoM, opts.compute_derivatives);
M_N = 0.5 * (M_N + M_N.');

info = struct();
info.success = false;
info.message = '';
info.M = M_N;
info.fx = fx;
info.dfx = dfx;
info.M_inv = [];
info.diag_inv = [];
info.worst_variance = NaN;
info.rcond_est = NaN;

value = opts.failure_value;

if any(~isfinite(M_N(:)))
    info.message = 'nonfinite_information_matrix';
    return;
end

info.rcond_est = rcond(M_N);
if ~isfinite(info.rcond_est) || info.rcond_est < opts.min_rcond
    info.message = 'ill_conditioned_information_matrix';
    return;
end

[Rchol, p] = chol(M_N);
if p > 0
    info.message = 'chol_failed';
    return;
end

I = eye(problem.dof);
M_inv = Rchol \ (Rchol' \ I);
M_inv = 0.5 * (M_inv + M_inv.');
diag_inv = real(diag(M_inv));

if any(~isfinite(M_inv(:))) || any(~isfinite(diag_inv)) || any(diag_inv <= 0)
    info.message = 'nonfinite_inverse_diagonal';
    return;
end

worst_variance = max(diag_inv);
if ~isfinite(worst_variance)
    info.message = 'nonfinite_worst_variance';
    return;
end

value = -worst_variance;
info.success = true;
info.message = 'ok';
info.M_inv = M_inv;
info.diag_inv = diag_inv;
info.worst_variance = worst_variance;
end

function opts = local_apply_defaults(opts_in)
defaults = struct();
defaults.compute_derivatives = false;
defaults.min_rcond = 1e-12;
defaults.failure_value = -Inf;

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
