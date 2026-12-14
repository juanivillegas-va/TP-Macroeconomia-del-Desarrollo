function grafico_punto1(R, salida, Q)
% GRAFICO_PUNTO1  punto1_perdidas.png: perdida de PTF (izquierda) y de producto
% (derecha) de cada sector con credito malo contra credito perfecto, segun
% cuanto dura una idea. La linea punteada horizontal marca el 10% y la
% vertical, la persistencia calibrada. Mismo estilo que grafico_punto2.m
% (azul = servicios, naranja = industria). Si se pasa Q (de robustez.m), agrega
% en el panel de PTF la perdida con beta recalibrado (marcadores vacios).
% (archivo en UTF-8: MATLAB R2020a o posterior, u Octave)
colores = [0.165 0.478 0.690; 0.769 0.341 0.165; 0.35 0.35 0.35];
fs = 15;   % tamanio de letra
lw = 2.2;  % grosor de las lineas
gris = [0.5 0.5 0.5];
x = R.anios;
marcas = [4 5 7 10 20 33 50 100];
marcas = marcas(marcas >= min(x)*0.9 & marcas <= max(x)*1.1);
etiquetas = arrayfun(@(v) sprintf('%d', v), marcas, 'UniformOutput', false);
xr = [min(x)*0.92 max(x)*1.08];
a_cal = [];
if isfield(R, 'calibracion'), a_cal = 1/(1 - R.calibracion.gamma); end
yS = {100*R.perdida_PTF_S, 100*R.perdida_Y_S};
yM = {100*R.perdida_PTF_M, 100*R.perdida_Y_M};
titulos = {'Pérdida de PTF', 'Pérdida de producto'};

posiciones = [0.08 0.17 0.38 0.72; 0.585 0.17 0.38 0.72];   % margenes fijos: que no se corten titulos ni ejes
h = figure('Visible', 'off', 'Position', [100 100 900 400]);
for s = 1:2
    axes('Position', posiciones(s, :));
    l1 = semilogx(x, yS{s}, 'o-', 'Color', colores(1, :), 'LineWidth', lw, 'MarkerFaceColor', colores(1, :)); hold on
    l2 = semilogx(x, yM{s}, 's-', 'Color', colores(2, :), 'LineWidth', lw, 'MarkerFaceColor', colores(2, :));
    ytop = max(yM{s})*1.35;   % lugar arriba para la leyenda
    if s == 1 && nargin > 2 && ~isempty(Q), ytop = max(yM{s})*1.9; end
    if s == 1, plot(xr, [10 10], ':', 'Color', gris, 'LineWidth', 1.5); end
    if s == 1 && nargin > 2 && ~isempty(Q)
        xq = 1./(1 - [Q.gamma]);
        qS = arrayfun(@(q) 100*(1 - q.bajo.TFP_S/q.perfecto.TFP_S), Q);
        qM = arrayfun(@(q) 100*(1 - q.bajo.TFP_M/q.perfecto.TFP_M), Q);
        semilogx(xq, qS, 'o', 'Color', colores(1, :), 'LineWidth', 1.8, 'MarkerSize', 11);
        semilogx(xq, qM, 's', 'Color', colores(2, :), 'LineWidth', 1.8, 'MarkerSize', 11);
        l3 = semilogx(NaN, NaN, 'o', 'Color', colores(3, :), 'LineWidth', 1.8, 'MarkerSize', 11);   % solo para la leyenda
    end
    if ~isempty(a_cal), plot([a_cal a_cal], [0 ytop], ':', 'Color', gris, 'LineWidth', 1.5); end
    set(gca, 'XTick', marcas, 'XTickLabel', etiquetas, 'FontSize', fs);
    xlim(xr); ylim([0 ytop]);
    xlabel('Años que dura una idea'); ylabel('%');
    title(titulos{s}, 'FontSize', fs + 2);
    if s == 1 && nargin > 2 && ~isempty(Q)
        lg = legend([l1 l2 l3], 'Servicios', 'Industria', 'Recalibrado (\beta)', 'Location', 'northeast');
    else
        lg = legend([l1 l2], 'Servicios', 'Industria', 'Location', 'northeast');
    end
    legend boxoff
    set(lg, 'FontSize', fs - 1);
end
print(h, fullfile(salida, 'punto1_perdidas.png'), '-dpng', '-r150');
close(h);
end
