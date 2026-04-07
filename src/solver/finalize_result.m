function result = finalize_result(problem, state, history)
% FINALIZE_RESULT Build the public result struct returned by the solver.

num_iters = state.num_iters;
history = local_trim_history(history, num_iters);

result = struct();
result.x_final = state.x_current;
result.x_best = state.x_best;
result.obj_final = state.obj_current;
result.obj_best = state.obj_best;
result.best_iter = state.best_iter;
result.stop_reason = state.stop_reason;
result.stop_reason_text = format_stop_reason(state.stop_reason);
result.num_iters = num_iters;
result.problem_name = problem.name;
result.domain = problem.domain;
result.history = history;
end

function history = local_trim_history(history, num_iters)
fields = fieldnames(history);
for k = 1:numel(fields)
    name = fields{k};
    value = history.(name);
    if isempty(value)
        continue;
    end
    history.(name) = value(1:num_iters, :);
end
end
