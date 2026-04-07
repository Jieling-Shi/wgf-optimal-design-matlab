function fig_handle = run_compare_job(criterion, problem_name, horizon, plot_opts)
% RUN_COMPARE_JOB Load saved results, align curves, and save a comparison figure.

package_root = get_package_root();
criterion = lower(char(criterion));

wgf_path = fullfile(package_root, 'outputs', 'wgf', sprintf('%s_%s.mat', criterion, problem_name));
pso_path = fullfile(package_root, 'outputs', 'pso', sprintf('%s_%s_100.mat', criterion, problem_name));

if isfield(plot_opts, 'wgfResultPath') && ~isempty(plot_opts.wgfResultPath)
    wgf_path = plot_opts.wgfResultPath;
end
if isfield(plot_opts, 'psoResultPath') && ~isempty(plot_opts.psoResultPath)
    pso_path = plot_opts.psoResultPath;
end

if exist(wgf_path, 'file') ~= 2
    error('run_compare_job: missing retained method result file %s.', wgf_path);
end
if exist(pso_path, 'file') ~= 2
    error('run_compare_job: missing PSO result file %s.', pso_path);
end

wgf_data = load(wgf_path, 'result');
pso_data = load(pso_path, 'result');

wgf_curve = align_curve_to_horizon(wgf_data.result.current_curve, horizon);
pso_curve = align_curve_to_horizon(pso_data.result.mean_current_curve, horizon);

if ~isfield(plot_opts, 'outputPdfPath') || isempty(plot_opts.outputPdfPath)
    plot_opts.outputPdfPath = fullfile( ...
        package_root, 'outputs', 'figures', ...
        sprintf('compare_%s_%s.pdf', criterion, problem_name));
end

if ~isfield(plot_opts, 'methodLabel') || isempty(plot_opts.methodLabel)
    switch criterion
        case 'd'
            plot_opts.methodLabel = 'WGF';
        otherwise
            plot_opts.methodLabel = 'CWSA';
    end
end

fig_handle = plot_compare_current_curve(wgf_curve, pso_curve, plot_opts);
end
