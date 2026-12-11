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
%     .salida   carpeta de resultados ('resultados')
%
%   Se corre desde correr_persistencia.m (que agrega las carpetas al path).
if nargin < 1, opciones = struct(); end
op = struct('gammas', [0.75 0.80 0.85 0.8952427665804356 0.92 0.95 0.97 0.98 0.99], ...
            'phi_bajo', 0.10, 'Na', [], 'Nz', [], 'tol', 1e-4, 'salida', 'resultados', 'cortes', [0.05 0.10 0.15 0.20]);
f = fieldnames(opciones);
for i = 1:numel(f), op.(f{i}) = opciones.(f{i}); end
if ~exist(op.salida, 'dir'), mkdir(op.salida); end

prm0 = parametros();
if ~isempty(op.Na), prm0.Na = op.Na; end
if ~isempty(op.Nz), prm0.Nz = op.Nz; end
gr = grillas(prm0);
pS_ref = vaciar_produccion(prm0, 0.04);       % precios del benchmark (credito perfecto)
pS_ref = pS_ref.pS;

g0 = prm0.gamma;
gam = sort(op.gammas(:))';
% se arranca en el gamma calibrado y se avanza hacia arriba y hacia abajo,
% usando como punto de partida la solucion del gamma vecino
[~, i0] = min(abs(gam - g0));
orden = {i0:numel(gam), i0:-1:1};
phis = [1 op.phi_bajo];
guess0 = [0.04 1.7755 1.1393; -0.043 0.643 0.726];
M = cell(numel(gam), 2);
for p = 1:2
    for s = 1:2
        guess = guess0(p, :); st = struct('v', [], 'g', []);
        for i = orden{s}
            if ~isempty(M{i, p}), guess = [M{i,p}.r M{i,p}.w M{i,p}.pS]; continue; end
            prm = prm0; prm.gamma = gam(i); prm.phi = phis(p);
            fprintf('==> gamma %.3f phi %.2f\n', gam(i), phis(p));
            t = tic;
            [A, st, info] = equilibrio(prm, gr, guess, st, op.tol);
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
R.gamma = gam(:); R.anios = 1./(1 - gam(:));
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

fprintf('\n gamma  anios | PTF serv  PTF ind | Y serv  Y ind |  PIB | FinExt/PIB | error\n');
for i = 1:n
    fprintf('%6.3f %6.1f | %7.1f%% %7.1f%% | %5.1f%% %5.1f%% | %4.1f%% | %6.2f | %.0e\n', R.gamma(i), R.anios(i), ...
        100*R.perdida_PTF_S(i), 100*R.perdida_PTF_M(i), 100*R.perdida_Y_S(i), 100*R.perdida_Y_M(i), ...
        100*R.perdida_PIB(i), R.finext_bajo(i), R.error(i));
end

% umbrales: persistencia minima para que la perdida quede debajo de cada corte
fprintf('\n');
R.cortes = op.cortes(:);
R.umbral_S = umbral(R.anios, R.perdida_PTF_S, op.cortes);
R.umbral_M = umbral(R.anios, R.perdida_PTF_M, op.cortes);
for k = 1:numel(op.cortes)
    fprintf('corte %2.0f%% -> servicios: %s | industria: %s\n', 100*op.cortes(k), ...
        texto_umbral(R.umbral_S(k), R.anios(end)), texto_umbral(R.umbral_M(k), R.anios(end)));
end

% guardar
save(fullfile(op.salida, 'punto1.mat'), 'R', 'op');
fid = fopen(fullfile(op.salida, 'punto1.csv'), 'w');
fprintf(fid, 'gamma,anios,perdida_PTF_S,perdida_PTF_M,perdida_Y_S,perdida_Y_M,perdida_PIB,perdida_PTF,finext_bajo,r_bajo,r_perfecto,error\n');
for i = 1:n
    fprintf(fid, '%.6f,%.4f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.2e\n', R.gamma(i), R.anios(i), ...
        R.perdida_PTF_S(i), R.perdida_PTF_M(i), R.perdida_Y_S(i), R.perdida_Y_M(i), R.perdida_PIB(i), ...
        R.perdida_PTF(i), R.finext_bajo(i), R.r_bajo(i), R.r_perfecto(i), R.error(i));
end
fclose(fid);
try
    grafico_punto1(R, fullfile(op.salida, 'punto1.png'));
catch err
    fprintf('No se pudo hacer el grafico (%s). La tabla quedo guardada.\n', err.message);
end
end

function u = umbral(anios, perdida, cortes)
% interpolacion lineal en log(anios); NaN si no llega dentro de la grilla
u = nan(numel(cortes), 1);
for k = 1:numel(cortes)
    i = find(perdida <= cortes(k), 1);
    if isempty(i), continue; end
    if i == 1, u(k) = anios(1); continue; end
    t = (perdida(i-1) - cortes(k))/(perdida(i-1) - perdida(i));
    u(k) = exp(log(anios(i-1)) + t*(log(anios(i)) - log(anios(i-1))));
end
end

function s = texto_umbral(u, amax)
if isnan(u)
    s = sprintf('no llega (> %.0f anios)', amax);
else
    s = sprintf('%.0f anios (gamma %.3f)', u, 1 - 1/u);
end
end
