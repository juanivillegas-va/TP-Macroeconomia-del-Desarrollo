function P = barrido_phi(opciones)
% BARRIDO_PHI  Mismo experimento que BKS: con la persistencia calibrada, baja
%   phi desde 1 (credito perfecto) hasta casi 0 (autarquia financiera) y mide
%   la tasa de interes y la perdida de PTF de cada sector respecto de phi = 1.
%   Cada equilibrio arranca de la solucion del phi anterior.
%
%   Con phi chico la tasa de interes cae por debajo de -delta (alquilar
%   capital pasa a ser gratis o mas). Por eso aca se baja el piso de r
%   (prm.rmin, ver equilibrio.m). Con phi = 0 exacto nadie puede endeudarse,
%   el ahorro de los asalariados no tiene destino y la tasa cae sin cerrar el
%   mercado de capitales; phi = 0.01 ya es autarquia en la practica
%   (financiamiento externo de 4% del PIB, contra 230% con credito perfecto).
%
%   opciones (todas opcionales):
%     .phis     valores de phi, de mayor a menor
%     .Na, .Nz  tamano de las grillas (250 y 35 por defecto)
%     .tol, .maxit, .maxit_hogares  como en punto1.m
%     .salida   carpeta de resultados
if nargin < 1, opciones = struct(); end
op = struct('phis', [0.75 0.5 0.3 0.2 0.1 0.05 0.03 0.02 0.01], 'Na', [], 'Nz', [], ...
            'tol', 1e-4, 'maxit', 40, 'maxit_hogares', 80, 'salida', 'resultados');
f = fieldnames(opciones);
for i = 1:numel(f), op.(f{i}) = opciones.(f{i}); end
if ~exist(op.salida, 'dir'), mkdir(op.salida); end

prm0 = parametros();
prm0.maxit_hogares = op.maxit_hogares;
if ~isempty(op.Na), prm0.Na = op.Na; end
if ~isempty(op.Nz), prm0.Nz = op.Nz; end
gr = grillas(prm0);
o = vaciar_produccion(prm0, 0.04); pS_ref = o.pS;

phis = [1 sort(op.phis(:)', 'descend')];
n = numel(phis);
campos = {'r', 'w', 'pS', 'perdida_PTF_S', 'perdida_PTF_M', 'perdida_PIB', 'finext', 'error'};
for c = 1:numel(campos), P.(campos{c}) = zeros(n, 1); end
P.phi = phis(:); P.gamma = prm0.gamma;
guess = [0.04 o.w o.pS]; st = struct('v', [], 'g', []);
for i = 1:n
    prm = prm0; prm.phi = phis(i);
    if phis(i) <= 0.1, prm.rmin = -0.5; end
    fprintf('==> phi %.3f\n', phis(i));
    [A, st, info] = equilibrio(prm, gr, guess, st, op.tol, op.maxit);
    m = medidas(prm, gr, A, pS_ref);
    if i == 1, m1 = m; end
    P.r(i) = m.r; P.w(i) = m.w; P.pS(i) = m.pS;
    P.perdida_PTF_S(i) = 1 - m.TFP_S/m1.TFP_S;
    P.perdida_PTF_M(i) = 1 - m.TFP_M/m1.TFP_M;
    P.perdida_PIB(i) = 1 - m.GDP/m1.GDP;
    P.finext(i) = m.ExtFin_GDP; P.error(i) = info.max_err;
    fprintf('    listo: r %.4f | PTF S %.1f%% M %.1f%% | fin. externo %.2f del PIB | error %.1e\n', ...
        m.r, 100*P.perdida_PTF_S(i), 100*P.perdida_PTF_M(i), m.ExtFin_GDP, info.max_err);
    guess = [m.r m.w m.pS];
    save(fullfile(op.salida, 'punto1_phi.mat'), 'P');
end
guardar_phi(P, op.salida);
end
