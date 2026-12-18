% CORRER_ARGENTINA  Punto 3: el phi de Argentina (3.2) y cuanto pierde (3.3).
%
%   1. Resuelve el estado estacionario con credito perfecto (phi = 1).
%   2. Barre phi hacia abajo (phis), usando cada solucion como punto de partida
%      de la siguiente, y arma la curva phi -> financiamiento externo / PIB
%      (ExtFin_GDP de medidas.m).
%   3. Para cada dato (financiamiento externo / PIB de Argentina en un periodo)
%      interpola el phi en la curva y lo confirma: resuelve el equilibrio en
%      ese phi y, si el ratio del modelo no da el dato, corrige reemplazando el
%      extremo del tramo que corresponde y vuelve a interpolar (calibrar_phi.m).
%   4. Compara cada phi argentino con phi = 1: precios, PIB, PTF agregada y por
%      sector, tamanios y financiamiento externo (como correr_modelo_base.m).
%
% Opciones (abajo):
%   grilla    'chica' (80 x 21, unos minutos), 'intermedia' (150 x 27) o
%             'completa' (250 x 35, horas). Primero la chica.
%   datos     financiamiento externo / PIB de Argentina, uno por periodo.
%   periodos  nombre de cada periodo (para las tablas y el grafico).
%   phis      barrido de phi, de mayor a menor. Tiene que llegar a un ratio por
%             debajo del dato mas bajo: si no, el dato queda fuera de la curva.
%             Con phi mas chico el equilibrio cuesta mas (r se acerca a -delta).
%   tol_dato  distancia maxima entre el ratio del modelo y el dato.
%   tol       error maximo de los mercados en cada equilibrio.
%   detalle   true: imprime cada evaluacion de equilibrio.m.
%   gamma     persistencia del talento. [] = la de parametros.m (EE.UU., 0.895).
%             Para 3.7, el gamma argentino: phi = 1 y el phi argentino se
%             resuelven con ese gamma (la comparacion es Argentina con su
%             persistencia, con y sin friccion financiera).
%   talento_fino  true: grilla de talento con la celda de abajo partida en
%             cinco (grilla_fina/, paso 5 del README), con 4 nodos mas por
%             sector. Es la que usan el punto 2 y las transiciones del punto 3.
%   guess_barrido  precios (r, w, pS) de partida del barrido de phi.
%
% Las opciones se pueden fijar antes de llamar al script, por ejemplo
%   matlab -batch "grilla = 'completa'; gamma = 0.845; correr_argentina"
%
% OJO: si se corta con Ctrl+C usando talento_fino, correr
% rmpath(fullfile(pwd, 'grilla_fina')) antes de cualquier otro script.
%
% Resultados: grilla chica -> resultados_prueba/argentina_chica/
%             otras        -> resultados/argentina_<grilla>/
%             (con gamma: argentina_<grilla>_gamma<valor>/; con talento_fino
%             la carpeta termina en _grilla_fina)
%   argentina_curva.csv  el barrido (y los phi de la calibracion): ratio,
%                        precios, PTF y error de cada phi
%   argentina_tabla.csv  phi = 1 contra el phi de cada periodo
%   argentina.mat        todo lo anterior, con las medidas completas
%   argentina_curva.png  la curva, el dato y el phi argentino

if ~exist('grilla', 'var'),   grilla   = 'chica'; end
if ~exist('datos', 'var'),    datos    = 0.28; end
if ~exist('periodos', 'var'), periodos = {'1991-2000'}; end
if ~exist('phis', 'var'),     phis     = 0.10:-0.01:0.05; end
if ~exist('tol_dato', 'var'), tol_dato = 0.002; end
if ~exist('tol', 'var'),      tol      = 1e-4; end
if ~exist('maxit', 'var'),    maxit    = 4; end      % intentos de calibrar_phi para acercarse al dato
if ~exist('detalle', 'var'),  detalle  = false; end
if ~exist('gamma', 'var'),    gamma    = []; end
if ~exist('talento_fino', 'var'),  talento_fino  = true; end
if ~exist('guess_barrido', 'var'), guess_barrido = [-0.043 0.643 0.726]; end

aqui = fileparts(mfilename('fullpath'));
fina = fullfile(aqui, 'grilla_fina');
if any(strcmp(strsplit(path, pathsep), fina)), rmpath(fina); end
addpath(fullfile(aqui, 'modelo_base'), fullfile(aqui, 'argentina'));
if numel(datos) ~= numel(periodos), error('datos y periodos tienen que tener el mismo largo'); end

prm = parametros();
switch grilla
    case 'chica',      prm.Na = 80;  prm.Nz = 21;
    case 'intermedia', prm.Na = 150; prm.Nz = 27;
    case 'completa'    % la de parametros.m
    otherwise, error('grilla tiene que ser chica, intermedia o completa');
end
if talento_fino
    addpath(fina);           % grilla_talento.m con la celda de abajo partida
    prm.Nz = prm.Nz + 4;
end
if strcmp(grilla, 'chica'), base = fullfile(aqui, 'resultados_prueba'); else, base = fullfile(aqui, 'resultados'); end
salida = fullfile(base, ['argentina_' grilla]);
if ~isempty(gamma)
    prm.gamma = gamma;
    salida = sprintf('%s_gamma%.3f', salida, gamma);
end
if talento_fino, salida = [salida '_grilla_fina']; end
if ~exist(salida, 'dir'), mkdir(salida); end

gr = grillas(prm);
o = vaciar_produccion(prm, 0.04);
pS_ref = o.pS;      % precios del benchmark para valuar el producto (BKS)
t_total = tic;

% 1) Credito perfecto
fprintf('\n===== Credito perfecto (phi = 1)\n');
m1 = resolver_phi(prm, gr, 1, [0.04 o.w o.pS], [], pS_ref, tol, detalle);

% 2) Barrido de phi hacia abajo
fprintf('\n===== Barrido de phi (%d valores, de %.2f a %.2f)\n', numel(phis), phis(1), phis(end));
curva = cell(1, numel(phis)); sts = cell(1, numel(phis));
guess = guess_barrido; st = [];
for i = 1:numel(phis)
    [m, st_i] = resolver_phi(prm, gr, phis(i), guess, st, pS_ref, tol, detalle);
    curva{i} = m; sts{i} = st_i;
    if m.converged
        guess = [m.r m.w m.pS]; st = st_i;   % arrancar el proximo desde esta solucion
    end
end
curva = [curva{:}];

% 3) phi de cada periodo
M = cell(1, numel(datos));
for k = 1:numel(datos)
    fprintf('\n===== %s: dato %.3f\n', periodos{k}, datos(k));
    [Mk, pasos, st_pasos] = calibrar_phi(datos(k), curva, sts, prm, gr, pS_ref, tol, tol_dato, maxit, detalle);
    curva = [curva pasos]; sts = [sts st_pasos];   % los periodos siguientes tienen mas puntos
    if isempty(Mk), continue; end
    Mk.periodo = periodos{k};
    M{k} = Mk;
end
[~, ord] = sort([curva.phi], 'descend'); curva = curva(ord);
clear sts st st_i st_pasos

% 4) Resultados
fprintf('\n===== phi argentino\n');
fprintf('%-12s %8s %12s %10s %12s %s\n', 'periodo', 'dato', 'phi interp.', 'phi', 'FinExt/PIB', '');
for k = 1:numel(datos)
    if isempty(M{k})
        fprintf('%-12s %8.3f   fuera de la curva: ampliar phis\n', periodos{k}, datos(k));
        continue
    end
    nota = '';
    if ~M{k}.ok, nota = 'OJO: no llego al dato (ver arriba)'; end
    fprintf('%-12s %8.3f %12.4f %10.4f %12.4f %s\n', periodos{k}, datos(k), M{k}.phi_interp, M{k}.phi, M{k}.ExtFin_GDP, nota);
end
tabla_argentina(m1, M, periodos, fullfile(salida, 'argentina_tabla.csv'));

fid = fopen(fullfile(salida, 'argentina_curva.csv'), 'w');
fprintf(fid, 'phi,ExtFin_GDP,r,w,pS,GDP,TFP,TFP_S,TFP_M,size_S,size_M,error,convergio\n');
for c = [m1 curva]
    fprintf(fid, '%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.3f,%.3f,%.2e,%d\n', c.phi, c.ExtFin_GDP, ...
        c.r, c.w, c.pS, c.GDP, c.TFP, c.TFP_S, c.TFP_M, c.size_S, c.size_M, c.max_err, c.converged);
end
fclose(fid);
save(fullfile(salida, 'argentina.mat'), 'm1', 'curva', 'M', 'datos', 'periodos', 'phis', 'grilla', 'prm', 'tol_dato');
try
    grafico_argentina(curva, M, periodos, fullfile(salida, 'argentina_curva.png'));
catch err
    fprintf('No se pudo hacer el grafico (%s). Las tablas quedaron guardadas.\n', err.message);
end
if talento_fino, rmpath(fina); end   % vuelve a la grilla de talento original
fprintf('\nListo en %.0f s. Resultados en %s\n', toc(t_total), salida);
