function projected_model = build_projected_field_cube(rhoM, param_maps, lb, ub, tol_act)
% BUILD_PROJECTED_FIELD_CUBE Build the projected-field model for a cube.

[N, dox] = size(rhoM);
lb_row = expand_bounds_row(lb, dox, 'lb');
ub_row = expand_bounds_row(ub, dox, 'ub');

if nargin < 5 || isempty(tol_act)
    tol_act = 1e-10 * max(1, max(abs([lb_row(:); ub_row(:)])));
end

upper_active = rhoM >= repmat(ub_row - tol_act, N, 1);
lower_active = rhoM <= repmat(lb_row + tol_act, N, 1);

[up_i, up_j] = find(upper_active);
[lo_i, lo_j] = find(lower_active);

n_upper = numel(up_i);
n_lower = numel(lo_i);
nslack = n_upper + n_lower;
ncomp = param_maps.ncomp;

E = sparse(ncomp, nslack);
for k = 1:n_upper
    row = (up_i(k) - 1) * dox + up_j(k);
    E(row, k) = 1;
end
for k = 1:n_lower
    row = (lo_i(k) - 1) * dox + lo_j(k);
    E(row, n_upper + k) = -1;
end

projected_model = struct();
projected_model.geometry = 'cube';
projected_model.E = E;
projected_model.nslack = nslack;
projected_model.lb = lb_row;
projected_model.ub = ub_row;
projected_model.upper_active = upper_active;
projected_model.lower_active = lower_active;
projected_model.tol_act = tol_act;
end
