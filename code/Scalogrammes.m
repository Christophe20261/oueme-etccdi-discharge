clearvars; clc; close all;

%% 1. IMPORTATION
data_std = readtable('Base_Standardisee_Ondelettes1.xlsx');

for i = 1:width(data_std)
    col = data_std{:, i};
    if iscell(col)
        col_str = strrep(col, ',', '.');
        col_num = str2double(col_str);
        data_std.(data_std.Properties.VariableNames{i}) = col_num;
    end
end

t    = data_std.Annee;
vars = data_std.Properties.VariableNames(2:end);
N    = length(t);
dt   = 1;
dj   = 0.25;
s0   = 2 * dt;
j1   = 6 / dj;
pad  = 1;

ytick_vals = [2 4 8 16];
ytick_log  = log2(ytick_vals);
cmap_wave  = jet(256);

%% 2. PRÉ-CALCUL
results = struct();

for i = 1:length(vars)
    nom_var = vars{i};
    signal  = data_std{:, i+1};
    signal  = signal - mean(signal);

    [wave, period, scale, coi] = wavelet(signal, dt, pad, dj, s0, j1, 'MORLET', 6);
    power = (abs(wave)).^2;

    ac    = xcorr(signal, 1, 'coeff');
    alpha = ac(length(ac));
    alpha = max(0, min(alpha, 0.99));
    fprintf('Variable : %-12s | Alpha lag-1 = %.3f\n', nom_var, alpha);

    [signif, ~]     = wave_signif(signal, dt, scale, 0, alpha, 0.95, -1, 'MORLET');
    [signif_gws, ~] = wave_signif(signal, dt, scale, 1, alpha, 0.95,  N, 'MORLET');

    sig95 = (signif(:)) * ones(1, N);
    sig95 = power ./ sig95;

    idx_period      = find(period >= 2 & period <= 16);
    period_plot     = period(idx_period);
    power_plot      = power(idx_period, :);
    sig95_plot      = sig95(idx_period, :);
    gws_plot        = mean(power_plot, 2);
    signif_gws_plot = signif_gws(idx_period);

    coi_log = log2(min(coi(:), max(period_plot)));
    coi_log = max(coi_log, log2(min(period_plot)));
    coi_log = min(coi_log, log2(max(period_plot)));

    results(i).nom_var     = nom_var;
    results(i).period_plot = period_plot;
    results(i).power_plot  = power_plot;
    results(i).sig95_plot  = sig95_plot;
    results(i).gws_plot    = gws_plot(:);
    results(i).signif_gws  = signif_gws_plot(:);
    results(i).coi_log     = coi_log;
end
outDir = 'Figures_CWT_GWS';
if ~exist(outDir, 'dir'), mkdir(outDir); end

all_names   = {results.nom_var};
idx_Q5      = find(strcmp(all_names, 'Q5'));
idx_Q50     = find(strcmp(all_names, 'Q50'));
idx_Q95     = find(strcmp(all_names, 'Q95'));
idx_TR      = find(strcmp(all_names, 'TR'));
idx_CSDI    = find(strcmp(all_names, 'CSDI'));
idx_PRCPTOT = find(strcmp(all_names, 'PRCPTOT'));
idx_Rx1day  = find(strcmp(all_names, 'Rx1day'));
idx_Rx5day  = find(strcmp(all_names, 'Rx5day'));
idx_CDD     = find(strcmp(all_names, 'CDD'));

fig_width_cm = 19.0;
dpi_journal  = 600; % 

%% 3. FIGURE HYDROLOGIE 
groupe_hydro  = {idx_Q5, idx_Q50, idx_Q95};
lettres_hydro = {'a)', 'b)', 'c)'};
h_hydro_cm    = 16.5; 
fig0 = figure('Color', 'w', 'Units', 'centimeters', ...
              'Position', [2 2 fig_width_cm h_hydro_cm], ...
              'PaperUnits', 'centimeters', ...
              'PaperSize', [fig_width_cm h_hydro_cm], ...
              'PaperPosition', [0 0 fig_width_cm h_hydro_cm]);

for k = 1:length(groupe_hydro)
    idx = groupe_hydro{k};
    r   = results(idx);
    period_log = log2(r.period_plot);

    % --- Scalogramme ---
    ax1 = subplot(3, 2, 2*k - 1);
    imagesc(t, period_log, r.power_plot);
    colormap(ax1, cmap_wave);
    cb = colorbar(ax1);
    cb.FontSize = 6.5;

    hold on;
    contour(t, period_log, r.sig95_plot, [1 1], 'k', 'LineWidth', 1.2);
    coi_x = [t(1), t(:)', t(end), t(end), t(1)];
    coi_y = [r.coi_log(1), r.coi_log(:)', r.coi_log(end), ...
             log2(max(r.period_plot)), log2(max(r.period_plot))];
    fill(coi_x, coi_y, 'w', 'FaceAlpha', 0.4, 'EdgeColor', 'k', 'LineWidth', 0.8);
    hold off;

    set(ax1, 'YDir', 'reverse', ...
             'YTick', ytick_log, ...
             'YTickLabel', arrayfun(@num2str, ytick_vals, 'UniformOutput', false), ...
             'XLim', [t(1) t(end)], ...
             'YLim', [log2(min(r.period_plot)) log2(max(r.period_plot))], ...
             'FontSize', 7, 'FontName', 'Arial');

    ylabel(ax1, 'Period (years)', 'FontSize', 7.5, 'FontName', 'Arial');
    xlabel(ax1, 'Time (year)',    'FontSize', 7.5, 'FontName', 'Arial');
    title(ax1, [lettres_hydro{k}, '  ', r.nom_var], ...
          'FontSize', 8.5, 'FontWeight', 'bold', 'FontName', 'Arial');

    % --- GWS ---
    ax2 = subplot(3, 2, 2*k);
    plot(ax2, r.gws_plot, period_log, 'b-', 'LineWidth', 1.2);
    hold on;
    plot(ax2, r.signif_gws, period_log, 'r--', 'LineWidth', 1.2);
    hold off;

    set(ax2, 'YDir', 'reverse', ...
             'YTick', ytick_log, ...
             'YTickLabel', arrayfun(@num2str, ytick_vals, 'UniformOutput', false), ...
             'YLim', [log2(min(r.period_plot)) log2(max(r.period_plot))], ...
             'FontSize', 7, 'FontName', 'Arial');

    xlabel(ax2, 'Power',          'FontSize', 7.5, 'FontName', 'Arial');
    ylabel(ax2, 'Period (years)', 'FontSize', 7.5, 'FontName', 'Arial');
    title(ax2, r.nom_var, 'FontSize', 8.5, 'FontWeight', 'bold', 'FontName', 'Arial');
    legend(ax2, {'GWS', '5% signif.'}, 'Location', 'best', 'FontSize', 6.5, 'FontName', 'Arial');
    grid(ax2, 'on');
end

base_hydro = fullfile(outDir, 'Scalogramme_Hydrologie');
print(fig0, [base_hydro '.tif'], '-dtiff', '-noui', sprintf('-r%d', dpi_journal));
print(fig0, [base_hydro '.pdf'], '-dpdf', '-painters');
print(fig0, [base_hydro '.png'], '-dpng', '-noui', sprintf('-r%d', dpi_journal));
close(fig0);
fprintf('-> Scalogramme_Hydrologie sauvegardé (TIF, PDF, PNG)\n');


%% 4. FIGURE TEMPÉRATURES 
groupe_temp  = {idx_TR, idx_CSDI};
lettres_temp = {'a)', 'b)'};
h_temp_cm    = 11.5; 

fig1 = figure('Color', 'w', 'Units', 'centimeters', ...
              'Position', [2 2 fig_width_cm h_temp_cm], ...
              'PaperUnits', 'centimeters', ...
              'PaperSize', [fig_width_cm h_temp_cm], ...
              'PaperPosition', [0 0 fig_width_cm h_temp_cm]);

for k = 1:length(groupe_temp)
    idx = groupe_temp{k};
    r   = results(idx);
    period_log = log2(r.period_plot);

    % --- Scalogramme ---
    ax1 = subplot(2, 2, 2*k - 1);
    imagesc(t, period_log, r.power_plot);
    colormap(ax1, cmap_wave);
    cb = colorbar(ax1);
    cb.FontSize = 6.5;

    hold on;
    contour(t, period_log, r.sig95_plot, [1 1], 'k', 'LineWidth', 1.2);
    coi_x = [t(1), t(:)', t(end), t(end), t(1)];
    coi_y = [r.coi_log(1), r.coi_log(:)', r.coi_log(end), ...
             log2(max(r.period_plot)), log2(max(r.period_plot))];
    fill(coi_x, coi_y, 'w', 'FaceAlpha', 0.4, 'EdgeColor', 'k', 'LineWidth', 0.8);
    hold off;

    set(ax1, 'YDir', 'reverse', ...
             'YTick', ytick_log, ...
             'YTickLabel', arrayfun(@num2str, ytick_vals, 'UniformOutput', false), ...
             'XLim', [t(1) t(end)], ...
             'YLim', [log2(min(r.period_plot)) log2(max(r.period_plot))], ...
             'FontSize', 7, 'FontName', 'Arial');

    ylabel(ax1, 'Period (years)', 'FontSize', 7.5, 'FontName', 'Arial');
    xlabel(ax1, 'Time (year)',    'FontSize', 7.5, 'FontName', 'Arial');
    title(ax1, [lettres_temp{k}, '  ', r.nom_var], ...
          'FontSize', 8.5, 'FontWeight', 'bold', 'FontName', 'Arial');

    % --- GWS ---
    ax2 = subplot(2, 2, 2*k);
    plot(ax2, r.gws_plot, period_log, 'b-', 'LineWidth', 1.2);
    hold on;
    plot(ax2, r.signif_gws, period_log, 'r--', 'LineWidth', 1.2);
    hold off;

    set(ax2, 'YDir', 'reverse', ...
             'YTick', ytick_log, ...
             'YTickLabel', arrayfun(@num2str, ytick_vals, 'UniformOutput', false), ...
             'YLim', [log2(min(r.period_plot)) log2(max(r.period_plot))], ...
             'FontSize', 7, 'FontName', 'Arial');

    xlabel(ax2, 'Power',          'FontSize', 7.5, 'FontName', 'Arial');
    ylabel(ax2, 'Period (years)', 'FontSize', 7.5, 'FontName', 'Arial');
    title(ax2, r.nom_var, 'FontSize', 8.5, 'FontWeight', 'bold', 'FontName', 'Arial');
    legend(ax2, {'GWS', '5% signif.'}, 'Location', 'best', 'FontSize', 6.5, 'FontName', 'Arial');
    grid(ax2, 'on');
end

base_temp = fullfile(outDir, 'Scalogramme_Temperature');
print(fig1, [base_temp '.tif'], '-dtiff', '-noui', sprintf('-r%d', dpi_journal));
print(fig1, [base_temp '.pdf'], '-dpdf', '-painters');
print(fig1, [base_temp '.png'], '-dpng', '-noui', sprintf('-r%d', dpi_journal));
close(fig1);
fprintf('-> Scalogramme_Temperature sauvegardé (TIF, PDF, PNG)\n');

%% 5. FIGURE PRÉCIPITATIONS 
groupe_pluie  = {idx_PRCPTOT, idx_Rx1day, idx_Rx5day, idx_CDD};
lettres_pluie = {'a)', 'b)', 'c)', 'd)'};
h_pluie_cm    = 21.5; % Hauteur proportionnée pour 4 lignes (tient sur une page A4)

fig2 = figure('Color', 'w', 'Units', 'centimeters', ...
              'Position', [2 2 fig_width_cm h_pluie_cm], ...
              'PaperUnits', 'centimeters', ...
              'PaperSize', [fig_width_cm h_pluie_cm], ...
              'PaperPosition', [0 0 fig_width_cm h_pluie_cm]);

for k = 1:length(groupe_pluie)
    idx = groupe_pluie{k};
    r   = results(idx);
    period_log = log2(r.period_plot);

    % --- Scalogramme ---
    ax1 = subplot(4, 2, 2*k - 1);
    imagesc(t, period_log, r.power_plot);
    colormap(ax1, cmap_wave);
    cb = colorbar(ax1);
    cb.FontSize = 6.5;

    hold on;
contour(t, period_log, r.sig95_plot, [1 1], 'k', 'LineWidth', 1.2);
coi_x = [t(1), t(:)', t(end), t(end), t(1)];
coi_y = [r.coi_log(1), r.coi_log(:)', r.coi_log(end), ...
log2(max(r.period_plot)), log2(max(r.period_plot))];
fill(coi_x, coi_y, 'w', 'FaceAlpha', 0.4, 'EdgeColor', 'k', 'LineWidth', 0.8);
hold off;
set(ax1, 'YDir', 'reverse', ...
'YTick', ytick_log, ...
'YTickLabel', arrayfun(@num2str, ytick_vals, 'UniformOutput', false), ...
'XLim', [t(1) t(end)], ...
'YLim', [log2(min(r.period_plot)) log2(max(r.period_plot))], ...
'FontSize', 7, 'FontName', 'Arial');
ylabel(ax1, 'Period (years)', 'FontSize', 7.5, 'FontName', 'Arial');
xlabel(ax1, 'Time (years)',   'FontSize', 7.5, 'FontName', 'Arial');
title(ax1, [lettres_pluie{k}, '  ', r.nom_var], ...
'FontSize', 8.5, 'FontWeight', 'bold', 'FontName', 'Arial');
% --- GWS ---
ax2 = subplot(4, 2, 2*k);
plot(ax2, r.gws_plot, period_log, 'b-', 'LineWidth', 1.2);
hold on;
plot(ax2, r.signif_gws, period_log, 'r--', 'LineWidth', 1.2);
hold off;
set(ax2, 'YDir', 'reverse', ...
'YTick', ytick_log, ...
'YTickLabel', arrayfun(@num2str, ytick_vals, 'UniformOutput', false), ...
'YLim', [log2(min(r.period_plot)) log2(max(r.period_plot))], ...
'FontSize', 7, 'FontName', 'Arial');
xlabel(ax2, 'Power',          'FontSize', 7.5, 'FontName', 'Arial');
ylabel(ax2, 'Period (years)', 'FontSize', 7.5, 'FontName', 'Arial');
title(ax2, r.nom_var, 'FontSize', 8.5, 'FontWeight', 'bold', 'FontName', 'Arial');
legend(ax2, {'GWS', '5% signif.'}, 'Location', 'best', 'FontSize', 6.5, 'FontName', 'Arial');
grid(ax2, 'on');
end
base_pluie = fullfile(outDir, 'Scalogramme_Precipitation');
print(fig2, [base_pluie '.tif'], '-dtiff', '-noui', sprintf('-r%d', dpi_journal));
print(fig2, [base_pluie '.pdf'], '-dpdf', '-painters');
print(fig2, [base_pluie '.png'], '-dpng', '-noui', sprintf('-r%d', dpi_journal));
close(fig2);
fprintf('-> Scalogramme_Precipitation sauvegardé (TIF, PDF, PNG)\n');
fprintf('\nTous les graphiques générés dans : %s\n', outDir);