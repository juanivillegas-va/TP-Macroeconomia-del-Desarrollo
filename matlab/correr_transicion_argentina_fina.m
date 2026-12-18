% CORRER_TRANSICION_ARGENTINA_FINA  Punto 3: la transicion argentina (mejora del
% credito de phi_AR a 0,5) con la grilla de talento fina. Es una copia de
% correr_transicion_grilla_fina.m con las opciones del README (paso 5, punto 3)
% y opciones que se pueden fijar antes de llamar al script.
%
% Lo que sigue es el encabezado de correr_transicion_grilla_fina.m: chequeo de
% robustez de la transicion con la
% celda de talento de abajo partida en 5 (ver grilla_fina/grilla_talento.m).
%
% Es una copia de correr_transicion.m con tres diferencias:
%   1. usa grilla_fina/grilla_talento.m en lugar de la de modelo_base (la pone
%      adelante en el path y la saca al terminar; los archivos originales no
%      se tocan);
%   2. agrega 4 nodos de talento por sector (los del 70% de abajo), asi que
%      el resto de la grilla queda identica;
%   3. guarda en otra carpeta: resultados_prueba/transicion_chica_grilla_fina<etiqueta>/
%      (o resultados/transicion_<grilla>_grilla_fina<etiqueta>/).
% Antes de la transicion imprime los momentos calibrados con las dos grillas,
% para ver si la grilla nueva mueve la calibracion.
%
% OJO: si se corta con Ctrl+C, correr  rmpath(fullfile(pwd, 'grilla_fina'))
% antes de usar cualquier otro script, para volver a la grilla original.
%
if ~exist('grilla', 'var'),   grilla = 'chica'; end
prueba_quieta     = false;
chequeo_horizonte = false;
if ~exist('retomar', 'var'),  retomar = false; end
if ~exist('phi_ini', 'var'),  phi_ini = 0.082; end
phi_fin           = 0.5;
if ~exist('gammas', 'var'),   gammas = 0.8952427665804356; end
T                 = 125;
T_chequeo         = 150;
if ~exist('tol', 'var'),      tol = 1e-3; end
if ~exist('etiqueta', 'var'), etiqueta = '_argentina'; end

aqui = fileparts(mfilename('fullpath'));
fina = fullfile(aqui, 'grilla_fina');
if any(strcmp(strsplit(path, pathsep), fina)), rmpath(fina); end
addpath(fullfile(aqui, 'modelo_base'), fullfile(aqui, 'transicion'));

prm = parametros();
switch grilla
    case 'chica',      prm.Na = 80;  prm.Nz = 21;
    case 'intermedia', prm.Na = 150; prm.Nz = 27;
    case 'completa'    % la de parametros.m
    otherwise, error('grilla tiene que ser chica, intermedia o completa');
end
if strcmp(grilla, 'chica'), base = fullfile(aqui, 'resultados_prueba'); else, base = fullfile(aqui, 'resultados'); end
salida = fullfile(base, ['transicion_' grilla '_grilla_fina' etiqueta]);

% momentos con la grilla original (crédito perfecto, r = 4%)
o_vieja = vaciar_produccion(prm, 0.04);
% desde aca, grilla de talento con la celda de abajo partida
addpath(fina);
prm.Nz = prm.Nz + 4;
o_nueva = vaciar_produccion(prm, 0.04);
fprintf('\nMomentos con credito perfecto (r = 4%%)      original   grilla fina\n');
fprintf('  empleados por empresa, servicios          %8.2f   %8.2f\n', o_vieja.size_S, o_nueva.size_S);
fprintf('  empleados por empresa, industria          %8.2f   %8.2f\n', o_vieja.size_M, o_nueva.size_M);
fprintf('  peso de la industria en el PBI            %8.3f   %8.3f\n', o_vieja.manuf_share, o_nueva.manuf_share);
fprintf('  empleo del 10%% mas grande                 %8.3f   %8.3f\n', o_vieja.top10, o_nueva.top10);
fprintf('  cierre anual                              %8.3f   %8.3f\n', o_vieja.exit, o_nueva.exit);
fprintf('  salario                                   %8.3f   %8.3f\n\n', o_vieja.w, o_nueva.w);
if ~exist(salida, 'dir'), mkdir(salida); end

gr = grillas(prm);
o = vaciar_produccion(prm, 0.04);
pS_ref = o.pS;
if prueba_quieta, phi_ini = phi_fin; end
op = struct('T', T, 'tol', tol, 'maxstep', [0.03 0.25 0.25]);   % pasos probados: convergen igual y mas rapido

guess = @(phi) (phi >= 1)*[0.04 o.w o.pS] + (phi < 1 && phi >= 0.4)*[-0.0143 1.2951 0.9930] + (phi < 0.4)*[-0.043 0.643 0.726];
res = struct('gamma', {}, 'T', {}, 'S', {}, 'info', {}, 't12_S', {}, 't12_M', {}, 't12_PTF', {}, ...
             't12_K', {}, 't12_S_imp', {}, 't12_M_imp', {});
try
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
    opi = con_checkpoint(op, salida, p.gamma, T, phi_ini, phi_fin, retomar);
    [S, info] = transicion(p1, gr, ini, fin, pS_ref, opi);
    res(end + 1) = resumen(p.gamma, T, S, info);

    if chequeo_horizonte && i == 1 && ~prueba_quieta
        % mismo shock con T = 150, arrancando del camino de T = 125
        fprintf('===== gamma %.3f: transicion (T = %d, chequeo del horizonte)\n', p.gamma, T_chequeo);
        X0 = [S.r S.w S.pS];
        X0 = [X0; repmat([fin.r fin.w fin.pS], T_chequeo - T, 1)];
        op2 = con_checkpoint(op, salida, p.gamma, T_chequeo, phi_ini, phi_fin, retomar);
        op2.T = T_chequeo;
        if ~isfield(op2, 'X0') || isempty(op2.X0), op2.X0 = X0; end
        [S2, info2] = transicion(p1, gr, ini, fin, pS_ref, op2);
        res(end + 1) = resumen(p.gamma, T_chequeo, S2, info2);
    end

    guardar(res, salida, phi_ini, phi_fin, grilla);
end

catch err
    rmpath(fina);
    rethrow(err);
end
rmpath(fina);   % vuelve a la grilla original

% tabla final y graficos (solo las corridas con T principal)
principal = res([res.T] == T);
try
    grafico_punto2(principal, salida);
catch err
    fprintf('No se pudo hacer el grafico (%s). La tabla quedo guardada.\n', err.message);
end
fprintf('\nResultados en %s (grilla de talento fina)\n', salida);
