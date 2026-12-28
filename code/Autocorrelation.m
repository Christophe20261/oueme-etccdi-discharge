% On repart de la base standardisee (Base_Standardisee_Ondelettes.xlsx)

% 1. Importation
data_std = readtable('Base_Standardisee_Ondelettes1.xlsx');
vars = data_std.Properties.VariableNames(2:end); % On exclut l'Annee

% Initialisation des resultats
fprintf('--- COEFFICIENTS D''AUTOCORRELATION (LAG-1) ---\n');
alpha_results = table();

% 2. Boucle de calcul de l'autocorrelation
for i = 1:length(vars)
    nom_var = vars{i};
    signal = data_std{:, i+1};
    
    % Calcul de l'autocorrelation au lag 1
    % La fonction corr avec decalage
    a = corr(signal(1:end-1), signal(2:end));
    
    % On s'assure que alpha est positif (propriete du bruit rouge climatique)
    if a < 0, a = 0; end 
    
    fprintf('Variable %s : alpha = %.3f\n', nom_var, a);
    
    % Stockage
    res = table({nom_var}, a, 'VariableNames', {'Variable', 'Alpha'});
    alpha_results = [alpha_results; res];
end

% 3. Sauvegarde
writetable(alpha_results, 'Alpha_Coefficients.xlsx');
save('Alpha_Coefficients.mat', 'alpha_results');
disp('Les coefficients alpha ont ete calcules et sauvegardes.');

