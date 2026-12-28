clearvars; clc; close all;

% 1. IMPORTATION
data_std = readtable('Base_Standardisee_Ondelettes1.xlsx');
t        = data_std.Annee;

% 2. MONTE CARLO
global MCRand
MCRand = 1000;

% 3. DOSSIER DE SORTIE
outDir = 'Figures_XWT_WTC';
if ~exist(outDir, 'dir'), mkdir(outDir); end

% 4. COUPLES
couples = { ...
    'Rx5day',  'Q95'; ...
    'Rx1day',  'Q95'; ...
    'PRCPTOT', 'Q95'; ...
    'PRCPTOT', 'Q50'; ...
    'CDD',     'Q50'; ...
    'TR',      'Q5';  ...
    'TR',      'Q50'; ...
    'CSDI',    'Q5';  ...
    'CSDI',    'Q50'  ...
};

fig_ref = figure('Visible', 'off');
xwt([t, data_std.(couples{1,1})], [t, data_std.(couples{1,2})]);
cmap_ref = colormap(gca);
close(fig_ref);
fig_width_cm  = 19.0; 
fig_height_cm = 18.0;  
dpi_journal   = 600;   

%  FIGURE 1 : XWT 
fig_xwt = figure('Color', 'w', 'Units', 'centimeters', ...
                 'Position', [2 2 fig_width_cm fig_height_cm], ...
                 'PaperUnits', 'centimeters', ...
                 'PaperSize', [fig_width_cm fig_height_cm], ...
                 'PaperPosition', [0 0 fig_width_cm fig_height_cm]);

for i = 1:size(couples, 1)

    clim_var  = couples{i, 1};
    hydro_var = couples{i, 2};
    X = [t, data_std.(clim_var)];
    Y = [t, data_std.(hydro_var)];

    fprintf('[XWT %d/%d] %s vs %s ...\n', i, size(couples,1), clim_var, hydro_var);

    subplot(3, 3, i);

    try
        xwt(X, Y);

        ax_cur = gca;
        colormap(ax_cur, cmap_ref);
        set(ax_cur, 'YDir', 'reverse');
        clim_cur    = caxis(ax_cur);
        cb          = colorbar(ax_cur);
        cb.FontSize = 6.5;
        all_ticks   = [-3 -2 -1 0 1 2 3];
        all_labels  = {'1/8','1/4','1/2','1','2','4','8'};
        in_range    = all_ticks >= clim_cur(1) & all_ticks <= clim_cur(2);
        if any(in_range)
            cb.Ticks      = all_ticks(in_range);
            cb.TickLabels = all_labels(in_range);
        end
        q = findall(ax_cur, 'Type', 'Quiver');
        for k = 1:numel(q)
            q(k).AutoScaleFactor = 0.25;
            q(k).LineWidth       = 0.4;
            q(k).MaxHeadSize     = 0.3;
            q(k).Color           = [0 0 0];
        end
        title(ax_cur, ['XWT : ' clim_var ' - ' hydro_var], ...
              'FontSize', 8, 'FontWeight', 'bold', 'Interpreter', 'none', 'FontName', 'Arial');
        xlabel(ax_cur, 'Year',           'FontSize', 7, 'FontName', 'Arial');
        ylabel(ax_cur, 'Period (Years)', 'FontSize', 7, 'FontName', 'Arial');
        ax_cur.FontSize = 6.5;
        ax_cur.FontName = 'Arial';

    catch ME
        fprintf('   XWT ERREUR : %s\n', ME.message);
    end

end
fname_xwt_tif = fullfile(outDir, 'SUBPLOT_XWT_3x3.tif');
fname_xwt_pdf = fullfile(outDir, 'SUBPLOT_XWT_3x3.pdf');
fname_xwt_png = fullfile(outDir, 'SUBPLOT_XWT_3x3.png');

print(fig_xwt, fname_xwt_tif, '-dtiff', '-noui', sprintf('-r%d', dpi_journal));
print(fig_xwt, fname_xwt_pdf, '-dpdf', '-painters');
print(fig_xwt, fname_xwt_png, '-dpng', '-noui', sprintf('-r%d', dpi_journal));
close(fig_xwt);
fprintf('\nSubplot XWT sauvegardé (TIF, PDF, PNG) dans : %s\n', outDir);

%  FIGURE 2 : WTC 
fig_wtc = figure('Color', 'w', 'Units', 'centimeters', ...
                 'Position', [2 2 fig_width_cm fig_height_cm], ...
                 'PaperUnits', 'centimeters', ...
                 'PaperSize', [fig_width_cm fig_height_cm], ...
                 'PaperPosition', [0 0 fig_width_cm fig_height_cm]);

for i = 1:size(couples, 1)

    clim_var  = couples{i, 1};
    hydro_var = couples{i, 2};
    X = [t, data_std.(clim_var)];
    Y = [t, data_std.(hydro_var)];

    fprintf('[WTC %d/%d] %s vs %s ...\n', i, size(couples,1), clim_var, hydro_var);

    subplot(3, 3, i);

    try
        wtc(X, Y);

        ax_cur = gca;
        colormap(ax_cur, cmap_ref);
        caxis(ax_cur, [0 1]);
        set(ax_cur, 'YDir', 'reverse');
        q = findall(ax_cur, 'Type', 'Quiver');
        for k = 1:numel(q)
            q(k).AutoScaleFactor = 0.25;
            q(k).LineWidth       = 0.4;
            q(k).MaxHeadSize     = 0.3;
            q(k).Color           = [0 0 0];
        end

        cb          = colorbar(ax_cur);
        cb.FontSize = 6.5;

        title(ax_cur, ['WTC : ' clim_var ' - ' hydro_var], ...
              'FontSize', 8, 'FontWeight', 'bold', 'Interpreter', 'none', 'FontName', 'Arial');
        xlabel(ax_cur, 'Year',           'FontSize', 7, 'FontName', 'Arial');
        ylabel(ax_cur, 'Period (Years)', 'FontSize', 7, 'FontName', 'Arial');
        ax_cur.FontSize = 6.5;
        ax_cur.FontName = 'Arial';

    catch ME
        fprintf('   WTC ERREUR : %s\n', ME.message);
    end

end

fname_wtc_tif = fullfile(outDir, 'SUBPLOT_WTC_3x3.tif');
fname_wtc_pdf = fullfile(outDir, 'SUBPLOT_WTC_3x3.pdf');
fname_wtc_png = fullfile(outDir, 'SUBPLOT_WTC_3x3.png');

print(fig_wtc, fname_wtc_tif, '-dtiff', '-noui', sprintf('-r%d', dpi_journal));
print(fig_wtc, fname_wtc_pdf, '-dpdf', '-painters');
print(fig_wtc, fname_wtc_png, '-dpng', '-noui', sprintf('-r%d', dpi_journal));
close(fig_wtc);
fprintf('Subplot WTC sauvegardé (TIF, PDF, PNG) dans : %s\n', outDir);

fprintf('\nTerminé -> %s\n', outDir);
