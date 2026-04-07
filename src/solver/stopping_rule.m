function [stop, stop_reason, state] = stopping_rule(step, iter, opts, state)
% STOPPING_RULE Apply the solver stopping logic.

if nargin < 4 || isempty(state)
    state = struct('stationary_count', 0);
end

stop = false;
stop_reason = '';

if step.numerical_failure || ~isfinite(step.hat_m)
    stop = true;
    stop_reason = 'numerical_failure';
    state.stationary_count = 0;
    return;
end

if step.hat_m <= opts.tol_stationarity
    state.stationary_count = state.stationary_count + 1;
else
    state.stationary_count = 0;
end

if state.stationary_count >= opts.stop_patience
    stop = true;
    stop_reason = 'stationarity';
    return;
end

if iter >= opts.max_iter
    stop = true;
    stop_reason = 'max_iter';
end
end
