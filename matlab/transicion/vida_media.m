function t12 = vida_media(x, x0, xinf)
% VIDA_MEDIA  Anios que tarda x en hacer la mitad del camino entre x0 (estado
% estacionario inicial) y xinf (final), como en Moll (2014). x(1) es el anio 0,
% el del shock. Interpola linealmente entre anios; NaN si no llega.
x = x(:);
d = (x - x0) / (xinf - x0);
i = find(d >= 0.5, 1);
if isempty(i), t12 = NaN; return; end
if i == 1, t12 = 0; return; end
t12 = (i - 2) + (0.5 - d(i-1)) / (d(i) - d(i-1));
end
