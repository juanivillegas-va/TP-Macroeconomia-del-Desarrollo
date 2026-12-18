% CORRER_DESCOMPOSICION_GRILLA_FINA  Igual que correr_descomposicion.m, pero para
% las corridas de correr_transicion_grilla_fina.m (usa grilla_fina/grilla_talento.m,
% con 4 nodos de talento mas, y la saca del path al terminar).
%
% Texto original: Separa la perdida de PTF de cada sector, anio por anio
% de la transicion, en mala asignacion del capital y mala seleccion de quien
% opera (como la figura 4 de BKS, pero en la transicion).
%
% No vuelve a calcular la transicion: toma los caminos de precios ya resueltos
% por correr_transicion.m (punto2.mat), recalcula una vez los agregados de cada
% anio con esos precios y aplica descomponer.m.
%
% Opciones (abajo):
%   grilla   la de la corrida de correr_transicion.m ('chica' o 'intermedia')
%   archivo  punto2.mat de esa corrida
%
% Guarda descomposicion.mat y dos graficos en la carpeta del archivo:
%   descomposicion_caminos.png  PTF observada y contrafacticas, gamma calibrado;
%   descomposicion_partes.png   que parte de la brecha con el estado inicial
%                               explica cada canal, para cada gamma.

grilla  = 'chica';
archivo = fullfile('resultados_prueba', 'transicion_chica_grilla_fina', 'punto2.mat');
% para la grilla intermedia: fullfile('resultados', 'transicion_intermedia_grilla_fina', 'punto2.mat')
% corridas nuevas de correr_transicion.m guardan en otra carpeta, por ejemplo:
% archivo = fullfile('resultados_prueba', 'transicion_chica', 'punto2.mat');
% archivo = fullfile('resultados', 'transicion_intermedia', 'punto2.mat');   (grilla = 'intermedia')

aqui = fileparts(mfilename('fullpath'));
fina = fullfile(aqui, 'grilla_fina');
if any(strcmp(strsplit(path, pathsep), fina)), rmpath(fina); end
addpath(fullfile(aqui, 'modelo_base'), fullfile(aqui, 'transicion'));
addpath(fina);   % grilla de talento fina (se saca al final)
if ~exist(archivo, 'file'), archivo = fullfile(aqui, archivo); end
R = load(archivo);
salida = fileparts(archivo);

prm = parametros();
switch grilla
    case 'chica',      prm.Na = 80;  prm.Nz = 21;
    case 'intermedia', prm.Na = 150; prm.Nz = 27;
end
prm.Nz = prm.Nz + 4;   % los 4 nodos que agrega la grilla fina
gr = grillas(prm);
o = vaciar_produccion(prm, 0.04);
guess = @(phi) (phi >= 1)*[0.04 o.w o.pS] + (phi < 1)*[-0.043 0.643 0.726];

DC = struct('gamma', {}, 'anio', {}, 'S', {}, 'M', {}, 'ini', {}, 'fin', {});
for i = 1:numel(R.res)
    S = R.res(i).S;
    p = prm; p.gamma = R.res(i).gamma;
    fprintf('\n===== gamma %.3f: estados estacionarios\n', p.gamma);
    p0 = p; p0.phi = R.phi_ini;
    [A, st] = equilibrio(p0, gr, [S.ini.r S.ini.w S.ini.pS], [], [], [], false);
    [ini, st] = evaluar(p0, gr, A.r, A.w, A.pS, st);
    p1 = p; p1.phi = R.phi_fin;
    [A, st] = equilibrio(p1, gr, [S.fin.r S.fin.w S.fin.pS], [], [], [], false);
    [fin, st] = evaluar(p1, gr, A.r, A.w, A.pS, st); fin.v = st.v;
    fprintf('===== gamma %.3f: agregados de cada anio\n', p.gamma);
    X = [S.r, log(S.w), log(S.pS)];
    [F, Ag] = evaluar_camino(p1, gr, ini.g, fin.v, X, S.phi(:)');
    fprintf('      error maximo de los mercados con este camino: %.1e\n', max(abs(F(:))));
    T = size(X, 1);
    d.gamma = p.gamma; d.anio = S.anio;
    for j = {'S', 'M'}
        d.(j{1}) = struct('TFP', zeros(T, 1), 'cap', zeros(T, 1), 'tal', zeros(T, 1));
    end
    for t = 1:T
        Dt = descomponer(p1, gr, Ag{t});
        for j = {'S', 'M'}
            d.(j{1}).TFP(t) = Dt.(['TFP_' j{1}]);
            d.(j{1}).cap(t) = Dt.(['TFP_' j{1} '_cap']);
            d.(j{1}).tal(t) = Dt.(['TFP_' j{1} '_tal']);
        end
    end
    d.ini = descomponer(p0, gr, ini);
    d.fin = descomponer(p1, gr, fin);
    DC(i) = d;

    % resumen: que parte de la brecha con el estado inicial explica cada canal
    fprintf('\n gamma %.3f | anio | brecha PTF | capital | seleccion | resto   (en %% de la brecha)\n', p.gamma);
    for j = {'S', 'M'}
        x0 = d.ini.(['TFP_' j{1}]);
        for t = [1 6 11 21 31 61 T]
            b = x0 - d.(j{1}).TFP(t);
            fprintf('   %s       | %4d | %9.1f%% | %6.0f%% | %8.0f%% | %5.0f%%\n', j{1}, S.anio(t), 100*b/x0, ...
                100*(d.(j{1}).cap(t) - d.(j{1}).TFP(t))/b, 100*(d.(j{1}).tal(t) - d.(j{1}).cap(t))/b, ...
                100*(x0 - d.(j{1}).tal(t))/b);
        end
    end
end
rmpath(fina);   % vuelve a la grilla original
save(fullfile(salida, 'descomposicion.mat'), 'DC');
try
    grafico_descomposicion(DC, salida);
catch err
    fprintf('No se pudo hacer el grafico (%s).\n', err.message);
end
fprintf('\nResultados en %s\n', salida);
