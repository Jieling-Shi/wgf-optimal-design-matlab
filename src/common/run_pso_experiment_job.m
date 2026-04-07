function result = run_pso_experiment_job(criterion, problem_name)
% RUN_PSO_EXPERIMENT_JOB Run and save a PSO benchmark result.

config = build_pso_config(criterion, problem_name);
result = run_pso_trials(config);

package_root = get_package_root();
output_path = fullfile(package_root, 'outputs', 'pso', ...
    sprintf('%s_%s_%d.mat', lower(char(criterion)), problem_name, result.num_trials));
output_dir = fileparts(output_path);
if exist(output_dir, 'dir') ~= 7
    mkdir(output_dir);
end
save(output_path, 'result');

fprintf('Saved PSO result to %s\n', output_path);
end
