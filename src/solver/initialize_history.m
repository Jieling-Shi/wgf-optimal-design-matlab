function history = initialize_history(max_iter)
% INITIALIZE_HISTORY Preallocate the solver history arrays.

history = struct();
history.obj = nan(max_iter, 1);
history.lambda_min = nan(max_iter, 1);
history.hat_m = nan(max_iter, 1);
history.direction_norm = nan(max_iter, 1);
history.step_norm = nan(max_iter, 1);
history.active_multiplicity = nan(max_iter, 1);
history.eig_gap_12 = nan(max_iter, 1);
history.solve_success = false(max_iter, 1);
history.solve_termcode = nan(max_iter, 1);
history.used_trivial_solver = false(max_iter, 1);
history.solver_message = strings(max_iter, 1);
history.elapsed_per_iter = nan(max_iter, 1);
end
