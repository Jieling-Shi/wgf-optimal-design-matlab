function [rhoM_opt, t, fvals_each, elapsed_per_iter] = dopt_cube_fixed(f, df, dof, dox, ...
                                                                       rhoM, N, lb, ub, ...
                                                                       Iterations, tol, alpha)
% dopt_cube_fixed
%   Wasserstein-type gradient flow for D-optimal design on a unit cube [lb,ub]^d.
%
%   Here we actually optimize
%       phi(rho) = (1/dof) * log(det(M(rho)))
%   for numerical stability. The returned fvals_each is rescaled back to
%   log(det(M(rho))) at the end.
%
% INPUT:
%   f           : cell array of length dof, f{i} : R^dox -> R
%   df          : cell array of size (dof x dox),
%                 df{i,j} : R^dox -> partial f_i / partial x_j
%   dof         : number of basis functions (e.g. 21 in your example)
%   dox         : dimension of x (e.g. 5 in your example)
%   rhoM        : N x dox matrix, initial particles (design points)
%   N           : number of particles (should match size(rhoM,1))
%   lb, ub      : scalar lower/upper bounds for cube constraint
%   Iterations  : maximum number of WGF iterations
%   tol         : stopping tolerance on ||rhoM_new - rhoM||_F
%   alpha       : step sizes; either scalar or vector of length >= Iterations
%
% OUTPUT:
%   rhoM_opt    : N x dox matrix, final particle positions (design)
%   t           : vector of Frobenius norms per iteration
%   fvals_each  : vector of log(det(M)) values per iteration (NOT divided by dof)
%   elapsed_per_iter : wall-clock time per iteration (seconds)
%
% NOTE:
%   This implementation performs *gradient ascent* on (1/dof)*log(det(M)).
%   fvals_each is rescaled at the end so it stores log(det(M)).

    % Basic checks
    [N_rho, d_rho] = size(rhoM);
    if N_rho ~= N
        warning('dopt_cube_fixed: N does not match size(rhoM,1). Using N = size(rhoM,1).');
        N = N_rho;
    end
    if d_rho ~= dox
        error('dopt_cube_fixed: dox does not match size(rhoM,2).');
    end

    t                = zeros(Iterations, 1);
    fvals_each       = zeros(Iterations, 1);
    elapsed_per_iter = zeros(Iterations, 1);

    p = dof;   % for readability: number of parameters

    % Main WGF iterations
    for k = 1:Iterations
        iter_tic = tic;

        %--------------------------------------------------------------
        % 1. Build information matrix M(rhoM) = (1/N) sum_i f(x_i) f(x_i)^T
        %--------------------------------------------------------------
        Fmat = zeros(dof, N);    % columns = f(x_i)
        for i = 1:N
            x = rhoM(i, :).';    % column vector (dox x 1)
            for a = 1:dof
                Fmat(a, i) = f{a}(x);
            end
        end
        M = (Fmat * Fmat.') / N;

        % Small regularization & Cholesky for stable logdet and inverse
        eps_reg = 1e-10;
        [R, p_chol] = chol(M);
        if p_chol > 0
            M = M + eps_reg * eye(dof);
            [R, p2] = chol(M);
            if p2 > 0
                error('dopt_cube_fixed: Information matrix M is not SPD even after regularization.');
            end
        end

        % log(det(M)) via Cholesky: logdet(M) = 2 * sum(log(diag(R)))
        logdetM = 2 * sum(log(diag(R)));

        % Normalized objective: phi = (1/p)*logdet(M)
        phi = logdetM / p;
        fvals_each(k) = phi;   % 暂时先存归一化的

        % Precompute M^{-1} using R
        Minv = R \ (R' \ eye(dof));   % more stable than inv(M)

        %--------------------------------------------------------------
        % 2. Compute gradient wrt each particle x_i
        %    For phi = (1/p)*logdet(M), we have
        %    grad_x_i phi = (2/(N*p)) * J_i^T * (M^{-1} f_i)
        %--------------------------------------------------------------
        grad = zeros(N, dox);   % gradient for each particle

        for i = 1:N
            x = rhoM(i, :).';   % (dox x 1)

            % f_i
            fi = zeros(dof, 1);
            for a = 1:dof
                fi(a) = f{a}(x);
            end

            % J_i: dof x dox
            Ji = zeros(dof, dox);
            for a = 1:dof
                for b = 1:dox
                    Ji(a, b) = df{a, b}(x);
                end
            end

            % M^{-1} f_i
            Minv_fi = Minv * fi;

            % Gradient wrt x_i for normalized objective
            gi = (2 / (N * p)) * (Ji.' * Minv_fi);   % (dox x 1)
            grad(i, :) = gi.';                       % row vector
        end

        %--------------------------------------------------------------
        % 3. Gradient step + projection to cube
        %--------------------------------------------------------------
        if numel(alpha) == 1
            ak = alpha;
        else
            if k <= numel(alpha)
                ak = alpha(k);
            else
                ak = alpha(end);
            end
        end

        % Gradient ascent on normalized objective (1/p)*log(det(M)):
        rhoM_new = rhoM + ak * grad;
        % 如果要最小化 - (1/p)*log(det(M))，就改成：
        %   rhoM_new = rhoM - ak * grad;

        % Projection onto [lb, ub]^dox
        rhoM_proj = min(max(rhoM_new, lb), ub);

        %--------------------------------------------------------------
        % 4. Stopping criterion based on Frobenius norm
        %--------------------------------------------------------------
        diff = rhoM_proj - rhoM;
        t(k) = norm(diff, 'fro');

        rhoM = rhoM_proj;   % update particles
        elapsed_per_iter(k) = toc(iter_tic);

        if t(k) < tol
            t                = t(1:k);
            fvals_each       = fvals_each(1:k);
            elapsed_per_iter = elapsed_per_iter(1:k);
            break;
        end
    end

    % 把 fvals_each 从 (1/p)*logdet(M) 乘回成 logdet(M)
    fvals_each = p * fvals_each;

    rhoM_opt = rhoM;
end
