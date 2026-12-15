function R = punto1(opciones)
% PUNTO1  Persistencia del talento y misallocation (calibracion de EE.UU.).
%   Para cada gamma de la grilla resuelve el equilibrio estacionario con credito
%   perfecto (phi = 1) y con credito malo (phi = 0.10) y mide cuanto pierde cada
%   sector en PTF. Despues busca la persistencia minima para que la perdida quede
%   por debajo de un corte (umbral).
%
%   opciones (todas opcionales):
%     .gammas   grilla de persistencias
%     .phi_bajo credito malo (0.10 por defecto)
%     .Na, .Nz  tamano de las grillas (250 y 35 por defecto; 80 y 21 para probar rapido)
%     .tol      tolerancia de los mercados (1e-4)
%     .maxit    iteraciones maximas de cada equilibrio (40). Con credito malo y
%               persistencia baja hay puntos donde el error no baja de ~5e-3
%               (saltos de la grilla): ahi se queda con el mejor punto.
%     .maxit_hogares  tope de iteraciones del problema de ahorro (150 por
%               defecto). Con 80 los puntos dificiles no se traban tanto.
%     .kappa_M  costo fijo de la industria ([] = el de parametros.m). Para el
%               chequeo de robustez con el valor de BKS (4.68): todo lo demas
%               queda fijo, no es una calibracion nueva
%     .salida   carpeta de resultados ('resultados')
%
%   Se corre desde correr_persistencia.m (que agrega las carpetas al path).
if nargin < 1, opciones = struct(); end
op = struct('gammas', [0.75 0.80 0.85 0.8952427665804356 0.92 0.95 0.97 0.98 0.99], ...
            'phi_bajo', 0.10, 'Na', [], 'Nz', [], 'tol', 1e-4, 'maxit', 40, 'kappa_M', [], ...
            'salida', 'resultados', 'cortes', [0.05 0.10 0.15 0.20]);
f = fieldnames(opciones);
for i = 1:numel(f), op.(f{i}) = opciones.(f{i}); end
if ~exist(op.salida, 'dir'), mkdir(op.salida); end

prm0 = parametros();
if isfield(op, 'maxit_hogares'), prm0.maxit_hogares = op.maxit_hogares; end
if ~isempty(op.Na), prm0.Na = op.Na; end
if ~isempty(op.Nz), prm0.Nz = op.Nz; end
if ~isempty(op.kappa_M), prm0.kappa_M = op.kappa_M; end
gr = grillas(prm0);
o = vaciar_produccion(prm0, 0.04);            % precios del benchmark (credito perfecto)
pS_ref = o.pS;

g0 = prm0.gamma;
gam = sort(op.gammas(:))';
% se arranca en el gamma calibrado y se avanza hacia arriba y hacia abajo,
% usando como punto de partida la solucion del gamma vecino
[~, i0] = min(abs(gam - g0));
orden = {i0:numel(gam), i0:-1:1};
phis = [1 op.phi_bajo];
guess0 = [0.04 1.7755 1.1393; -0.043 0.643 0.726];
if ~isempty(op.kappa_M), guess0(1, :) = [0.04 o.w o.pS]; end   % con otro kappa_M cambian los precios
M = cell(numel(gam), 2);
for p = 1:2
    for s = 1:2
        guess = guess0(p, :); st = struct('v', [], 'g', []);
        for i = orden{s}
            if ~isempty(M{i, p}), guess = [M{i,p}.r M{i,p}.w M{i,p}.pS]; continue; end
            prm = prm0; prm.gamma = gam(i); prm.phi = phis(p);
            fprintf('==> gamma %.3f phi %.2f\n', gam(i), phis(p));
            t = tic;
            [A, st, info] = equilibrio(prm, gr, guess, st, op.tol, op.maxit);
            m = medidas(prm, gr, A, pS_ref);
            m.gamma = gam(i); m.phi = phis(p);
            m.converged = info.converged; m.max_err = info.max_err; m.segundos = toc(t);
            fprintf('    listo: r %.4f w %.4f pS %.4f | error %.1e | %.0f s\n', m.r, m.w, m.pS, m.max_err, m.segundos);
            M{i, p} = m;
            guess = [m.r m.w m.pS];
        end
    end
end

% tabla de perdidas
n = numel(gam);
R.gamma = gam(:); R.anios = 1./(1 - gam(:)); R.phi_bajo = op.phi_bajo;
campos = {'perdida_PTF_S', 'perdida_PTF_M', 'perdida_Y_S', 'perdida_Y_M', 'perdida_PIB', 'perdida_PTF'};
for c = 1:numel(campos), R.(campos{c}) = zeros(n, 1); end
R.finext_bajo = zeros(n, 1); R.r_bajo = zeros(n, 1); R.r_perfecto = zeros(n, 1); R.error = zeros(n, 1);
for i = 1:n
    a = M{i, 1}; b = M{i, 2};
    R.perdida_PTF_S(i) = 1 - b.TFP_S/a.TFP_S;
    R.perdida_PTF_M(i) = 1 - b.TFP_M/a.TFP_M;
    R.perdida_Y_S(i)   = 1 - b.YS/a.YS;
    R.perdida_Y_M(i)   = 1 - b.YM/a.YM;
    R.perdida_PIB(i)   = 1 - b.GDP/a.GDP;
    R.perdida_PTF(i)   = 1 - b.TFP/a.TFP;
    R.finext_bajo(i) = b.ExtFin_GDP; R.r_bajo(i) = b.r; R.r_perfecto(i) = a.r;
    R.error(i) = max(a.max_err, b.max_err);
end
R.equilibrios = M;

% momentos de la calibracion (credito perfecto, gamma calibrado, r = 4%)
o = vaciar_produccion(prm0, 0.04);
R.calibracion = struct('gamma', prm0.gamma, 'size_S', o.size_S, 'size_M', o.size_M, ...
    'manuf_share', o.manuf_share, 'exit', o.exit, 'top10', o.top10, 'r', 0.04, ...
    'psi', prm0.psi, 'kappa_M', prm0.kappa_M, 'beta', prm0.beta, 'eta', prm0.eta, ...
    'alpha_theta', prm0.alpha_theta, 'z_max', prm0.s_tail^(-1/prm0.eta), ...
    'Na', prm0.Na, 'Nz', prm0.Nz);

guardar_punto1(R, op.salida, op.cortes);
end
