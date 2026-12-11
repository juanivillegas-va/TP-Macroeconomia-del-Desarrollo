function [pW, pS, pM, inc] = ocupacion(w, xi, PIS, FS, PIM, FM)
% OCUPACION  Eleccion de ocupacion con un shock logit chico (escala xi*w).
%   Entradas Na x Nz por sector. Salidas Na x Nz^2, columna = iS + (iM-1)*Nz:
%   probabilidades de ser trabajador, empresario S o M, e ingreso esperado del periodo.
[Na, Nz] = size(PIS);
s = xi * w;
IS = reshape(PIS, Na, Nz, 1);  IM = reshape(PIM, Na, 1, Nz);
fS = reshape(FS, Na, Nz, 1);   fM = reshape(FM, Na, 1, Nz);
ISe = IS; ISe(~fS) = -Inf;
IMe = IM; IMe(~fM) = -Inf;
m = bsxfun(@max, max(w, ISe), IMe);     % Na x Nz x Nz
eW = exp((w - m)/s);
eS = exp(bsxfun(@minus, ISe, m)/s);
eM = exp(bsxfun(@minus, IMe, m)/s);
tot = eW + eS + eM;
ISz = IS; ISz(~fS) = 0;
IMz = IM; IMz(~fM) = 0;
inc = (eW*w + bsxfun(@times, eS, ISz) + bsxfun(@times, eM, IMz)) ./ tot;
pW = reshape(eW./tot, Na, Nz*Nz);
pS = reshape(eS./tot, Na, Nz*Nz);
pM = reshape(eM./tot, Na, Nz*Nz);
inc = reshape(inc, Na, Nz*Nz);
end
