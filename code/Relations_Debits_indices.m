clearvars; clc; close all;
%% 1. IMPORTATION ET NETTOYAGE
filename = 'indices_hydrologiques_indices_climatiques.xlsx';
data = readtable(filename);

% Noms des colonnes
noms_debits  = data.Properties.VariableNames(2:4);
noms_indices = data.Properties.VariableNames(5:end);

% Conversion forcée en numérique
for i = 1:width(data)
    col = data{:, i};
    if iscell(col)
        col_str = strrep(col, ',', '.');
        col_num = str2double(col_str);
        data.(data.Properties.VariableNames{i}) = col_num;
    end
end

% Extraction après nettoyage
annees  = data{:, 1};
debits  = data{:, 2:4};
indices = data{:, 5:end};

% Vérification
fprintf('Dimensions débits  : %d x %d\n', size(debits));
fprintf('Dimensions indices : %d x %d\n', size(indices));
fprintf('NaN dans débits    : %d\n', sum(sum(isnan(debits))));
fprintf('NaN dans indices   : %d\n', sum(sum(isnan(indices))));

%% 2. CALCUL DE LA CORRÉLATION DE SPEARMAN
[R_spearman, P_spearman] = corr(indices, debits, 'Type', 'Spearman', 'Rows', 'complete');

%% 3. AFFICHAGE DES RÉSULTATS SIGNIFICATIFS (Spearman)
fprintf('  INDICES SIGNIFICATIFS (Spearman, p < 0.05)\n');
for j = 1:length(noms_debits)
    fprintf('\nPour %s :\n', noms_debits{j});
    signif_idx = find(P_spearman(:, j) < 0.05);

    if isempty(signif_idx)
        fprintf('  Aucun indice significatif.\n');
    else
        for i = 1:length(signif_idx)
            row = signif_idx(i);
            fprintf('  %-12s : rs = %+.3f  (p = %.4f)\n', ...
                noms_indices{row}, R_spearman(row, j), P_spearman(row, j));
        end
    end
end

%% 4. COLORMAP ROUGE-BLANC-BLEU
n_colors = 256;
half     = n_colors / 2;
r_ch = [ones(1, half),          linspace(1, 0.2, half)];
g_ch = [linspace(0.2, 1, half), linspace(1, 0.2, half)];
b_ch = [linspace(0.2, 1, half), ones(1, half)];
cmap_rwb = [r_ch', g_ch', b_ch'];
outDir      = 'Figures_Spearman';
if ~exist(outDir, 'dir'), mkdir(outDir); end
dpi_journal = 600;

%% 5. TRACÉ DE LA HEATMAP 
plot_heatmap(R_spearman, P_spearman, noms_indices, noms_debits, '', cmap_rwb);

fig_hm = gcf;
hm_w_cm = 9.0;  
hm_h_cm = 12.5; 

set(fig_hm, 'Color', 'w', 'Units', 'centimeters', ...
            'Position', [2 2 hm_w_cm hm_h_cm], ...
            'PaperUnits', 'centimeters', ...
            'PaperSize', [hm_w_cm hm_h_cm], ...
            'PaperPosition', [0 0 hm_w_cm hm_h_cm]);
ax_hm = gca;
ax_hm.FontName = 'Arial';
ax_hm.FontSize = 7;

txt_hm = findall(ax_hm, 'Type', 'Text');
for k = 1:numel(txt_hm)
    txt_hm(k).FontName = 'Arial';
    txt_hm(k).FontSize = 6.5;
end

hCB = findobj(fig_hm, 'Type', 'colorbar');
if ~isempty(hCB)
    hCB.Label.String   = 'Correlation coefficient';
    hCB.Label.FontName = 'Arial';
    hCB.Label.FontSize = 7.5;
    hCB.FontName       = 'Arial';
    hCB.FontSize       = 6.5;
end

base_hm = fullfile(outDir, 'Heatmap_Spearman');
print(fig_hm, [base_hm '.tif'], '-dtiff', '-noui', sprintf('-r%d', dpi_journal));
print(fig_hm, [base_hm '.pdf'], '-dpdf', '-painters');
print(fig_hm, [base_hm '.png'], '-dpng', '-noui', sprintf('-r%d', dpi_journal));
%% 6. SAUVEGARDE EXCEL (coefficients ET p-values Spearman)
T_spearman_R = array2table(R_spearman, 'VariableNames', noms_debits, 'RowNames', noms_indices);
T_spearman_P = array2table(P_spearman, 'VariableNames', noms_debits, 'RowNames', noms_indices);

writetable(T_spearman_R, fullfile(outDir, 'Resultats_Spearman_R.xlsx'), 'WriteRowNames', true);
writetable(T_spearman_P, fullfile(outDir, 'Resultats_Spearman_P.xlsx'), 'WriteRowNames', true);

fprintf('\nAnalyse terminée . Fichiers sauvegardés dans : %s\n', outDir);
