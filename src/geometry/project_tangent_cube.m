function projected = project_tangent_cube(rhoM, unprojected, lb, ub, tol_act)
% PROJECT_TANGENT_CUBE Project a field onto the cube tangent cone.

[N, dox] = size(rhoM);
lb_row = expand_bounds_row(lb, dox, 'lb');
ub_row = expand_bounds_row(ub, dox, 'ub');

if nargin < 5 || isempty(tol_act)
    tol_act = 1e-10 * max(1, max(abs([lb_row(:); ub_row(:)])));
end

upper_active = rhoM >= repmat(ub_row - tol_act, N, 1);
lower_active = rhoM <= repmat(lb_row + tol_act, N, 1);

projected = unprojected;
projected(upper_active) = min(projected(upper_active), 0);
projected(lower_active) = max(projected(lower_active), 0);
end
