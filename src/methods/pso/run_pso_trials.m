function result = run_pso_trials(config)
% RUN_PSO_TRIALS Run multiple PSO trials and aggregate raw current curves.

num_trials = config.num_trials;
max_iteration = config.max_iteration;
num_variables = config.Number_of_quality_in_Bird;

all_current_curves = nan(num_trials, max_iteration);
all_best_curves = nan(num_trials, max_iteration);
best_positions = nan(num_trials, num_variables);
final_best_values = nan(num_trials, 1);
seeds = nan(num_trials, 1);
elapsed_each_trial = nan(num_trials, 1);

total_tic = tic;
for runID = 1:num_trials
    trial_tic = tic;
    seed = config.seed_fn(runID);
    seeds(runID) = seed;
    rng(seed);

    fprintf('=== PSO Run %d / %d, seed = %d ===\n', runID, num_trials, seed);

    [optimised_parameters, history] = Particle_Swarm_Optimization(config);

    best_positions(runID, :) = optimised_parameters(:).';
    all_current_curves(runID, :) = history.current_curve(:).';
    all_best_curves(runID, :) = history.best_curve(:).';
    final_best_values(runID) = config.objective_handle(optimised_parameters);
    elapsed_each_trial(runID) = toc(trial_tic);

    fprintf('Run %3d / %3d finished, final best value = %.6f\n', ...
        runID, num_trials, final_best_values(runID));
end
elapsed_total = toc(total_tic);
valid_elapsed = elapsed_each_trial(isfinite(elapsed_each_trial));
if isempty(valid_elapsed)
    elapsed_mean_trial = nan;
else
    elapsed_mean_trial = mean(valid_elapsed);
end

mean_current_curve = aggregate_pso_current_curves(all_current_curves);

result = struct();
result.method = 'PSO';
result.criterion = config.criterion;
result.problem_name = config.problem_name;
result.domain = config.domain;
result.num_trials = num_trials;
result.iter = (1:max_iteration).';
result.all_current_curves = all_current_curves;
result.mean_current_curve = mean_current_curve;
result.meta = struct( ...
    'objective_name', config.objective_name, ...
    'seeds', seeds, ...
    'best_positions', best_positions, ...
    'best_curve_history', all_best_curves, ...
    'final_best_values', final_best_values, ...
    'Bird_in_swarm', config.Bird_in_swarm, ...
    'velocity_clamping_factor', config.velocity_clamping_factor, ...
    'cognitive_constant', config.cognitive_constant, ...
    'social_constant', config.social_constant, ...
    'Min_Inertia_weight', config.Min_Inertia_weight, ...
    'Max_Inertia_weight', config.Max_Inertia_weight, ...
    'max_iteration', config.max_iteration, ...
    'elapsed_total', elapsed_total, ...
    'elapsed_each_trial', elapsed_each_trial, ...
    'elapsed_mean_trial', elapsed_mean_trial);
end
