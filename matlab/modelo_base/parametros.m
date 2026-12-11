function prm = parametros()
% PARAMETROS  Parametros del modelo de Buera, Kaboski y Shin (2011, AER),
% calibrado a EE.UU. con credito perfecto (ver README del repositorio).
%
% Del AER: sigma, epsilon = 1 (Cobb-Douglas), delta, alpha + theta,
% participacion del capital y eta. El resto se recalibra a los objetivos de la
% Tabla 2 con esta discretizacion (calibracion.m lo reproduce).

prm.sigma       = 1.5;       % aversion al riesgo
prm.psi         = 0.9188169331393015;  % peso de servicios en el consumo
prm.delta       = 0.06;      % depreciacion
prm.alpha_theta = 0.79;      % alpha + theta
prm.cap_share   = 0.30;      % alpha / (1/eta + alpha + theta)
prm.eta         = 4.84;      % cola de la Pareto
prm.kappa_S     = 0;         % costo fijo en servicios
prm.kappa_M     = 6.4696155304458065;  % costo fijo en manufacturas
prm.gamma       = 0.8952427665804356;  % persistencia del talento
prm.beta        = 0.9212728958308465;  % factor de descuento
prm.phi         = 1;         % 1 = credito perfecto

% Discretizacion
prm.Nz      = 35;            % nodos de talento por sector
prm.s_tail  = 8.00545869987688e-05;    % Pr(z > z_max): truncamiento de la Pareto
prm.Na      = 250;           % nodos de riqueza
prm.a_max   = 20000;         % riqueza maxima
prm.a_scale = 0.5;           % escala de la grilla casi logaritmica
prm.xi      = 0.05;          % escala del shock logit de la ocupacion (en salarios)

prm = completar_parametros(prm);
end
