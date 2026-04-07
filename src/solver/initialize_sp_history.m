function history = initialize_sp_history(max_iter)
% INITIALIZE_SP_HISTORY Preallocate the SP solver history arrays.

history = struct();
history.obj = nan(max_iter, 1);
history.worst_variance = nan(max_iter, 1);
history.hat_m = nan(max_iter, 1);
history.direction_norm = nan(max_iter, 1);
history.step_norm = nan(max_iter, 1);
history.active_count = nan(max_iter, 1);
history.solve_success = false(max_iter, 1);
history.solver_message = strings(max_iter, 1);
history.elapsed_per_iter = nan(max_iter, 1);
end
