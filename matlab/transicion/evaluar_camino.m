function [F, Ag, g] = evaluar_camino(prm, gr, g0, vfin, X, phi)
% EVALUAR_CAMINO  Excesos de demanda (T x 3) y agregados de cada anio para un
% camino de precios X (T x 3: r, log w, log pS). Es la misma funcion que usa
% transicion.m por dentro; esta copia sirve para recalcular una transicion ya
% resuelta (por ejemplo, en correr_descomposicion.m).
T = size(X, 1);
a = gr.a(:);
Nzz = numel(gr.mu);
pols = cell(T, 1);
% hacia atras
v = vfin;
for t = T:-1:1
    p = prm; p.phi = phi(t);
    r = X(t, 1); w = exp(X(t, 2)); pS = exp(X(t, 3));
    Tt = tablas(p, gr, r, w, pS);
    x = bsxfun(@plus, (1 + r)*a, Tt.inc);
    P = indice_precios(p, pS);
    Wc = p.gamma*v + (1 - p.gamma)*(v*gr.mu)*ones(1, Nzz);
    [v, pol] = mejora(Wc, x, a, p.beta, p.sigma, P);
    pols{t} = pol;
end
% hacia adelante
F = zeros(T, 3);
Ag = cell(T, 1);
g = g0;
for t = 1:T
    p = prm; p.phi = phi(t);
    r = X(t, 1); w = exp(X(t, 2)); pS = exp(X(t, 3));
    Tt = tablas(p, gr, r, w, pS);
    x = bsxfun(@plus, (1 + r)*a, Tt.inc);
    A = agregados(p, gr, Tt, g, x - pols{t}, r, w, pS);
    A.T = Tt;
    Ag{t} = A;
    F(t, :) = [A.ex_K, A.ex_L, A.ex_S];
    g = paso_distribucion(pols{t}, a, p.gamma, gr.mu, g);
end
end
