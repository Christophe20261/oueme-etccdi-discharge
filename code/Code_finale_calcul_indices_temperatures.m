
%  CALCUL DES INDICES DE TEMPERATURE ETCCDI
%  Indices : SU25, TR20, TN10p, TX10p, TN90p, TX90p,
%            WSDI, CSDI, DTR
clear all; close all; clc;

%% 1. IMPORTATION 
[f_max, p_max] = uigetfile('*.xlsx', 'Choisir le fichier Tmax');
T_tmax = readtable(fullfile(p_max, f_max));

[f_min, p_min] = uigetfile('*.xlsx', 'Choisir le fichier Tmin');
T_tmin = readtable(fullfile(p_min, f_min));

%% 2. PREPARATION DES VARIABLES 
% Dates
col_date = T_tmax{:, 1};
if iscell(col_date)
    dates = datetime(col_date, 'InputFormat', 'dd/MM/yyyy');
elseif isnumeric(col_date)
    dates = datetime(col_date, 'ConvertFrom', 'excel');
else
    dates = col_date;
end

% Stations
stations    = T_tmax.Properties.VariableNames( 2:end);
nb_stations = numel(stations);

annees   = unique(year(dates));
N_annees = numel(annees);

%% 3. PARAMETRES 
ref_debut = year(dates(1));
ref_fin   = ref_debut + 29;
seqlen    = 6;

fprintf('Periode de reference percentiles : %d - %d\n', ref_debut, ref_fin);

%% 
for s = 1:nb_stations

    nom = stations{s};
    fprintf('\n=== Station : %s ===\n', nom);

    % Lecture Tmax
    raw = T_tmax{:, s+1};
    if iscell(raw)
        Tmax = str2double(strrep(raw, ',', '.'));
    elseif ischar(raw)
        Tmax = str2double(strrep(raw, ',', '.'));
    else
        Tmax = double(raw);
    end

    % Lecture Tmin
    raw = T_tmin{:, s+1};
    if iscell(raw)
        Tmin = str2double(strrep(raw, ',', '.'));
    elseif ischar(raw)
        Tmin = str2double(strrep(raw, ',', '.'));
    else
        Tmin = double(raw);
    end

    %% 
    doy_all = doy(dates);

    idx_ref  = year(dates) >= ref_debut & year(dates) <= ref_fin;
    doy_ref  = doy_all(idx_ref);
    TX_ref   = Tmax(idx_ref);
    TN_ref   = Tmin(idx_ref);

    p10_TX = NaN(366,1); p90_TX = NaN(366,1);
    p10_TN = NaN(366,1); p90_TN = NaN(366,1);

    for j = 1:366
        window = mod((j-5:j+5)-1, 366) + 1;
        mask_w = ismember(doy_ref, window);
        if sum(mask_w) >= 5
            p10_TX(j) = prctile(TX_ref(mask_w), 10);
            p90_TX(j) = prctile(TX_ref(mask_w), 90);
            p10_TN(j) = prctile(TN_ref(mask_w), 10);
            p90_TN(j) = prctile(TN_ref(mask_w), 90);
        end
    end

    thr_TX10 = p10_TX(doy_all);
    thr_TX90 = p90_TX(doy_all);
    thr_TN10 = p10_TN(doy_all);
    thr_TN90 = p90_TN(doy_all);

    %% Calcul annuel des indices 
    SU25  = NaN(N_annees,1); TR20  = NaN(N_annees,1);
    TN10p = NaN(N_annees,1); TX10p = NaN(N_annees,1);
    TN90p = NaN(N_annees,1); TX90p = NaN(N_annees,1);
    WSDI  = NaN(N_annees,1); CSDI  = NaN(N_annees,1);
    DTR   = NaN(N_annees,1);

    for k = 1:N_annees
        an  = annees(k);
        idx = year(dates) == an;
        n   = sum(idx);

        tx   = Tmax(idx);   tn   = Tmin(idx);
        t10x = thr_TX10(idx); t90x = thr_TX90(idx);
        t10n = thr_TN10(idx); t90n = thr_TN90(idx);

        SU25(k)  = sum(tx > 25);
        TR20(k)  = sum(tn > 20);
        TN10p(k) = 100 * sum(tn < t10n) / n;
        TX10p(k) = 100 * sum(tx < t10x) / n;
        TN90p(k) = 100 * sum(tn > t90n) / n;
        TX90p(k) = 100 * sum(tx > t90x) / n;
        DTR(k)   = mean(tx - tn, 'omitnan');

        % WSDI
        hot = tx > t90x;
        total_w = 0; i = 1;
        while i <= numel(hot)
            if hot(i)
                j = i;
                while j <= numel(hot) && hot(j); j = j+1; end
                if (j-i) >= seqlen; total_w = total_w + (j-i); end
                i = j;
            else; i = i+1; end
        end
        WSDI(k) = total_w;

        % CSDI
        cold = tn < t10n;
        total_c = 0; i = 1;
        while i <= numel(cold)
            if cold(i)
                j = i;
                while j <= numel(cold) && cold(j); j = j+1; end
                if (j-i) >= seqlen; total_c = total_c + (j-i); end
                i = j;
            else; i = i+1; end
        end
        CSDI(k) = total_c;
    end

    %% Export Excel 
    nom_excel = 'resultats_indices_temperature.xlsx';

    Station = repmat({nom}, N_annees, 1);
    Res = table(annees, Station, SU25, TR20, TN10p, TX10p, TN90p, TX90p, WSDI, CSDI, DTR, ...
        'VariableNames', {'Annee','Station','SU25','TR20','TN10p','TX10p', ...
                          'TN90p','TX90p','WSDI','CSDI','DTR'});
    disp(Res);

    if s == 1
        writetable(Res, nom_excel, 'Sheet', 1, 'WriteVariableNames', true);
    else
        existing = readtable(nom_excel, 'Sheet', 1);
        derniere_ligne = height(existing) + 2;
        writetable(Res, nom_excel, 'Sheet', 1, ...
            'WriteVariableNames', false, 'Range', sprintf('A%d', derniere_ligne));
    end
    fprintf('  -> Export Excel : station %s ajoutee\n', nom);
end

fprintf('\nTermine.\n');
