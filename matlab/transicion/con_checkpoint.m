function op = con_checkpoint(op, salida, gamma, T, phi_ini, phi_fin, retomar)
% CON_CHECKPOINT  Agrega a las opciones de transicion.m el archivo donde se
% guarda el camino de precios en cada iteracion y, si retomar = true y el
% archivo existe, arranca desde ese camino (lo usa correr_transicion.m).
nombre = sprintf('checkpoint_gamma%.4f_T%d_phi%.3f_a_%.3f.mat', gamma, T, phi_ini, phi_fin);
op.checkpoint = fullfile(salida, nombre);
if retomar && exist(op.checkpoint, 'file')
    c = load(op.checkpoint);
    if size(c.Xg, 1) == T
        op.X0 = c.Xg;
        fprintf('    retomando desde %s (iteracion %d, error %.1e)\n', nombre, c.it, c.err);
    end
end
end
