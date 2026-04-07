function rhoM_proj = project_points_cube(rhoM, lb, ub)
% PROJECT_POINTS_CUBE Project points onto a box by coordinate clipping.

[N, dox] = size(rhoM);
lb_row = expand_bounds_row(lb, dox, 'lb');
ub_row = expand_bounds_row(ub, dox, 'ub');

rhoM_proj = min(max(rhoM, repmat(lb_row, N, 1)), repmat(ub_row, N, 1));
end
