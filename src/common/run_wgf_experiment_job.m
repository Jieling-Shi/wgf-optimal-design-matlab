function result = run_wgf_experiment_job(criterion, problem_group, problem_name)
% RUN_WGF_EXPERIMENT_JOB Run and save a retained-method experiment result.

problem = load_problem_definition(problem_group, problem_name);

switch upper(char(criterion))
    case 'E'
        result = run_wgf_eopt_experiment(problem, struct());
        filename = sprintf('e_%s.mat', problem_name);
        method_label = 'CWSA';
    case 'D'
        result = run_wgf_dopt(problem, struct());
        filename = sprintf('d_%s.mat', problem_name);
        method_label = 'WGF';
    case 'SP'
        result = run_wgf_spopt_experiment(problem, struct());
        filename = sprintf('sp_%s.mat', problem_name);
        method_label = 'CWSA';
    otherwise
        error('run_wgf_experiment_job: unsupported criterion "%s".', criterion);
end

package_root = get_package_root();
output_path = fullfile(package_root, 'outputs', 'wgf', filename);
output_dir = fileparts(output_path);
if exist(output_dir, 'dir') ~= 7
    mkdir(output_dir);
end
save(output_path, 'result');

fprintf('Saved %s result to %s\n', method_label, output_path);
end
