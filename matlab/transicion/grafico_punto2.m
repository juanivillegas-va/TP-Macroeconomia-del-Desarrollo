function grafico_punto2(res, salida)
% GRAFICO_PUNTO2  Tres graficos:
%   punto2_caminos.png     PTF de cada sector relativa al estado anterior al
%                          shock (1 = antes del shock; punteada = nivel final);
%   punto2_ajuste.png      fraccion del ajuste recorrida desde el impacto
%                          (0 = anio del shock, 1 = nivel final): muestra solo
%                          la velocidad, sin el nivel;
%   punto2_vida_media.png  mitad del camino contra la persistencia.
colores = [0.165 0.478 0.690; 0.769 0.341 0.165; 0.35 0.35 0.35];
fs = 15;   % tamanio de letra
lw = 2.2;  % grosor de las lineas
h = figure('Visible', 'off', 'Position', [100 100 900 400]);
for s = 1:2
    subplot(1, 2, s); hold on
    lin = zeros(1, numel(res));
    for i = 1:numel(res)
        S = res(i).S;
        if s == 1, x = S.TFP_S; x0 = S.ini.TFP_S; x1 = S.fin.TFP_S; tit = 'Servicios';
        else,      x = S.TFP_M; x0 = S.ini.TFP_M; x1 = S.fin.TFP_M; tit = 'Industria'; end
        c = colores(1 + mod(i-1, 3), :);
        lin(i) = plot([-5; 0; S.anio], [1; 1; x/x0], '-', 'Color', c, 'LineWidth', lw);
        plot([-5 60], [x1 x1]/x0, ':', 'Color', c);
    end
    xlim([-5 60]);
    xlabel('Años desde el shock'); ylabel('PTF (antes del shock = 1)');
    title(tit, 'FontSize', fs + 2);
    lg = legend(lin, arrayfun(@(r) sprintf('\\gamma = %.3f', r.gamma), res, 'UniformOutput', false), 'Location', 'northeast');
    legend boxoff
    set(lg, 'FontSize', fs - 1);
    set(gca, 'FontSize', fs);
end
print(h, fullfile(salida, 'punto2_caminos.png'), '-dpng', '-r150');
close(h);

h = figure('Visible', 'off', 'Position', [100 100 900 400]);
for s = 1:2
    subplot(1, 2, s); hold on
    lin = zeros(1, numel(res));
    for i = 1:numel(res)
        S = res(i).S;
        if s == 1, x = S.TFP_S; x1 = S.fin.TFP_S; tit = 'Servicios';
        else,      x = S.TFP_M; x1 = S.fin.TFP_M; tit = 'Industria'; end
        c = colores(1 + mod(i-1, 3), :);
        lin(i) = plot(S.anio, (x - x(1))/(x1 - x(1)), '-', 'Color', c, 'LineWidth', lw);
    end
    plot([0 60], [0.5 0.5], ':', 'Color', [0.5 0.5 0.5]);
    plot([0 60], [1 1], ':', 'Color', [0.5 0.5 0.5]);
    xlim([0 60]); ylim([0 1.05]);
    xlabel('Años desde el shock'); ylabel('Fracción del ajuste');
    title(tit, 'FontSize', fs + 2);
    lg = legend(lin, arrayfun(@(r) sprintf('\\gamma = %.3f', r.gamma), res, 'UniformOutput', false), 'Location', 'southeast');
    legend boxoff
    set(lg, 'FontSize', fs - 1);
    set(gca, 'FontSize', fs);
end
print(h, fullfile(salida, 'punto2_ajuste.png'), '-dpng', '-r150');
close(h);

h = figure('Visible', 'off', 'Position', [100 100 560 420]);
anios = 1./(1 - [res.gamma]);
plot(anios, [res.t12_M], 's-', 'Color', colores(2, :), 'LineWidth', lw); hold on
plot(anios, [res.t12_S_imp], 'o--', 'Color', colores(1, :), 'LineWidth', lw);
plot(anios, [res.t12_M_imp], 's--', 'Color', colores(2, :), 'LineWidth', lw);
xlabel('Años que dura una idea'); ylabel('Años hasta la mitad del ajuste');
lg = legend('Industria', 'Servicios, desde el impacto', 'Industria, desde el impacto', 'Location', 'northwest'); legend boxoff
set(lg, 'FontSize', fs - 1);
set(gca, 'FontSize', fs);
print(h, fullfile(salida, 'punto2_vida_media.png'), '-dpng', '-r150');
close(h);
end
