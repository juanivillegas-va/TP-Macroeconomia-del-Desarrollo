function grafico_punto1(R, archivo)
% GRAFICO_PUNTO1  Perdida de PTF y de producto por sector segun la persistencia.
% (archivo en UTF-8: MATLAB R2020a o posterior, u Octave)
h = figure('Visible', 'off', 'Position', [100 100 1000 420]);
azul = [0.165 0.478 0.690]; rojo = [0.769 0.341 0.165];
xl = 'Años que dura una idea, 1/(1-\gamma)';
marcas = [4 5 7 10 20 33 50 100];
marcas = marcas(marcas >= min(R.anios)*0.9 & marcas <= max(R.anios)*1.1);
etiquetas = arrayfun(@(v) sprintf('%d', v), marcas, 'UniformOutput', false);
subplot(1, 2, 1);
semilogx(R.anios, 100*R.perdida_PTF_S, 'o-', 'Color', azul, 'LineWidth', 1.5); hold on
semilogx(R.anios, 100*R.perdida_PTF_M, 's-', 'Color', rojo, 'LineWidth', 1.5);
plot([min(R.anios)*0.95 max(R.anios)*1.05], [10 10], '--', 'Color', [0.5 0.5 0.5]);
set(gca, 'XTick', marcas, 'XTickLabel', etiquetas); xlim([min(R.anios)*0.95 max(R.anios)*1.05]);
ylim([0 max(100*R.perdida_PTF_M)*1.1]);
xlabel(xl); ylabel('Pérdida de PTF del sector (%)');
title('PTF: \phi bajo contra crédito perfecto');
legend('Servicios', 'Industria', 'Location', 'northeast'); legend boxoff
subplot(1, 2, 2);
semilogx(R.anios, 100*R.perdida_Y_S, 'o-', 'Color', azul, 'LineWidth', 1.5); hold on
semilogx(R.anios, 100*R.perdida_Y_M, 's-', 'Color', rojo, 'LineWidth', 1.5);
set(gca, 'XTick', marcas, 'XTickLabel', etiquetas); xlim([min(R.anios)*0.95 max(R.anios)*1.05]);
ylim([0 max(100*R.perdida_Y_M)*1.1]);
xlabel(xl); ylabel('Pérdida de producto del sector (%)');
title('Producto por sector'); legend('Servicios', 'Industria'); legend boxoff
print(h, archivo, '-dpng', '-r150');
close(h);
end
