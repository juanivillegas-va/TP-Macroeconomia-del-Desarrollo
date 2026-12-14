function [m, st] = resolver_phi(prm, gr, phi, guess, st, pS_ref, tol, detalle)
% RESOLVER_PHI  Equilibrio estacionario con credito phi y sus medidas.
%   guess = [r w pS] de partida; st = (v, g) de partida ([] si no hay).
%   Devuelve las medidas de medidas.m mas phi, error, convergencia y tiempo,
%   y st de la solucion (para arrancar el proximo equilibrio desde ahi).
if nargin < 8, detalle = false; end
t = tic;
p = prm; p.phi = phi;
[A, st, info] = equilibrio(p, gr, guess, st, tol, [], detalle);
m = medidas(p, gr, A, pS_ref);
m.phi = phi;
m.max_err = info.max_err;
m.converged = info.converged;
m.segundos = toc(t);
fprintf('    phi %.4f -> FinExt/PIB %.4f | r %.4f w %.4f pS %.4f | error %.1e | %.0f s\n', ...
    phi, m.ExtFin_GDP, m.r, m.w, m.pS, m.max_err, m.segundos);
if ~m.converged
    fprintf('    OJO: no convergio (error %.1e, tolerancia %.0e). Este phi no se usa para interpolar.\n', m.max_err, tol);
end
end
