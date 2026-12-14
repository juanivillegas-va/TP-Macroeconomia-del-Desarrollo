function guardar_punto1(R, salida, cortes)
% GUARDAR_PUNTO1  Imprime y guarda los resultados del punto 1 (lo usa punto1.m):
%   punto1.csv              tabla de perdidas por persistencia
%   punto1.mat              todo (R)
%   punto1_tabla.tex        tabla de perdidas para el Overleaf
%   punto1_calibracion.tex  momentos de la calibracion para el Overleaf
%   punto1_momentos.csv/.tex como cambian los momentos del benchmark (phi = 1)
%                           al mover gamma con todo lo demas fijo
%   punto1_perdidas.png     grafico (grafico_punto1.m)
%   punto1_tasa.png         tasa de interes segun gamma (grafico_tasa.m)
if nargin < 3, cortes = [0.05 0.10 0.15 0.20]; end
if ~exist(salida, 'dir'), mkdir(salida); end
n = numel(R.gamma);

fprintf('\n gamma  anios | PTF serv  PTF ind | Y serv  Y ind |  PIB | FinExt/PIB | error\n');
for i = 1:n
    fprintf('%6.3f %6.1f | %7.1f%% %7.1f%% | %5.1f%% %5.1f%% | %4.1f%% | %6.2f | %.0e\n', R.gamma(i), R.anios(i), ...
        100*R.perdida_PTF_S(i), 100*R.perdida_PTF_M(i), 100*R.perdida_Y_S(i), 100*R.perdida_Y_M(i), ...
        100*R.perdida_PIB(i), R.finext_bajo(i), R.error(i));
end

% umbrales: persistencia minima para que la perdida quede debajo de cada corte
R.cortes = cortes(:);
R.umbral_S = umbral(R.anios, R.perdida_PTF_S, cortes);
R.umbral_M = umbral(R.anios, R.perdida_PTF_M, cortes);
fprintf('\n');
for k = 1:numel(cortes)
    fprintf('corte %2.0f%% -> servicios: %s | industria: %s\n', 100*cortes(k), ...
        texto_umbral(R.umbral_S(k), R.anios(end)), texto_umbral(R.umbral_M(k), R.anios(end)));
end

% csv y mat
fid = fopen(fullfile(salida, 'punto1.csv'), 'w');
fprintf(fid, 'gamma,anios_idea,perdida_PTF_S,perdida_PTF_M,perdida_Y_S,perdida_Y_M,perdida_PIB,perdida_PTF,finext_bajo,r_bajo,r_perfecto,error\n');
for i = 1:n
    fprintf(fid, '%.6f,%.2f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.2e\n', R.gamma(i), R.anios(i), ...
        R.perdida_PTF_S(i), R.perdida_PTF_M(i), R.perdida_Y_S(i), R.perdida_Y_M(i), R.perdida_PIB(i), ...
        R.perdida_PTF(i), R.finext_bajo(i), R.r_bajo(i), R.r_perfecto(i), R.error(i));
end
fclose(fid);
save(fullfile(salida, 'punto1.mat'), 'R');

% tabla de perdidas para el Overleaf (coma decimal)
c = @(fmt, x) strrep(sprintf(fmt, x), '.', '{,}');
fid = fopen(fullfile(salida, 'punto1_tabla.tex'), 'w');
fprintf(fid, '%% Generada por guardar_punto1.m\n');
fprintf(fid, '\\begin{tabular}{ccccc}\n\\toprule\n');
fprintf(fid, '$\\gamma$ & Años que dura una idea & PTF servicios & PTF industria & PIB \\\\\n\\midrule\n');
for i = 1:n
    fprintf(fid, '%s & %s & %s\\%% & %s\\%% & %s\\%% \\\\\n', c('%.3f', R.gamma(i)), c('%.1f', R.anios(i)), ...
        c('%.1f', 100*R.perdida_PTF_S(i)), c('%.1f', 100*R.perdida_PTF_M(i)), c('%.1f', 100*R.perdida_PIB(i)));
end
fprintf(fid, '\\bottomrule\n\\end{tabular}\n');
fclose(fid);

% momentos de la calibracion para el Overleaf: salen del equilibrio con
% credito perfecto y la persistencia calibrada (si esta en la grilla)
if isfield(R, 'calibracion')
    K = R.calibracion;
    [dg, ic] = min(abs(R.gamma - K.gamma));
    if isfield(R, 'equilibrios') && dg < 1e-6
        e = R.equilibrios{ic, 1};
        K.size_S = e.size_S; K.size_M = e.size_M; K.top10 = e.top10; K.r = e.r;
        K.manuf_share = e.YM/(e.pS*e.YS + e.YM);
        K.exit = (1 - K.gamma)*(e.NS*(1 - e.NS) + e.NM*(1 - e.NM))/(e.NS + e.NM);
    end
    fid = fopen(fullfile(salida, 'punto1_calibracion.tex'), 'w');
    fprintf(fid, '%% Generada por guardar_punto1.m (credito perfecto, gamma = %.4f, grilla %d x %d)\n', K.gamma, K.Na, K.Nz);
    fprintf(fid, '\\begin{tabular}{lcc}\n\\toprule\n');
    fprintf(fid, 'Momento & Dato (EE.UU.) & Modelo \\\\\n\\midrule\n');
    fprintf(fid, 'Empleados por establecimiento, servicios & 14 & %s \\\\\n', c('%.1f', K.size_S));
    fprintf(fid, 'Empleados por establecimiento, manufacturas & 47 & %s \\\\\n', c('%.1f', K.size_M));
    fprintf(fid, 'Participación de manufacturas en el PIB & 0{,}25 & %s \\\\\n', c('%.3f', K.manuf_share));
    fprintf(fid, 'Tasa de cierre de establecimientos & 0{,}10 & %s \\\\\n', c('%.3f', K.exit));
    fprintf(fid, 'Tasa de interés & 0{,}04 & %s \\\\\n', c('%.3f', K.r));
    fprintf(fid, 'Empleo del 10\\%% de establecimientos más grandes & 0{,}69 & %s \\\\\n', c('%.3f', K.top10));
    fprintf(fid, '\\bottomrule\n\\end{tabular}\n');
    fclose(fid);
end

% como cambian los momentos del benchmark al mover gamma (todo lo demas fijo):
% en BKS gamma se calibra junto con los demas parametros, asi que al moverlo
% cambia tambien la distribucion de tamanios (comentario de Danilo)
if isfield(R, 'equilibrios')
    fid = fopen(fullfile(salida, 'punto1_momentos.csv'), 'w');
    fprintf(fid, 'gamma,anios_idea,tasa_cierre,empleados_S,empleados_M,top10,manuf_share,r\n');
    fid2 = fopen(fullfile(salida, 'punto1_momentos.tex'), 'w');
    fprintf(fid2, '%% Generada por guardar_punto1.m: benchmark con credito perfecto, todo fijo salvo gamma\n');
    fprintf(fid2, '\\begin{tabular}{ccccccc}\n\\toprule\n');
    fprintf(fid2, '$\\gamma$ & Años & Tasa de cierre & Empleados S & Empleados M & Top 10\\%% & $r$ \\\\\n\\midrule\n');
    fprintf('\n Momentos con credito perfecto (todo fijo salvo gamma):\n gamma  anios | cierre  empl S  empl M  top10  ind/PIB     r\n');
    for i = 1:n
        e = R.equilibrios{i, 1};
        cierre = (1 - R.gamma(i))*(e.NS*(1 - e.NS) + e.NM*(1 - e.NM))/(e.NS + e.NM);
        ms = e.YM/(e.pS*e.YS + e.YM);
        fprintf('%6.3f %6.1f | %6.3f %6.1f %7.1f %6.3f %6.3f %6.3f\n', R.gamma(i), R.anios(i), cierre, e.size_S, e.size_M, e.top10, ms, e.r);
        fprintf(fid, '%.6f,%.2f,%.4f,%.3f,%.3f,%.4f,%.4f,%.5f\n', R.gamma(i), R.anios(i), cierre, e.size_S, e.size_M, e.top10, ms, e.r);
        fprintf(fid2, '%s & %s & %s & %s & %s & %s & %s \\\\\n', c('%.3f', R.gamma(i)), c('%.1f', R.anios(i)), c('%.3f', cierre), ...
            c('%.1f', e.size_S), c('%.1f', e.size_M), c('%.3f', e.top10), c('%.3f', e.r));
    end
    fprintf(fid2, '\\bottomrule\n\\end{tabular}\n');
    fclose(fid); fclose(fid2);
end

try
    grafico_punto1(R, salida);
    grafico_tasa(R, salida);
catch err
    fprintf('No se pudo hacer el grafico (%s). La tabla quedo guardada.\n', err.message);
end
fprintf('\nResultados en %s\n', salida);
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
