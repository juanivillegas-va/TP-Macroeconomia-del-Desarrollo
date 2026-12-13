function grafico_punto2(res, salida)
% GRAFICO_PUNTO2  Caminos de la PTF por sector, relativos al estado estacionario
% anterior al shock (1 = antes del shock; linea punteada = nivel final), y
% mitad del camino contra la persistencia.
colores = [0.165 0.478 0.690; 0.769 0.341 0.165; 0.35 0.35 0.35];
h = figure('Visible', 'off', 'Position', [100 100 1000 420]);
for s = 1:2
    subplot(1, 2, s); hold on
    lin = zeros(1, numel(res));
    for i = 1:numel(res)
        S = res(i).S;
        if s == 1, x = S.TFP_S; x0 = S.ini.TFP_S; x1 = S.fin.TFP_S; tit = 'Servicios';
        else,      x = S.TFP_M; x0 = S.ini.TFP_M; x1 = S.fin.TFP_M; tit = 'Industria'; end
        c = colores(1 + mod(i-1, 3), :);
        lin(i) = plot([-5; 0; S.anio], [1; 1; x/x0], '-', 'Color', c, 'LineWidth', 1.5);
        plot([-5 60], [x1 x1]/x0, ':', 'Color', c);
    end
    xlim([-5 60]);
    xlabel('Años desde el shock'); ylabel('PTF del sector (antes del shock = 1)');
    title(tit);
    legend(lin, arrayfun(@(r) sprintf('\\gamma = %.3f', r.gamma), res, 'UniformOutput', false), 'Location', 'northeast');
    legend boxoff
end
print(h, fullfile(salida, 'punto2_caminos.png'), '-dpng', '-r150');
close(h);

h = figure('Visible', 'off', 'Position', [100 100 560 420]);
anios = 1./(1 - [res.gamma]);
plot(anios, [res.t12_M], 's-', 'Color', colores(2, :), 'LineWidth', 1.5); hold on
plot(anios, [res.t12_S_imp], 'o--', 'Color', colores(1, :), 'LineWidth', 1.5);
plot(anios, [res.t12_M_imp], 's--', 'Color', colores(2, :), 'LineWidth', 1.5);
xlabel('Años que dura una idea, 1/(1-\gamma)'); ylabel('Años hasta la mitad del ajuste de la PTF');
legend('Industria', 'Servicios, desde el impacto', 'Industria, desde el impacto', 'Location', 'northwest'); legend boxoff
print(h, fullfile(salida, 'punto2_vida_media.png'), '-dpng', '-r150');
close(h);
end
