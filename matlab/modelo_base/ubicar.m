function [k, wt] = ubicar(a, ap)
% UBICAR  Para cada a' devuelve el tramo k de la grilla y el peso wt tales que
% a' = wt*a(k) + (1-wt)*a(k+1).
Na = numel(a);
[~, k] = histc(ap(:), a(:));
k(ap(:) >= a(end)) = Na - 1;
k = min(max(k, 1), Na - 1);
k = reshape(k, size(ap));
wt = (a(k+1) - ap) ./ (a(k+1) - a(k));
wt = min(max(wt, 0), 1);
end
