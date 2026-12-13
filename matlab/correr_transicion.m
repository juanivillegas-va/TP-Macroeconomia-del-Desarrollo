% CORRER_TRANSICION  Paso 3: transicion despues de un shock al credito.
%
% Para cada persistencia de la grilla:
%   1. resuelve el estado estacionario inicial (phi_ini) y el final (phi_fin);
%   2. calcula la transicion con prevision perfecta (transicion.m), como en
%      Buera y Shin (2013, apendice B.2);
%   3. mide cuantos anios tarda la PTF de cada sector en hacer la mitad del
%      camino (Moll 2014), desde el estado inicial y desde el impacto.
% Guarda la tabla (punto2.csv), los caminos (punto2.mat) y los graficos
% (punto2_caminos.png, punto2_vida_media.png). Guarda despues de cada gamma,
% asi que si la corrida se corta no se pierde lo ya hecho.
%
% Opciones (abajo):
%   grilla             'chica' (80 x 21, ~30 min por gamma en MATLAB),
%                      'intermedia' (150 x 27, varias horas por gamma) o
%                      'completa' (250 x 35, inviable para la transicion).
%   prueba_quieta      true: phi no cambia y la economia arranca en su estado
%                      estacionario; se tiene que quedar ahi (una iteracion).
%   chequeo_horizonte  true: para el primer gamma repite la transicion con
%                      T = 150 y compara las vidas medias con T = 125.
%
% Resultados: grilla chica -> resultados_prueba/transicion_chica/
%             otras        -> resultados/transicion_<grilla>/

grilla            = 'chica';
prueba_quieta     = false;
chequeo_horizonte = false;
phi_ini           = 1;
phi_fin           = 0.10;
gammas            = [0.8952427665804356 0.92 0.95];
T                 = 125;
T_chequeo         = 150;
tol               = 5e-4;

aqui = fileparts(mfilename('fullpath'));
addpath(fullfile(aqui, 'modelo_base'), fullfile(aqui, 'transicion'));

prm = parametros();
switch grilla
    case 'chica',      prm.Na = 80;  prm.Nz = 21;
    case 'intermedia', prm.Na = 150; prm.Nz = 27;
    case 'completa'    % la de parametros.m
    otherwise, error('grilla tiene que ser chica, intermedia o completa');
end
if strcmp(grilla, 'chica'), base = fullfile(aqui, 'resultados_prueba'); else, base = fullfile(aqui, 'resultados'); end
salida = fullfile(base, ['transicion_' grilla]);
if ~exist(salida, 'dir'), mkdir(salida); end

gr = grillas(prm);
o = vaciar_produccion(prm, 0.04);
pS_ref = o.pS;
if prueba_quieta, phi_ini = phi_fin; end
op = struct('T', T, 'tol', tol, 'maxstep', [0.03 0.25 0.25]);   % pasos probados: convergen igual y mas rapido

guess = @(phi) (phi >= 1)*[0.04 o.w o.pS] + (phi < 1)*[-0.043 0.643 0.726];
res = struct('gamma', {}, 'T', {}, 'S', {}, 'info', {}, 't12_S', {}, 't12_M', {}, 't12_PTF', {}, ...
             't12_K', {}, 't12_S_imp', {}, 't12_M_imp', {});
for i = 1:numel(gammas)
    p = prm; p.gamma = gammas(i);
    fprintf('\n===== gamma %.3f: estado estacionario inicial (phi = %.2f)\n', p.gamma, phi_ini);
    p0 = p; p0.phi = phi_ini;
    [A, st] = equilibrio(p0, gr, guess(phi_ini));
    [ini, st] = evaluar(p0, gr, A.r, A.w, A.pS, st);
    fprintf('===== gamma %.3f: estado estacionario final (phi = %.2f)\n', p.gamma, phi_fin);
    p1 = p; p1.phi = phi_fin;
    if phi_fin == phi_ini
        fin = ini; fin.v = st.v;
    else
        [A, st] = equilibrio(p1, gr, guess(phi_fin));
        [fin, st] = evaluar(p1, gr, A.r, A.w, A.pS, st); fin.v = st.v;
    end
    fprintf('===== gamma %.3f: transicion (T = %d)\n', p.gamma, T);
    [S, info] = transicion(p1, gr, ini, fin, pS_ref, op);
    res(end + 1) = resumen(p.gamma, T, S, info);

    if chequeo_horizonte && i == 1 && ~prueba_quieta
        % mismo shock con T = 150, arrancando del camino de T = 125
        fprintf('===== gamma %.3f: transicion (T = %d, chequeo del horizonte)\n', p.gamma, T_chequeo);
        X0 = [S.r S.w S.pS];
        X0 = [X0; repmat([fin.r fin.w fin.pS], T_chequeo - T, 1)];
        op2 = op; op2.T = T_chequeo; op2.X0 = X0;
        [S2, info2] = transicion(p1, gr, ini, fin, pS_ref, op2);
        res(end + 1) = resumen(p.gamma, T_chequeo, S2, info2);
    end

    guardar(res, salida, phi_ini, phi_fin, grilla);
end

% tabla final y graficos (solo las corridas con T principal)
principal = res([res.T] == T);
try
    grafico_punto2(principal, salida);
catch err
    fprintf('No se pudo hacer el grafico (%s). La tabla quedo guardada.\n', err.message);
end
fprintf('\nResultados en %s\n', salida);
