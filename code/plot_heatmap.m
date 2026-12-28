function plot_heatmap(R_mat, P_mat, noms_indices, noms_debits, titre, cmap_rwb)
    n_ind = length(noms_indices);
    n_deb = length(noms_debits);

    figure('Color', 'w', 'Position', [100 100 500 700]);
    imagesc(R_mat, [-1 1]);
    colormap(cmap_rwb);
    cb = colorbar;
    cb.Label.String = 'Coefficient de corrélation';

    for i = 1:n_ind
        for j = 1:n_deb
            val = R_mat(i, j);
            p   = P_mat(i, j);

            if abs(val) > 0.5
                tcol = 'white';
            else
                tcol = 'black';
            end

            if p < 0.05
                txt = sprintf('%.2f*', val);
            else
                txt = sprintf('%.2f', val);
            end

            text(j, i, txt, ...
                'HorizontalAlignment', 'center', ...
                'VerticalAlignment',   'middle', ...
                'FontSize', 9, ...
                'FontWeight', 'bold', ...
                'Color', tcol);

            if p < 0.05
                rectangle('Position', [j-0.5, i-0.5, 1, 1], ...
                           'EdgeColor', 'black', ...
                           'LineWidth', 2);
            end
        end
    end

    % Compatible R2016a : rotation manuelle des labels X
    ax = gca;
    set(ax, 'XTick', 1:n_deb, ...
            'YTick', 1:n_ind, ...
            'YTickLabel', noms_indices, ...
            'FontSize', 10, ...
            'TickLength', [0 0]);

    % Labels X avec rotation (remplacement de xtickangle)
    set(ax, 'XTickLabel', []);
    for j = 1:n_deb
        text(j, n_ind + 0.7, noms_debits{j}, ...
            'HorizontalAlignment', 'right', ...
            'Rotation', 30, ...
            'FontSize', 10);
    end

    title(titre, 'FontSize', 12, 'FontWeight', 'bold');
    grid off;
end
