function config = build_pso_config(criterion, problem_name)
% BUILD_PSO_CONFIG Build a PSO benchmark configuration for a named problem.

criterion = upper(char(criterion));

switch criterion
    case 'E'
        problem = load_problem_definition('eopt', problem_name);
    case 'D'
        problem = load_problem_definition('dopt', problem_name);
    case 'SP'
        problem = load_problem_definition('spopt', problem_name);
    otherwise
        error('build_pso_config: unsupported criterion "%s".', criterion);
end

config = struct();
config.problem = problem;
config.problem_name = problem_name;
config.criterion = criterion;
config.domain = problem.domain;
config.num_trials = 100;
config.Bird_in_swarm = 100;
config.Number_of_quality_in_Bird = problem.N * problem.dox;
config.availability_type = 'max';
config.velocity_clamping_factor = 0.2;
config.cognitive_constant = 2;
config.social_constant = 2;
config.Min_Inertia_weight = 0.4;
config.Max_Inertia_weight = 0.9;
config.objective_name = local_objective_name(criterion, problem_name);
config.objective_handle = str2func(config.objective_name);
config.max_iteration = local_max_iteration(criterion, problem_name);
config.seed_fn = local_seed_fn(criterion, problem_name);
config.MinMaxRange = local_build_bounds(problem);
end

function objective_name = local_objective_name(criterion, problem_name)
switch criterion
    case 'E'
        switch problem_name
            case 'linear_ball_2'
                objective_name = 'eopt_linear_ball_2_obj';
            case 'linear_ball_5'
                objective_name = 'eopt_linear_ball_5_obj';
            case 'linear_cube_2'
                objective_name = 'eopt_linear_cube_2_obj';
            case 'linear_cube_5'
                objective_name = 'eopt_linear_cube_5_obj';
            case 'logistic_cube_3'
                objective_name = 'eopt_logistic_cube_3_obj';
            otherwise
                error('build_pso_config: unsupported E-optimal problem "%s".', problem_name);
        end
    case 'D'
        switch problem_name
            case 'linear_ball_5'
                objective_name = 'dopt_linear_ball_5_obj';
            case 'linear_cube_5'
                objective_name = 'dopt_linear_cube_5_obj';
            otherwise
                error('build_pso_config: unsupported D-optimal problem "%s".', problem_name);
        end
    case 'SP'
        switch problem_name
            case 'orth_linear_cube_5'
                objective_name = 'sp_orth_linear_cube_5_obj';
            otherwise
                error('build_pso_config: unsupported SP-optimal problem "%s".', problem_name);
        end
end
end

function max_iteration = local_max_iteration(criterion, problem_name)
switch criterion
    case 'E'
        switch problem_name
            case {'linear_ball_2', 'linear_ball_5', 'linear_cube_2', 'linear_cube_5', 'logistic_cube_3'}
                max_iteration = 1000;
            otherwise
                error('build_pso_config: unsupported E-optimal problem "%s".', problem_name);
        end
    case 'D'
        switch problem_name
            case 'linear_ball_5'
                max_iteration = 1000;
            case 'linear_cube_5'
                max_iteration = 1000;
            otherwise
                error('build_pso_config: unsupported D-optimal problem "%s".', problem_name);
        end
    case 'SP'
        switch problem_name
            case 'orth_linear_cube_5'
                max_iteration = 1000;
            otherwise
                error('build_pso_config: unsupported SP-optimal problem "%s".', problem_name);
        end
end
end

function seed_fn = local_seed_fn(criterion, problem_name)
switch criterion
    case 'E'
        switch problem_name
            case {'linear_ball_2', 'linear_ball_5'}
                seed_fn = @(runID) 123 + 2 * runID;
            case {'linear_cube_2', 'linear_cube_5'}
                seed_fn = @(runID) 2020 + 3 * runID;
            case 'logistic_cube_3'
                seed_fn = @(runID) 1000 + 2 * runID;
            otherwise
                error('build_pso_config: unsupported E-optimal problem "%s".', problem_name);
        end
    case 'D'
        switch problem_name
            case 'linear_ball_5'
                seed_fn = @(runID) 123 + 2 * runID;
            case 'linear_cube_5'
                seed_fn = @(runID) 1000 + 3 * runID;
            otherwise
                error('build_pso_config: unsupported D-optimal problem "%s".', problem_name);
        end
    case 'SP'
        switch problem_name
            case 'orth_linear_cube_5'
                seed_fn = @(runID) 2020 + 3 * runID;
            otherwise
                error('build_pso_config: unsupported SP-optimal problem "%s".', problem_name);
        end
end
end

function bounds = local_build_bounds(problem)
if strcmpi(problem.domain, 'ball')
    bound_row = repmat([-problem.radius, problem.radius], problem.dox, 1);
    bounds = repmat(bound_row, problem.N, 1);
else
    lb_row = expand_bounds_row(problem.lb, problem.dox, 'lb');
    ub_row = expand_bounds_row(problem.ub, problem.dox, 'ub');
    coord_bounds = [lb_row(:), ub_row(:)];
    bounds = repmat(coord_bounds, problem.N, 1);
end
end
