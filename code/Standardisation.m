clear all; clc;

%% 1. CHARGEMENT
[f, p] = uigetfile('*.xlsx', 'Sélectionnez votre base de synthèse finale');
if isequal(f, 0), return; end
data_brute = readtable(fullfile(p, f));

%% 2. NETTOYAGE — conversion forcée en numérique
for i = 1:width(data_brute)
    col = data_brute{:, i};
    if iscell(col)
        col_str = strrep(col, ',', '.');
        col_num = str2double(col_str);
        data_brute.(data_brute.Properties.VariableNames{i}) = col_num;
    end
end

%% 3. SÉLECTION DES VARIABLES
indices_significatifs = {'PRCPTOT', 'Rx1day', 'Rx5day', 'CDD','TR', 'CSDI'};
variables_debits      = {'Q5', 'Q50', 'Q95'};
vars_pour_ondelettes  = [variables_debits, indices_significatifs];

base_triee = data_brute(:, ['Annee', vars_pour_ondelettes]);

%% 4. VÉRIFICATION AVANT STANDARDISATION
data_valeurs = table2array(base_triee(:, 2:end));
fprintf('NaN détectés : %d\n', sum(sum(isnan(data_valeurs))));

%% 5. STANDARDISATION (Z-SCORE)
data_standardisee = zscore(data_valeurs);

%% 6. TABLE FINALE STANDARDISÉE
base_std = array2table(data_standardisee, 'VariableNames', vars_pour_ondelettes);
base_std = [base_triee(:, 'Annee'), base_std];

%% 7. VÉRIFICATION STATISTIQUE
fprintf('\n--- VÉRIFICATION DE LA STANDARDISATION ---\n');
fprintf('%-15s %-15s %-15s\n', 'Variable', 'Moyenne', 'Écart-type');
fprintf('%s\n', repmat('-', 1, 45));
for i = 2:width(base_std)
    m = mean(base_std{:, i});
    s = std(base_std{:, i});
    fprintf('%-15s %-15.4f %-15.4f\n', ...
            base_std.Properties.VariableNames{i}, m, s);
end

%% 8. SAUVEGARDE
writetable(base_std, 'Base_Standardisee_Ondelettes1.xlsx');
fprintf('\n? Fichier "Base_Standardisee_Ondelettes1.xlsx" sauvegardé.\n');
