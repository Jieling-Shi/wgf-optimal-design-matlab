function fitness = eopt_logistic_cube_3_obj(particle)
% EOPT_LOGISTIC_CUBE_3_OBJ E-optimal PSO objective for the logistic r=3 problem.

opts = struct('regularization', 0);
fitness = evaluate_eopt_particle('logistic_cube_3', particle, opts);
end
