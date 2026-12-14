function grafico_descomposicion(DC, salida)
% GRAFICO_DESCOMPOSICION  Dos graficos (lo usa correr_descomposicion.m):
%   descomposicion_caminos.png  para el primer gamma: PTF observada, con el
%                               capital reasignado y con capital y talento
%                               reasignados, relativas al estado anterior al shock;
%   descomposicion_partes.png   parte de la brecha de PTF que explica la mala
%                               seleccion de quien opera, para cada gamma.
fs = 15; lw = 2.2;
colores = [0.165 0.478 0.690; 0.769 0.341 0.165; 0.35 0.35 0.35];
tit = {'Servicios', 'Industria'}; sec = {'S', 'M'};

d = DC(1);
h = figure('Visible', 'off', 'Position', [100 100 900 400]);
for s = 1:2
    subplot(1, 2, s); hold on
    x0 = d.ini.(['TFP_' sec{s}]);
    t = [-5; 0; d.anio];
    l1 = plot(t, [1; 1; d.(sec{s}).TFP/x0], '-', 'Color', colores(1, :), 'LineWidth', lw);
    l2 = plot(t, [1; 1; d.(sec{s}).cap/x0], '--', 'Color', colores(2, :), 'LineWidth', lw);
    l3 = plot(t, [1; 1; d.(sec{s}).tal/x0], ':', 'Color', colores(3, :), 'LineWidth', lw);
    xlim([-5 60]);
    xlabel('Años desde el shock'); ylabel('PTF (antes del shock = 1)');
    title(sprintf('%s, \\gamma = %.3f', tit{s}, d.gamma), 'FontSize', fs + 2);
    if s == 1
        lg = legend([l1 l2 l3], 'Observada', 'Capital reasignado', 'Capital y talento reasignados', 'Location', 'southeast');
        legend boxoff; set(lg, 'FontSize', fs - 2);
    end
    set(gca, 'FontSize', fs);
end
print(h, fullfile(salida, 'descomposicion_caminos.png'), '-dpng', '-r150');
close(h);

h = figure('Visible', 'off', 'Position', [100 100 900 400]);
for s = 1:2
    subplot(1, 2, s); hold on
    lin = zeros(1, numel(DC));
    for i = 1:numel(DC)
        d = DC(i);
        x0 = d.ini.(['TFP_' sec{s}]);
        b = x0 - d.(sec{s}).TFP;
        parte = (d.(sec{s}).tal - d.(sec{s}).cap) ./ b;
        lin(i) = plot(d.anio, 100*parte, '-', 'Color', colores(1 + mod(i-1, 3), :), 'LineWidth', lw);
    end
    xlim([0 60]); ylim([0 100]);
    xlabel('Años desde el shock'); ylabel('Mala selección (% de la brecha)');
    title(tit{s}, 'FontSize', fs + 2);
    donde = {'northeast', 'southeast'};
    lg = legend(lin, arrayfun(@(r) sprintf('\\gamma = %.3f', r.gamma), DC, 'UniformOutput', false), 'Location', donde{s});
    legend boxoff; set(lg, 'FontSize', fs - 1);
    set(gca, 'FontSize', fs);
end
print(h, fullfile(salida, 'descomposicion_partes.png'), '-dpng', '-r150');
close(h);
end
