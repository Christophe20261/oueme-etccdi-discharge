
%  CALCUL DES INDICES PLUVIOMETRIQUES ETCCDI
%  Indices : PRCPTOT, RX1day, Rx5day, R10, R20, SDII, CDD, CWD
clear all; close all; clc;
%% 1. IMPORTATION 
[f, p] = uigetfile('*.xlsx', 'Choisir le fichier des precipitations');
data = readtable(fullfile(p, f));

%% 2. PREPARATION DES VARIABLES 
% Colonne dates
t = data{:, 1};
if ~isdatetime(t)
    t = datetime(t, 'InputFormat', 'dd/MM/yyyy');
end
dates = t;

% Stations
stations    = data.Properties.VariableNames(2:end);
nb_stations = numel(stations);          
annees   = unique(year(dates));
N_annees = numel(annees);

%% 3. PARAMETRES 
seuil_pluie = 1.0;
seuil_R10   = 10.0;
seuil_R20   = 20.0;
%%
for s = 1:nb_stations

    nom = stations{s};
    fprintf('\n=== Station : %s ===\n', nom);
    P_brut = data{:, s+1};
   if iscell(P_brut)
    P = str2double(strrep(P_brut, ',', '.'));
elseif ischar(P_brut)
    P = str2double(strrep(P_brut, ',', '.'));
else
        P = double(P_brut);
    end
    P(isnan(P)) = 0;

    % Initialisation
    PRCPTOT = NaN(N_annees,1);
    RX1day  = NaN(N_annees,1);
    Rx5day  = NaN(N_annees,1);
    R10     = NaN(N_annees,1);
    R20     = NaN(N_annees,1);
    SDII    = NaN(N_annees,1);
    CDD     = NaN(N_annees,1);
    CWD     = NaN(N_annees,1);

    for k = 1:N_annees
        an  = annees(k);
        idx = year(dates) == an;
        Py  = P(idx);
        wet = Py >= seuil_pluie;
        dry = ~wet;

        % PRCPTOT
        PRCPTOT(k) = sum(Py(wet));

        % RX1day
        RX1day(k) = max(Py);

        % Rx5day
        n5 = numel(Py) - 4;
        if n5 > 0
            c5 = movsum(Py, [0 4]);
            Rx5day(k) = max(c5(1:n5));
        end

        % R10 / R20
        R10(k) = sum(Py >= seuil_R10);
        R20(k) = sum(Py >= seuil_R20);

        % SDII
        if sum(wet) > 0
            SDII(k) = sum(Py(wet)) / sum(wet);
        else
            SDII(k) = 0;
        end

        % CDD
        max_len = 0; cur = 0;
        for i = 1:numel(dry)
            if dry(i); cur = cur+1; if cur > max_len; max_len = cur; end
            else; cur = 0; end
        end
        CDD(k) = max_len;

        % CWD
        max_len = 0; cur = 0;
        for i = 1:numel(wet)
            if wet(i); cur = cur+1; if cur > max_len; max_len = cur; end
            else; cur = 0; end
        end
        CWD(k) = max_len;
    end 
    %% Exportation
    nom_excel = 'resultats_indices_pluviometiques.xlsx';
    Station = repmat({nom}, N_annees, 1);
    Res2 = table(annees, Station, PRCPTOT, RX1day, Rx5day, R10, R20, SDII, CDD, CWD, ...
        'VariableNames', {'Annee','Station','PRCPTOT','RX1day','Rx5day', ...
                          'R10','R20','SDII','CDD','CWD'});
    if s == 1
        writetable(Res2, nom_excel, 'Sheet', 1, 'WriteVariableNames', true);
    else
        existing = readtable(nom_excel, 'Sheet', 1);
        derniere_ligne = height(existing) + 2; 
        writetable(Res2, nom_excel, 'Sheet', 1, ...
            'WriteVariableNames', false, 'Range', sprintf('A%d', derniere_ligne));
    end
    
    fprintf('  -> Export Excel : station %s ajoutee\n', nom);
end

fprintf('\nTermine.\n');