function grafico_argentina(curva, M, periodos, archivo)
% GRAFICO_ARGENTINA  Financiamiento externo / PIB del modelo segun phi (la
% curva del barrido), con el dato de cada periodo (linea punteada) y el phi
% argentino que le corresponde (punto).
% (archivo en UTF-8: MATLAB R2020a o posterior, u Octave)
azul = [0.165 0.478 0.690]; rojo = [0.769 0.341 0.165];
gris = [0.55 0.55 0.55]; tinta = [0.2 0.2 0.2];
fs = 13;
coma = @(x, f) strrep(sprintf(f, x), '.', ',');

ok = [curva.converged];
[ph, o] = sort([curva(ok).phi]);
ef = [curva(ok).ExtFin_GDP]; ef = ef(o);
k = find(~cellfun(@isempty, M));
todos = ef;
for i = k, todos = [todos M{i}.dato]; end %#ok<AGROW>
pad = 0.06*(max(ph) - min(ph));
xl = [min(ph) - pad, max(ph) + pad];
yl = [0, 1.12*max(todos)];

h = figure('Visible', 'off', 'Position', [100 100 640 440]);
ax = axes('Parent', h); hold(ax, 'on');
for i = k
    d = M{i}.dato; pa = M{i}.phi; ea = M{i}.ExtFin_GDP;
    plot(ax, xl, [d d], '--', 'Color', gris, 'LineWidth', 1);
    text(xl(1) + 0.02*diff(xl), d, sprintf('Argentina %s: %s', periodos{i}, coma(d, '%.2f')), ...
        'VerticalAlignment', 'bottom', 'Color', tinta, 'FontSize', fs - 1, 'Interpreter', 'none');
    plot(ax, [pa pa], [yl(1) ea], ':', 'Color', gris, 'LineWidth', 1);
    text(pa + 0.01*diff(xl), yl(1) + 0.04*diff(yl), ['\phi = ' coma(pa, '%.3f')], ...
        'Color', tinta, 'FontSize', fs - 1);
end
plot(ax, ph, ef, '-o', 'Color', azul, 'LineWidth', 2, 'MarkerSize', 6, 'MarkerFaceColor', azul);
for i = k
    plot(ax, M{i}.phi, M{i}.ExtFin_GDP, 'o', 'MarkerSize', 9, 'MarkerFaceColor', rojo, ...
        'MarkerEdgeColor', 'w', 'LineWidth', 1.5);
end
xlim(ax, xl); ylim(ax, yl);
set(ax, 'FontSize', fs, 'Box', 'off', 'YGrid', 'on', 'GridColor', [0.85 0.85 0.85], 'GridAlpha', 1, ...
    'XColor', tinta, 'YColor', tinta);
set(ax, 'XTickLabel', arrayfun(@(v) coma(v, '%.2f'), get(ax, 'XTick'), 'UniformOutput', false));
set(ax, 'YTickLabel', arrayfun(@(v) coma(v, '%.2f'), get(ax, 'YTick'), 'UniformOutput', false));
xlabel(ax, '\phi (cumplimiento de los contratos)');
ylabel(ax, 'Financiamiento externo / PIB (modelo)');
print(h, archivo, '-dpng', '-r150');
close(h);
end
