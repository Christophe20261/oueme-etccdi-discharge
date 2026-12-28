%% Calcul des indices Q5, Q50 et Q95 par année

clear; clc;

%% Lecture du fichier
T = readtable('Données_hydrométriques_1991_2020_finale.xlsx');

% Conversion de la colonne Date
T.Date = datetime(T.Date, 'InputFormat', 'dd/MM/yyyy');

% Convert debit column to numeric using varfun
debit_numeric = varfun(@(x) str2double(x), T(:, 2));
T.Debit = debit_numeric{:, 1};

% Extraction des années
annees = year(T.Date);

% Liste des années uniques
listeAnnees = unique(annees);

%% Initialisation
n = length(listeAnnees);
Q5  = NaN(n,1);
Q50 = NaN(n,1);
Q95 = NaN(n,1);

%% Calcul des indices annuels
for i = 1:n
    % Données de l'année i
    idx = annees == listeAnnees(i);
    q = T.Debit(idx);
    
    % Suppression des valeurs manquantes
    q = q(~isnan(q));
    
    if length(q) >= 2
        Q5(i)  = prctile(q, 5);
        Q50(i) = prctile(q, 50);
        Q95(i) = prctile(q, 95);
    end
end

%% Création du tableau de résultats
Resultats = table(listeAnnees, Q5, Q50, Q95, ...
    'VariableNames', {'Annee', 'Q5', 'Q50', 'Q95'});

%% Affichage
disp(Resultats)

%% Enregistrement dans Excel
nom_fichier = 'Indices_Hydrologiques_Q5_Q50_Q95.xlsx';
writetable(Resultats, nom_fichier);
fprintf('\nRésultats enregistrés dans : %s\n', nom_fichier);
