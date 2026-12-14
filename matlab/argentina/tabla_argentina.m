function tabla_argentina(m1, M, periodos, archivo)
% TABLA_ARGENTINA  Credito perfecto (phi = 1) contra el phi de cada periodo:
% imprime la tabla y la guarda en archivo (csv). Cambios en % contra phi = 1.
filas = {
    'phi',                               'phi',        '%10.4f', false
    'Financiamiento externo / PIB',      'ExtFin_GDP', '%10.3f', false
    'Tasa de interes r',                 'r',          '%10.4f', false
    'Salario w',                         'w',          '%10.4f', false
    'Precio de servicios pS',            'pS',         '%10.4f', false
    'PIB',                               'GDP',        '%10.4f', true
    'PTF agregada',                      'TFP',        '%10.4f', true
    'PTF servicios',                     'TFP_S',      '%10.4f', true
    'PTF industria',                     'TFP_M',      '%10.4f', true
    'Producto servicios',                'YS',         '%10.4f', true
    'Producto industria',                'YM',         '%10.4f', true
    'Capital / PIB',                     'KY',         '%10.3f', false
    'Empresarios servicios (fraccion)',  'NS',         '%10.4f', false
    'Empresarios industria (fraccion)',  'NM',         '%10.4f', false
    'Empleados por establ., servicios',  'size_S',     '%10.1f', false
    'Empleados por establ., industria',  'size_M',     '%10.1f', false
    'Error maximo de los mercados',      'max_err',    '%10.0e', false
    };
k = find(~cellfun(@isempty, M));
if isempty(k), fprintf('Ningun periodo quedo dentro de la curva: no hay tabla.\n'); return; end
cambio = @(x1, x0) 100*(x0/x1 - 1);

fprintf('\n%-34s %10s', '', 'phi = 1');
for i = k, fprintf(' %10s %8s', periodos{i}, 'cambio'); end
fprintf('\n');
for f = 1:size(filas, 1)
    campo = filas{f, 2}; fmt = filas{f, 3};
    fprintf('%-34s ', filas{f, 1}); fprintf(fmt, m1.(campo));
    for i = k
        fprintf(' '); fprintf(fmt, M{i}.(campo));
        if filas{f, 4}, fprintf(' %7.1f%%', cambio(m1.(campo), M{i}.(campo))); else, fprintf(' %8s', ''); end
    end
    fprintf('\n');
end

fid = fopen(archivo, 'w');
fprintf(fid, 'variable,phi_1');
for i = k, fprintf(fid, ',%s,cambio_pct_%s', periodos{i}, periodos{i}); end
fprintf(fid, '\n');
for f = 1:size(filas, 1)
    campo = filas{f, 2};
    fprintf(fid, '%s,%.6g', campo, m1.(campo));
    for i = k
        fprintf(fid, ',%.6g', M{i}.(campo));
        if filas{f, 4}, fprintf(fid, ',%.3f', cambio(m1.(campo), M{i}.(campo))); else, fprintf(fid, ','); end
    end
    fprintf(fid, '\n');
end
fclose(fid);
end
