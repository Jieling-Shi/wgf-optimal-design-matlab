function result = solve_structG_direction_sdpt3(param_maps, projected_model, options)
% SOLVE_STRUCTG_DIRECTION_SDPT3 Solve the structG inner problem with SDPT3.
%
%   min_{S,u} ||proj(a(S))||_2
%   s.t.      S >= 0, trace(S) = 1, u >= 0.

if nargin < 3 || isempty(options)
    options = struct();
end

ensure_sdpt3_on_path();

s = param_maps.s;
ncomp = param_maps.ncomp;
nslack = projected_model.nslack;
component_mats = param_maps.component_mats;

blk = cell(2 + double(nslack > 0), 2);
At = cell(size(blk, 1), 1);
C = cell(size(blk, 1), 1);

blk{1, 1} = 's';
blk{1, 2} = s;
AA = cell(1, ncomp + 1);
AA{1} = speye(s);
for idx = 1:ncomp
    AA{idx + 1} = component_mats{idx};
end
At{1, 1} = svec(blk(1, :), AA);
C{1, 1} = sparse(s, s);

blk{2, 1} = 'q';
blk{2, 2} = ncomp + 1;
At_q = sparse(2:(ncomp + 1), 2:(ncomp + 1), -ones(ncomp, 1), ncomp + 1, ncomp + 1);
At{2, 1} = At_q;
C{2, 1} = sparse(1, 1, 1, ncomp + 1, 1);

if nslack > 0
    blk{3, 1} = 'l';
    blk{3, 2} = nslack;
    At{3, 1} = [sparse(nslack, 1), -projected_model.E'];
    C{3, 1} = sparse(nslack, 1);
end

b = [1; zeros(ncomp, 1)];
sdpt3_options = local_merge_sdpt3_options(options);

result = struct();
result.success = false;
result.S = eye(s) / s;
result.q = zeros(ncomp + 1, 1);
result.u = zeros(nslack, 1);
result.info = struct('termcode', nan, 'message', '');
result.obj = [nan; nan];

try
    [obj, X, ~, ~, info] = sqlp(blk, At, C, b, sdpt3_options);
catch ME
    result.info = struct('termcode', nan, 'message', ME.message);
    return;
end

if isempty(X) || numel(X) < 2 || isempty(X{1}) || isempty(X{2})
    result.info = struct('termcode', nan, 'message', 'sqlp returned empty or malformed X');
    return;
end

S_candidate = local_project_to_psd_trace(X{1});
q_candidate = full(X{2}(:));
if nslack > 0 && numel(X) >= 3 && ~isempty(X{3})
    u_candidate = max(full(X{3}(:)), 0);
else
    u_candidate = zeros(nslack, 1);
end

if any(~isfinite(S_candidate(:))) || any(~isfinite(q_candidate(:))) || any(~isfinite(u_candidate(:)))
    result.info = struct('termcode', nan, 'message', 'nonfinite candidate returned by SDPT3');
    return;
end

result.success = true;
result.S = S_candidate;
result.q = q_candidate;
result.u = u_candidate;
result.info = info;
result.obj = obj;
end

function options_out = local_merge_sdpt3_options(options_in)
options_out = sqlparameters();
fields = fieldnames(options_in);
for k = 1:numel(fields)
    options_out.(fields{k}) = options_in.(fields{k});
end
options_out.printlevel = 0;
end

function S_proj = local_project_to_psd_trace(S)
S_sym = (full(S) + full(S)') / 2;
[Q, D] = eig(S_sym);
d = max(diag(D), 0);
if sum(d) <= 0
    S_proj = eye(size(S_sym, 1)) / size(S_sym, 1);
else
    d = d / sum(d);
    S_proj = Q * diag(d) * Q';
    S_proj = (S_proj + S_proj') / 2;
end
end
