function [A, st, info] = equilibrio_abierta(prm, gr, rstar, guess, st, tol, maxit, verbose)
% EQUILIBRIO_ABIERTA  Estado estacionario de la economia pequena y abierta:
% la tasa esta fija en rstar y se buscan (w, pS) para que cierren trabajo y
% servicios. La diferencia entre riqueza y capital son activos externos netos.
% Newton con jacobiano por diferencias finitas, pasos acotados y busqueda
% lineal hacia atras (como equilibrio.m, con dos incognitas en vez de tres).
%   guess: [w pS]
if nargin < 5 || isempty(st), st.v = []; st.g = []; end
if nargin < 6 || isempty(tol), tol = 1e-4; end
if nargin < 7 || isempty(maxit), maxit = 40; end
if nargin < 8, verbose = true; end
h = [0.004; 0.004]; maxstep = [0.10; 0.10];
t0 = tic;
x = [log(guess(1)); log(guess(2))];
[f, A, st] = residuos(prm, gr, rstar, x, st);
mostrar(verbose, rstar, x, f, A, t0);
best_err = max(abs(f)); best_x = x;
J = [];
for it = 1:maxit
    if max(abs(f)) < tol, break; end
    if isempty(J) || mod(it, 4) == 0
        J = zeros(2);
        for i = 1:2
            xh = x; xh(i) = xh(i) + h(i);
            [fh, ~, st] = residuos(prm, gr, rstar, xh, st);
            J(:, i) = (fh - f)/h(i);
        end
    end
    dx = -J\f;
    sc = max(abs(dx)./maxstep); if sc > 1, dx = dx/sc; end
    lam = 1;
    for ls = 1:4
        xn = x + lam*dx;
        [fn, An, st] = residuos(prm, gr, rstar, xn, st);
        mostrar(verbose, rstar, xn, fn, An, t0);
        if norm(fn) < norm(f) || ls == 4, break; end
        lam = lam/2;
    end
    s = xn - x; y = fn - f;
    if norm(fn) < norm(f), J = J + ((y - J*s)*s')/(s'*s); else, J = []; end
    x = xn; f = fn; A = An;
    if max(abs(f)) < best_err, best_err = max(abs(f)); best_x = x; end
end
if best_err < max(abs(f))
    [f, A, st] = residuos(prm, gr, rstar, best_x, st);
end
info.max_err = max(abs(f));
info.converged = info.max_err < tol;
end

function [f, A, st] = residuos(prm, gr, rstar, x, st)
[A, st] = evaluar(prm, gr, rstar, exp(x(1)), exp(x(2)), st);
f = [A.ex_L; A.ex_S];
end

function mostrar(verbose, r, x, f, A, t0)
if verbose
    fprintf('    r=%.5f (fija) w=%.5f pS=%.5f | L %+.2e S %+.2e | B/A %+.3f (%.0fs)\n', ...
        r, exp(x(1)), exp(x(2)), f(1), f(2), (A.Asupply - A.Kd)/A.Asupply, toc(t0));
end
end
