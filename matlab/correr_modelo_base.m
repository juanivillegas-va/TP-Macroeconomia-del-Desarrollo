% CORRER_MODELO_BASE  Paso 1: el modelo de Buera, Kaboski y Shin (2011).
%
% Resuelve el estado estacionario calibrado a EE.UU. con credito perfecto
% (phi = 1) y con credito malo (phi = 0.10), con la persistencia calibrada
% (gamma = 0.895), y compara productividad por sector, como en BKS.
%
% Opciones (abajo):
%   grilla   'chica' (80 x 21, segundos) o 'completa' (250 x 35, unos minutos
%            por equilibrio; es la de los numeros del trabajo).
%
% Resultados: grilla chica -> resultados_prueba/modelo_base_chica/
%             completa     -> resultados/modelo_base_completa/

grilla = 'chica';

aqui = fileparts(mfilename('fullpath'));
addpath(fullfile(aqui, 'modelo_base'));

prm = parametros();
switch grilla
    case 'chica',    prm.Na = 80; prm.Nz = 21;
    case 'completa'  % la de parametros.m
    otherwise, error('grilla tiene que ser chica o completa');
end
gr = grillas(prm);

% Benchmark con credito perfecto: precios para valuar el producto (como BKS)
% y momentos de la calibracion
o = vaciar_produccion(prm, 0.04);
pS_ref = o.pS;
fprintf('\nCalibracion (credito perfecto, r = 4%%):\n');
fprintf('  empleados por establecimiento: servicios %.1f, industria %.1f\n', o.size_S, o.size_M);
fprintf('  participacion de la industria en el PIB: %.3f\n', o.manuf_share);
fprintf('  tasa de cierre: %.3f | empleo del 10%% mas grande: %.3f\n\n', o.exit, o.top10);

% 1) Credito perfecto
fprintf('Equilibrio con phi = 1\n');
[A1, ~, i1] = equilibrio(prm, gr, [0.04 o.w o.pS]);
m1 = medidas(prm, gr, A1, pS_ref);

% 2) Credito malo
fprintf('\nEquilibrio con phi = 0.10\n');
prm0 = prm; prm0.phi = 0.10;
[A0, ~, i0] = equilibrio(prm0, gr, [-0.043 0.643 0.726]);
m0 = medidas(prm0, gr, A0, pS_ref);

% Tabla
cambio = @(x1, x0) 100*(x0/x1 - 1);
fprintf('\n%-34s %10s %10s %10s\n', '', 'phi = 1', 'phi = 0.10', 'cambio');
fprintf('%-34s %10.4f %10.4f\n', 'Tasa de interes r', m1.r, m0.r);
fprintf('%-34s %10.4f %10.4f\n', 'Salario w', m1.w, m0.w);
fprintf('%-34s %10.4f %10.4f\n', 'Precio de servicios pS', m1.pS, m0.pS);
fprintf('%-34s %10.4f %10.4f %9.1f%%\n', 'PIB', m1.GDP, m0.GDP, cambio(m1.GDP, m0.GDP));
fprintf('%-34s %10.4f %10.4f %9.1f%%\n', 'PTF agregada', m1.TFP, m0.TFP, cambio(m1.TFP, m0.TFP));
fprintf('%-34s %10.4f %10.4f %9.1f%%\n', 'PTF servicios', m1.TFP_S, m0.TFP_S, cambio(m1.TFP_S, m0.TFP_S));
fprintf('%-34s %10.4f %10.4f %9.1f%%\n', 'PTF industria', m1.TFP_M, m0.TFP_M, cambio(m1.TFP_M, m0.TFP_M));
fprintf('%-34s %10.1f %10.1f\n', 'Empleados por establ., servicios', m1.size_S, m0.size_S);
fprintf('%-34s %10.1f %10.1f\n', 'Empleados por establ., industria', m1.size_M, m0.size_M);
fprintf('%-34s %10.2f %10.2f\n', 'Financiamiento externo / PIB', m1.ExtFin_GDP, m0.ExtFin_GDP);
fprintf('%-34s %10.0e %10.0e\n', 'Error maximo de los mercados', i1.max_err, i0.max_err);
fprintf('\nBKS (phi = 0 contra phi = 1): PTF agregada -36%%, servicios -26%%, industria -55%%.\n');

if strcmp(grilla, 'chica'), base = fullfile(aqui, 'resultados_prueba'); else, base = fullfile(aqui, 'resultados'); end
salida = fullfile(base, ['modelo_base_' grilla]);
if ~exist(salida, 'dir'), mkdir(salida); end
save(fullfile(salida, 'modelo_base.mat'), 'm1', 'm0', 'prm');
fprintf('\nResultados en %s\n', salida);
