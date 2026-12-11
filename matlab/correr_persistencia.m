% CORRER_PERSISTENCIA  Paso 2: mover la persistencia del talento (gamma).
%
% Para cada gamma de la grilla resuelve el modelo base con credito perfecto
% (phi = 1) y con credito malo (phi = 0.10), mide cuanta PTF pierde cada sector
% y busca a partir de que persistencia la perdida queda por debajo de un corte.
% Guarda la tabla (punto1.csv, punto1.mat) y el grafico (punto1.png) en resultados/.
%
% Con la grilla completa son 18 equilibrios: lleva horas en Octave (menos en
% MATLAB). Para probar, poner rapido = true (grillas chicas y 3 persistencias).

rapido = false;

aqui = fileparts(mfilename('fullpath'));
addpath(fullfile(aqui, 'modelo_base'), fullfile(aqui, 'persistencia'));

if rapido
    R = punto1(struct('Na', 80, 'Nz', 21, 'gammas', [0.8952427665804356 0.95 0.99], ...
                      'salida', fullfile(aqui, 'resultados_prueba')));
else
    R = punto1(struct('salida', fullfile(aqui, 'resultados')));
end
