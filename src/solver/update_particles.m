function [x_next, step_norm] = update_particles(problem, x, direction, alpha_k, opts)
% UPDATE_PARTICLES Apply the configured particle update and domain projection.

scale = opts.update_scale;
if isempty(scale)
    scale = 1 / problem.N;
end

x_trial = x + alpha_k * scale * direction;

switch lower(problem.domain)
    case 'ball'
        x_next = project_points_ball(x_trial, problem.radius);
    case 'cube'
        x_next = project_points_cube(x_trial, problem.lb, problem.ub);
    otherwise
        error('update_particles: unsupported domain "%s".', problem.domain);
end

step_norm = norm(x_next - x, 'fro');
end
