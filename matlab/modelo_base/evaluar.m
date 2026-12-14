function [A, st] = evaluar(prm, gr, r, w, pS, st)
% EVALUAR  A precios dados resuelve hogares y distribucion estacionaria y
% devuelve agregados y excesos de demanda. st guarda (v, g) para arrancar la
% proxima evaluacion desde ahi.
if nargin < 6 || isempty(st), st.v = []; st.g = []; end
T = tablas(prm, gr, r, w, pS);
x = bsxfun(@plus, (1 + r)*gr.a, T.inc);
P = indice_precios(prm, pS);
if isfield(prm, 'maxit_hogares')   % opcional: tope de iteraciones del problema de ahorro
    [v, pol, itv] = hogares(x, gr.a, prm.beta, prm.sigma, P, prm.gamma, gr.mu, st.v, 1e-8, prm.maxit_hogares);
else
    [v, pol, itv] = hogares(x, gr.a, prm.beta, prm.sigma, P, prm.gamma, gr.mu, st.v);
end
[g, itg] = distribucion(pol, gr.a, prm.gamma, gr.mu, st.g);
st.v = v; st.g = g;
A = agregados(prm, gr, T, g, x - pol, r, w, pS);
A.itv = itv; A.itg = itg; A.g = g; A.pol = pol; A.T = T;
end
