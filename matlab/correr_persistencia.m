% CORRER_PERSISTENCIA  Paso 2: mover la persistencia del talento (punto 1).
%
% Para cada gamma de la lista resuelve el modelo base con credito perfecto
% (phi = 1) y con credito malo (phi_bajo), mide cuanta PTF pierde cada sector
% y busca a partir de que persistencia la perdida queda por debajo de un corte.
% Guarda la tabla (punto1.csv, punto1.mat), las tablas para el Overleaf
% (punto1_tabla.tex, punto1_calibracion.tex) y el grafico (punto1_perdidas.png).
%
% Opciones (abajo):
%   grilla     'chica' (80 x 21, unos minutos) o 'completa' (250 x 35, la de
%              los numeros del trabajo: horas en Octave, menos en MATLAB).
%   gammas     persistencias a correr.
%   phi_bajo   credito malo (con phi = 0 el equilibrio es numericamente inestable).
%   recalibrar persistencias para el chequeo de robustez: para cada una se elige
%              beta para que r siga en 4% con credito perfecto y se repite la
%              comparacion (robustez.m). Vacio = no se hace. Se agrega al grafico
%              y a punto1_robustez.tex.
%   continuacion pasos para mover beta en el chequeo de robustez (mas pasos
%              para gamma muy alto, donde beta cambia mucho).
%
% Resultados: grilla chica -> resultados_prueba/persistencia_chica/
%             completa     -> resultados/persistencia_completa/

grilla   = 'chica';
gammas   = [0.75 0.80 0.85 0.8952427665804356 0.92 0.95 0.97 0.98 0.99];
phi_bajo = 0.10;
recalibrar = [];            % por ejemplo [0.85 0.95 0.99]
continuacion = 1;

aqui = fileparts(mfilename('fullpath'));
addpath(fullfile(aqui, 'modelo_base'), fullfile(aqui, 'persistencia'));

op = struct('gammas', gammas, 'phi_bajo', phi_bajo);
switch grilla
    case 'chica',    op.Na = 80; op.Nz = 21;
    case 'completa'  % la de parametros.m
    otherwise, error('grilla tiene que ser chica o completa');
end
if strcmp(grilla, 'chica'), base = fullfile(aqui, 'resultados_prueba'); else, base = fullfile(aqui, 'resultados'); end
op.salida = fullfile(base, ['persistencia_' grilla]);
R = punto1(op);

if ~isempty(recalibrar)
    G = zeros(numel(R.gamma), 4);           % arranque para credito malo: la solucion con todo fijo
    for i = 1:numel(R.gamma)
        e = R.equilibrios{i, 2}; G(i, :) = [R.gamma(i) e.r e.w e.pS];
    end
    opr = struct('phi_bajo', phi_bajo, 'guesses', G, 'continuacion', continuacion, 'salida', op.salida);
    if isfield(op, 'Na'), opr.Na = op.Na; opr.Nz = op.Nz; end
    Q = robustez(recalibrar, opr);
    guardar_robustez(Q, R, op.salida);
end
