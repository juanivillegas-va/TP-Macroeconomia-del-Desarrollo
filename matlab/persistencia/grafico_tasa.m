function grafico_tasa(R, salida, P)
% GRAFICO_TASA  punto1_tasa.png: tasa de interes de equilibrio.
%   Izquierda: segun cuanto dura una idea, con credito perfecto y con credito
%   malo (R de punto1.m). Derecha (si se pasa P): segun phi, con la persistencia
%   calibrada (P.phi, P.r, de barrido_phi.m). La linea punteada marca -delta:
%   ahi el alquiler del capital (r + delta) es cero.
%   Mismo estilo que grafico_punto1.m. (archivo en UTF-8)
gris_osc = [0.35 0.35 0.35];
gris = [0.5 0.5 0.5];
fs = 15; lw = 2.2;
delta = 0.06;
x = R.anios;
marcas = [4 5 7 10 20 33 50 100];
marcas = marcas(marcas >= min(x)*0.9 & marcas <= max(x)*1.1);
etiquetas = arrayfun(@(v) sprintf('%d', v), marcas, 'UniformOutput', false);
xr = [min(x)*0.92 max(x)*1.08];
yr = [-100*delta - 2.5, 9.5];

dos = nargin > 2 && ~isempty(P);
if dos
    posiciones = [0.08 0.17 0.38 0.72; 0.585 0.17 0.38 0.72];
else
    posiciones = [0.10 0.17 0.85 0.72];
end
h = figure('Visible', 'off', 'Position', [100 100 900 400]);

axes('Position', posiciones(1, :));
semilogx(x, 100*R.r_perfecto, 'o-', 'Color', gris_osc, 'LineWidth', lw, 'MarkerFaceColor', gris_osc); hold on
semilogx(x, 100*R.r_bajo, 's--', 'Color', gris_osc, 'LineWidth', lw, 'MarkerSize', 8);
plot(xr, [0 0], '-', 'Color', [0.8 0.8 0.8], 'LineWidth', 1);
plot(xr, -100*delta*[1 1], ':', 'Color', gris, 'LineWidth', 1.5);
text(xr(2)/1.06, -100*delta + 0.6, '-\delta', 'FontSize', fs - 1, 'Color', gris, 'HorizontalAlignment', 'right');
if isfield(R, 'calibracion')
    a_cal = 1/(1 - R.calibracion.gamma);
    plot([a_cal a_cal], yr, ':', 'Color', gris, 'LineWidth', 1.5);
end
set(gca, 'XTick', marcas, 'XTickLabel', etiquetas, 'FontSize', fs);
xlim(xr); ylim(yr);
xlabel('Años que dura una idea'); ylabel('%');
title('Según la persistencia', 'FontSize', fs + 2);
% etiquetas sobre las lineas en vez de leyenda
text(x(1), 100*R.r_perfecto(1) + 1.4, 'Crédito perfecto (\phi = 1)', 'FontSize', fs - 1, 'Color', gris_osc);
text(x(1), 100*R.r_bajo(1) + 1.4, ['Crédito restringido (\phi = ' strrep(sprintf('%.2f', R.phi_bajo), '.', ',') ')'], ...
    'FontSize', fs - 1, 'Color', gris_osc);

if dos
    axes('Position', posiciones(2, :));
    [ph, o] = sort(P.phi(:)); rr = 100*P.r(o);
    semilogx(ph, rr, 'o', 'Color', gris_osc, 'LineWidth', lw, 'MarkerFaceColor', gris_osc); hold on
    for i = 1:numel(ph) - 1     % une solo puntos cercanos: no dibuja una recta donde faltan valores de phi
        if ph(i + 1)/ph(i) <= 3
            semilogx(ph(i:i+1), rr(i:i+1), '-', 'Color', gris_osc, 'LineWidth', lw);
        end
    end
    j = find(abs(ph - R.phi_bajo) < 1e-9);    % el credito restringido del panel izquierdo
    if ~isempty(j), semilogx(ph(j), rr(j), 's', 'Color', gris_osc, 'LineWidth', 1.8, 'MarkerSize', 12); end
    pr = [min(ph)/1.4 1.4];
    plot(pr, [0 0], '-', 'Color', [0.8 0.8 0.8], 'LineWidth', 1);
    plot(pr, -100*delta*[1 1], ':', 'Color', gris, 'LineWidth', 1.5);
    text(pr(2)/1.1, -100*delta + 0.6, '-\delta', 'FontSize', fs - 1, 'Color', gris, 'HorizontalAlignment', 'right');
    mp = [0.005 0.01 0.02 0.05 0.1 0.2 0.5 1];
    mp = mp(mp >= min(ph)*0.9);
    et = arrayfun(@(v) strrep(sprintf('%g', v), '.', ','), mp, 'UniformOutput', false);
    set(gca, 'XTick', mp, 'XTickLabel', et, 'FontSize', fs);
    xlim(pr); ylim(yr);
    xlabel('\phi (desarrollo financiero)'); ylabel('%');
    title('Según el crédito', 'FontSize', fs + 2);
end
print(h, fullfile(salida, 'punto1_tasa.png'), '-dpng', '-r150');
close(h);
end
