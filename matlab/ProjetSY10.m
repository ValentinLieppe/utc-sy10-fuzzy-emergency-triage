
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%Initialisation des Variables%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Chemin relatif vers le dossier fis/ contenant les 15 systèmes flous (.fis)
fisDir = fullfile(fileparts(mfilename('fullpath')), '..', 'fis');

% On choisit une valeur de hauteur minimale qui doit être atteinte par au moins une conséquence de
% chaque conséquences floues qui devient entrée d'un autre système. 
% Si ce n'est pas le cas le système n'est pas capable de prendre une décision
hmin = 0.25;

% On demande d'abord si le patient est inconscient,
% Si c'est le cas on ne peut pas demander son ressenti et à l'inverse s'il
% ne l'est pas on demande.
dlgTitle = 'Détermination de la gravité de la situation du patient';
lineNo = 1;
prompt1 = {'La personne est-elle inconsciente ? (OUI = 1, NON = 0)'};
def1 = {'0'};
answer1 = inputdlg(prompt1, dlgTitle, lineNo, def1);

% Si on a cliqué sur cancel answer1 est vide, il faut donc sortir du
% programme
if isempty(answer1)
    disp("Action annulée");
    return;
end

% Inconscient est donc la variable qui récupère la réponse de l'utilisateur 
Inconscient = str2num(answer1{1});

% Si la réponse à la question n'est pas 0 ou 1 alors le système ne peut pas
% continuer (on teste si ce n'est pas un nombre et si ce nombre est différent de 0 ou 1)
if (isempty(Inconscient)) || ((Inconscient ~= 1) && (Inconscient ~= 0)) 
    disp("Veuillez rentrer une valeur conforme !");
    return;
end 
% --- Dans la suite on ne va pas vérifier que chaque variable est une
% entrée de bon type (on a déja montré comment faire plus haut), 
% mais pour que le code soit prêt à l'usage il faudrait effectuer ces mêmes
% tests sur chaque variable rentrées par l'utilisateur 

% Si la personne est consciente on demande où est-ce qu'elle à mal, depuis
% combien de temps et à quel point
if Inconscient == 0 
    prompt2 = {"Combien d'organes vitaux sont touchés ?", ...
        "Quel est le niveau de douleur concernant ces organes ? (sur une échelle de 1 à 10)", ...
        "Depuis combien de temps ressent-il/elle  cette douleur ? (en minutes)",...
        "Combien d'organes non vitaux sont touchés ?", ...
        "Quel est le niveau de douleur concernant ces organes ? (sur une échelle de 1 à 10)", ...
        "Depuis combien de temps ressent-il/elle cette douleur ? (en minutes)",...
        "Combien de parties du corps en dehors des organes vitaux, non vitaux et du système digestif sont touchés (os, muscles, peau) ?", ...
        "Quel est le niveau de douleurs concernant ces parties du corps ? (sur une échelle de 1 à 10)", ...
        "Depuis combien de temps ressent-il/elle cette douleur ? (en minutes)"};
    def2 = {'0','0','0','0','0','0','0','0','0'};
    
    %%Valeur pour le cas 1
    %def2 = {'0','0','0','0','0','0','2','6','120'};
    %%Valeur pour le cas 2
    %def2 = {'0','0','0','3','7','20','0','0','0'};
    %%Valeur pour le cas 3
    %def2 = {'0','0','0','0','0','0','1','2','45'};
    %%Valeur pour le cas 4 (rien car inconscient)
    %%Valeur pour le cas 5
    %def2 = {'3','10','25','0','0','0','0','0','0'}; 

    answer2 = inputdlg(prompt2, dlgTitle, lineNo, def2);
    
    % Si on a cliqué sur cancel answer2 est vide, il faut donc sortir du
    % programme
    if isempty(answer2)
        disp("Action annulée");
        return;
    end

    
% On récupère et on borne les valeurs
% Comme answer est un tableau de charactères on convertit ses élements en
% nombre à l'aide de str2num
    NbrOrganesVitaux = str2num(answer2{1});
% Si le nombre d'organes vitaux touchés excéde 3 on restreint la valeur à 3
    if NbrOrganesVitaux > 3 
        NbrOrganesVitaux = 3;
    end 
    niveauVitaux = str2num(answer2{2});
    dureeVitaux = str2num(answer2{3});
% Si la durée de la douleur aux organes vitaux excède 300 minutes on restreint la valeur à 300
    if dureeVitaux > 300
        dureeVitaux = 300;
    end 
% Et on effectue les mêmes tests sur les organes Non Vitaux et ceux du 'Corps'
    NbrOrganesNonVitaux = str2num(answer2{4});
    if NbrOrganesNonVitaux > 3 
        NbrOrganesNonVitaux = 3;
    end 
    niveauNonVitaux = str2num(answer2{5});
    dureeNonVitaux = str2num(answer2{6});
    if dureeNonVitaux > 300 
        dureeNonVitaux = 300;
    end 
    NbrOrganesCorps = str2num(answer2{7});
    if NbrOrganesCorps > 3 
        NbrOrganesCorps = 3;
    end 
    niveauCorps = str2num(answer2{8});
    dureeCorps = str2num(answer2{9});
    if dureeCorps > 300
        dureeCorps = 300;
    end 
    
    % Affichage des valeurs rentrées par l'utilisateur après modification
    fprintf("NbrOrganesVitaux : %d\n",NbrOrganesVitaux);
    fprintf("niveauVitaux : %d\n",niveauVitaux);
    fprintf("dureeVitaux : %d\n",dureeVitaux);
    fprintf("NbrOrganesNonVitaux : %d\n",NbrOrganesNonVitaux);
    fprintf("niveauNonVitaux : %d\n",niveauNonVitaux);
    fprintf("dureeNonVitaux : %d\n",dureeNonVitaux);
    fprintf("NbrOrganesCorps : %d\n",NbrOrganesCorps);
    fprintf("niveauCorps : %d\n",niveauCorps);
    fprintf("dureeCorps : %d\n",dureeCorps);
    
end 
% Si la personne est inconsciente on n'utilise pas ces variables

% On demande puis on récupère chaque variable d'entrée
prompt3 = {"Sur une échelle de 1 à 10 à quelle point le patient est agité/axieu ?", ...
    "Depuis combien de temps le patient attend ? (en minutes)",  ...
    "Quel âge a le patient ?", ...
    "Combien de temps est estimé la durée prise en charge ? (en minutes)", ...
    "Quel est l'occupation du service (en pourcentage) ?",  ...
    "Dans combien de temps le patient doit quitter les urgences ?(en heures)",  ...
    "A quel point selon vous/lui sa contrainte est importante sur une échelle de 1 à 10 ?", ...
    "Positionner l'Importance du métier/vie de famille du patient sur une échelle de 1 à 10", ...
    "Selon le médecin, quelle est l'importance de la blessure (sur une échelle de 1 à 10) ?", ...
    "Selon le médecin, à quel point la blessure est urgente (sur une échelle de 1 à 10) ?", ...
    "Selon le médecin, le patient possède-t-il des antécédents en rapport avec sa blessure susceptible d'agraver le problème ? (OUI = 1, NON = 0)"};

%def3 = {'0','0','0','0','0','0','0','0','0','0','0'};

%%Valeurs pour le cas 1
%def3 = {'6','47','12','90','40','8','0','0','5','4','0'};
%%Valeurs pour le cas 1bis
%def3 = {'6','47','12','90','20','8','0','0','5','4','0'};
%%Valeurs pour le cas 2
%def3 = {'6','5','4','45','40','8','0','0','8','8','0'};
%%Valeurs pour le cas 3
%def3 = {'1','30','34','30','40','3','5','7','2','1','0'};
%%Valeur pour le cas 4
def3 = {'0','10','28','240','20','0','0','0','6','5','0'}; 
%%Valeur pour le cas 5
%def3 = {'9','0','42','120','20','0','0','0','10','10','0'}; 


answer3 = inputdlg(prompt3, dlgTitle, lineNo, def3);

% Si on a cliqué sur cancel answer3 est vide, il faut donc sortir du
% programme
if isempty(answer3)
    disp("Action annulée");
    return;
end

% On récupère et on borne les valeurs
% Comme answer est un tableau de charactères on converti ses élements en
% nombre à l'aide de str2num
Agite = str2double(answer3{1});
Attente = str2double(answer3{2});
if Attente > 300 
    Attente = 300;
end 
Age = str2num(answer3{3});
if Age > 100 
    Age = 100;
end 
TempsCharge = str2num(answer3{4});
if TempsCharge > 240
    TempsCharge = 240;
end 
Occupation = str2num(answer3{5});
ContrainteTemps = str2num(answer3{6});
if ContrainteTemps > 8 
    ContrainteTemps = 8;
end 
ImportanceContrainte = str2num(answer3{7});
Importance = str2num(answer3{8});
ImportanceMedecin = str2num(answer3{9});
Urgence = str2num(answer3{10});
Antecedent = str2num(answer3{11}); 

fprintf("Agite : %d\n",Agite);
fprintf("Attente : %d\n",Attente);
fprintf("Age : %d\n",Age);
fprintf("TempsCharge : %d\n",TempsCharge);
fprintf("Occupation : %d\n",Occupation);
fprintf("ContrainteTemps : %d\n",ContrainteTemps);
fprintf("ImportanceContrainte : %d\n",ImportanceContrainte);
fprintf("Importance : %d\n",Importance);
fprintf("ImportanceMedecin : %d\n",ImportanceMedecin);
fprintf("Urgence : %d\n",Urgence);
fprintf("Antecedent : %d\n",Antecedent);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%Initialisation des Systèmes Flous%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if Inconscient == 0
%%%Sytème Flou : Organes Vitaux + Niveau de douleur Organes Vitaux
    if NbrOrganesVitaux == 1
        SFGraviteVitaux = readfis(fullfile(fisDir, 'SIFUnOrgane.fis'));
    elseif NbrOrganesVitaux == 2
        SFGraviteVitaux = readfis(fullfile(fisDir, 'SIFDeuxOrganes.fis'));
    elseif NbrOrganesVitaux == 3
        SFGraviteVitaux = readfis(fullfile(fisDir, 'SIFTroisOuPlusOrganes.fis'));
    elseif NbrOrganesVitaux ~= 0
        disp("S'il vous plait entrez un nombre valide")
        return;
    end

    %%% Sytème Flou : Organes Non Vitaux + Niveau de douleur Organes Non Vitaux
    if NbrOrganesNonVitaux == 1
        SFGraviteNonVitaux = readfis(fullfile(fisDir, 'SIFUnOrgane.fis'));
    elseif NbrOrganesNonVitaux == 2
        SFGraviteNonVitaux = readfis(fullfile(fisDir, 'SIFDeuxOrganes.fis'));
    elseif NbrOrganesNonVitaux == 3
        SFGraviteNonVitaux = readfis(fullfile(fisDir, 'SIFTroisOuPlusOrganes.fis'));
    elseif NbrOrganesNonVitaux ~= 0
        disp("S'il vous plait entrez un nombre valide")
        return;
    end

%%% Sytème Flou : Autres Organes + Niveau de Douleur des Autres Oganes         
%%% (Organes "corps" = muscles +squelette + Peau)
    if NbrOrganesCorps == 1
        SFGraviteCorps = readfis(fullfile(fisDir, 'SIFUnOrgane.fis'));
    elseif NbrOrganesCorps == 2
        SFGraviteCorps = readfis(fullfile(fisDir, 'SIFDeuxOrganes.fis'));
    elseif NbrOrganesCorps == 3
        SFGraviteCorps = readfis(fullfile(fisDir, 'SIFTroisOuPlusOrganes.fis'));
    elseif NbrOrganesCorps ~= 0
        disp("S'il vous plait entrez un nombre valide")
        return;
    end
end 

%%% Système Flou : Importance Blessure Medecin + Urgence + Antécédent -> Première expertise médicale
if Antecedent == 1 
    SFExperMed = readfis(fullfile(fisDir, 'SIFExperMedOui.fis'));
else 
    SFExperMed = readfis(fullfile(fisDir, 'SIFExperMedNon.fis'));
end

%%% Système Flou : Niveau de gravité selon le ressenti + Première expértise médical -> Ampleur de la blessure
if Inconscient == 1 
    SFAmpleur = readfis(fullfile(fisDir, 'SIFAmpleurOUI.fis'));
else 
    SFAmpleur = readfis(fullfile(fisDir, 'SIFAmpleurNON.fis'));
end

%%% Système Flou : agitation + temps attendu -> Mal Etre
SFAgitationTemps = readfis(fullfile(fisDir, 'SIFAgitationTemps.fis'));

%%% Système Flou : Mal Etre + Age -> Circonstances favorisante 
SFCircFav = readfis(fullfile(fisDir, 'SIFCirconstanceFavorisitante.fis')); 

%%% Système Flou : Temps prise en charge + Occupation -> Disponibilité des services pour le soin considéré
SFTempsDispService = readfis(fullfile(fisDir, 'SIFDisponibiliteService.fis'));

%%% Système Flou : CircFav + Disponibilité ->  Possibilité
%%% Intervention/Contexte salle d’attente
SFPossibInter = readfis(fullfile(fisDir, 'SIFPossibiliteIntervention.fis'));

%%% Système Flou : Contrainte de Temps + Importance de la Contrainte -> Imperatif
SFImperatif = readfis(fullfile(fisDir, 'SIFImperatif.fis'));

%%% Système Flou : Imperatif + Importance du métier/vie -> Circonstance personnelle
SFCircPerso = readfis(fullfile(fisDir, 'SIFCircPerso.fis'));

%%% Système Flou : Possibilité Intervention + Circonstances personnelle -> Contexte
SFContexte = readfis(fullfile(fisDir, 'SIFContexte.fis'));

%%% Système Flou : Ampleur de la blessure + Contexte -> Niveau de priorité
SFPriorite = readfis(fullfile(fisDir, 'SIFPriorite.fis'));

% SI la personne n'est pas inconsciente on gére son niveau de douleur 
if Inconscient == 0

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%Organes Vitaux + Niveau de douleur Organes Vitaux%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    
    % La personne a mal à au moins un organe vital
    if NbrOrganesVitaux ~= 0
        
        % On utilise evalfis afin de récupérer les donnés lié à notre système flou
        [GraviteOrganeVitaux, IRRVitaux, ORRVitaux, ARRVitaux] = evalfis(SFGraviteVitaux, [niveauVitaux, dureeVitaux]);
        
        % IRR est une matrice ou chaque lignes correspond à une règle et où les
        % colonnes représente les prémisses.
        % On calcule chaque degré de déclenchement de chaque règles avec
        % comme ET et comme pseudo-implication le min 
        declenchementSFVitaux = min(IRRVitaux, [], 2);
        
        nbrregleVitaux = length(SFGraviteVitaux.rule); % nombre de règles
        nbCsqSFVitaux = length(SFGraviteVitaux.output.mf); % nombre de classes de sorties
        csqSFVitaux = zeros(1,nbCsqSFVitaux); % Initalisation des conséquences
        
        % Boucle sur les règles : pour chaque conséquence on ne garde que le max 
        for i = 1:nbrregleVitaux
            csqSFVitaux(SFGraviteVitaux.rule(i).consequent)= max(csqSFVitaux(SFGraviteVitaux.rule(i).consequent), declenchementSFVitaux(i));
        end
        
        % Affichage des conséquences floues finales
        CsqSFVitauxTxt = 'Conséquence SFVitaux = {';
        for i = 1:nbCsqSFVitaux
            CsqSFVitauxTxt = strcat(CsqSFVitauxTxt, '(', convertStringsToChars(SFGraviteVitaux.output.mf(i).name), ';', num2str(csqSFVitaux(i)), '),');
        end 
        CsqSFVitauxTxt = strcat(CsqSFVitauxTxt(1:end-1), '}');

        disp(CsqSFVitauxTxt);
    end 

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%Organes Non Vitaux + Niveau de douleur Organes Non Vitaux%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    
    % La personne a mal à au moins un organe 'Non vital' (voir les organes de cette catégorie)
    if NbrOrganesNonVitaux ~= 0
        
        % On utilise evalfis afin de récupérer les donnés liées à notre système flou
        [GraviteOrganeNonVitaux, IRRNonVitaux, ORRNonVitaux, ARRNonVitaux] = evalfis(SFGraviteNonVitaux, [niveauNonVitaux, dureeNonVitaux]);
        
        % IRR est une matrice où chaque ligne correspond à une règle et où les
        % colonnes représente les prémisses.
        % On calcule chaque degré de déclenchement de chaque règle avec
        % comme ET et comme pseudo-implication le min 
        declenchementSFNonVitaux = min(IRRNonVitaux, [], 2);

        nbrregleNonVitaux = length(SFGraviteNonVitaux.rule); % nombre de règles
        nbCsqSFNonVitaux = length(SFGraviteNonVitaux.output.mf); % nombre de classes de sorties
        csqSFNonVitaux = zeros(1,nbCsqSFNonVitaux); % Initialisation des conséquences 
        
        % Boucle sur les règles : pour chaque conséquence on ne garde que le max 
        for i = 1:nbrregleNonVitaux
            csqSFNonVitaux(SFGraviteNonVitaux.rule(i).consequent)= max(csqSFNonVitaux(SFGraviteNonVitaux.rule(i).consequent), declenchementSFNonVitaux(i));
        end
        
        % Affichage des conséquences floues finales
        CsqSFNonVitauxTxt = 'Conséquence SFNonVitaux = {';
        for i = 1:nbCsqSFNonVitaux
            CsqSFNonVitauxTxt = strcat(CsqSFNonVitauxTxt, '(', convertStringsToChars(SFGraviteNonVitaux.output.mf(i).name), ';', num2str(csqSFNonVitaux(i)), '),');
        end 
        CsqSFNonVitauxTxt = strcat(CsqSFNonVitauxTxt(1:end-1), '}');

        disp(CsqSFNonVitauxTxt);
    end 


    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%Autres Organes + Niveau de Douleur des Autres Oganes%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    
    % La personne a mal à au moins un organe du 'Corps' (voir les organes de cette catégorie)
    if NbrOrganesCorps ~= 0
        
        % On utilise evalfis afin de récupérer les données liées à notre système flou
        [GraviteCorps, IRRCorps, ORRCorps, ARRCorps] = evalfis(SFGraviteCorps, [niveauCorps, dureeCorps]);
        
        % IRR est une matrice où chaque ligne correspond à une règle et où les
        % colonnes représente les prémisses.
        % On calcule chaque degré de déclenchement de chaque règle avec
        % comme ET et comme pseudo-implication le min 
        declenchementSFCorps = min(IRRCorps, [], 2);

        nbrregleCorps = length(SFGraviteCorps.rule); % nombre de règles
        nbCsqSFCorps = length(SFGraviteCorps.output.mf); % nombre de classe de sorties
        csqSFCorps = zeros(1,nbCsqSFCorps); % initialisation des conséquences

        % Boucle sur les règles : pour chaque conséquence on ne garde que le max 
        for i = 1:nbrregleCorps
            csqSFCorps(SFGraviteCorps.rule(i).consequent)= max(csqSFCorps(SFGraviteCorps.rule(i).consequent), declenchementSFCorps(i));
        end
        
        % Affichage des conséquences floues finales
        CsqSFCorpsTxt = 'Conséquence SFCorps = {';
        for i = 1:nbCsqSFCorps
            CsqSFCorpsTxt = strcat(CsqSFCorpsTxt, '(', convertStringsToChars(SFGraviteCorps.output.mf(i).name), ';', num2str(csqSFCorps(i)), '),');
        end 
        CsqSFCorpsTxt = strcat(CsqSFCorpsTxt(1:end-1), '}');

        disp(CsqSFCorpsTxt); 
    end 


    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % Conséquence floue finale : agrégation de toutes les conséquences floues
    % partielles (si la personne a mal aux trois types d'organes) 
    % par la formule 0.37*V1+0.33*V2+0.30*v3; avec 0.37, 0.33 et 0.30 les
    % poids qu'on a choisi d'attribuer respectivement au système des organes
    % Vitaux, au système des organes non Vitaux et au système du reste du
    % corps.
    % On effectue ce même type de calcul si la personne a mal à 2 types d'organes
    % Et on conserve la même gravité calculée précédemment si la personne a
    % mal à un seul endroit.
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    
    % La personne n'a mal qu'à un (ou plus) organe du 'Corps'
    if (NbrOrganesVitaux == 0) && (NbrOrganesNonVitaux == 0)
        csqGraviteRessentie = csqSFCorps;
    
    % La personne n'a mal qu'à un (ou plus) organe 'Non Vital'
    elseif (NbrOrganesVitaux == 0) && (NbrOrganesCorps == 0)
        csqGraviteRessentie = csqSFNonVitaux;
    
    % La personne n'a mal qu'à un (ou plus) organe vital
    elseif (NbrOrganesNonVitaux == 0) && (NbrOrganesCorps == 0)
        csqGraviteRessentie = csqSFVitaux;
        
    % La personne n'a pas mal à un organe vital
    elseif NbrOrganesVitaux == 0
        csqGraviteRessentie = 0.4*csqSFCorps + 0.45*csqSFNonVitaux;
        
    % La personne n'a pas mal à un organe 'Non Vital'
    elseif NbrOrganesNonVitaux == 0
        csqGraviteRessentie = 0.35*csqSFCorps + 0.50*csqSFVitaux;
        
    % La personne n'a pas mal à un organe du 'Corps'
    elseif NbrOrganesCorps == 0
        csqGraviteRessentie = 0.4*csqSFNonVitaux + 0.55*csqSFVitaux; 
        
    % La personne a mal à au moins un organe de chaque catégorie
    else 
        csqGraviteRessentie = 0.37*csqSFVitaux + 0.33*csqSFNonVitaux + 0.30*csqSFCorps;
    end 
    
    % Affichage des conséquences floues finales (sélectionne un SIF défini)
    if exist('SFGraviteCorps', 'var')
        SFGraviteRef = SFGraviteCorps;
    elseif exist('SFGraviteNonVitaux', 'var')
        SFGraviteRef = SFGraviteNonVitaux;
    else
        SFGraviteRef = SFGraviteVitaux;
    end
    csqSFGraviteRessentieTxt = 'Conséquence Gravité Ressentie = {';
    for i = 1:5
        csqSFGraviteRessentieTxt = strcat(csqSFGraviteRessentieTxt, '(', convertStringsToChars(SFGraviteRef.output.mf(i).name), ';', num2str(csqGraviteRessentie(i)), '),');
    end 
    csqSFGraviteRessentieTxt = strcat(csqSFGraviteRessentieTxt(1:end-1), '}');
    
    disp(csqSFGraviteRessentieTxt)
 
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Importance blessure + Urgence action + Antécédent%%%%%%%%%%%%%%%%
%%%%%%%%%% -> Première expertise médicale %%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% On utilise evalfis afin de récupérer les données liées à notre système flou
[ExperMed, IRRExperMed, ORRExperMed, ARRExperMed] = evalfis(SFExperMed, [ImportanceMedecin, Urgence]);

% IRR est une matrice où chaque ligne correspond à une régle et où les
% colonnes représente les prémisses.
% On calcule chaque degré de déclenchement de chaque règles avec
% comme ET et comme pseudo-implication le min 
declenchementSFExperMed = min(IRRExperMed, [], 2);
 
nbrregleExperMed = length(SFExperMed.rule); % nombre de règles
nbCsqSFExperMed = length(SFExperMed.output.mf); % nombre de classes de sorties
csqSFExperMed = zeros(1,nbCsqSFExperMed); % Initalisation des conséquences 

% Boucle sur les régles : pour chaque conséquences on ne garde que le max 
for i = 1:nbrregleExperMed
    csqSFExperMed(SFExperMed.rule(i).consequent)= max(csqSFExperMed(SFExperMed.rule(i).consequent), declenchementSFExperMed(i));
end

% Affichage des conséquences floues finales
CsqSFExperMedTxt = 'Conséquence SFExperMed = {';
for i = 1:nbCsqSFExperMed
    CsqSFExperMedTxt = strcat(CsqSFExperMedTxt, '(', convertStringsToChars(SFExperMed.output.mf(i).name), ';', num2str(csqSFExperMed(i)), '),');
end 
CsqSFExperMedTxt = strcat(CsqSFExperMedTxt(1:end-1), '}');

disp(CsqSFExperMedTxt);


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Niveau de gravité selon le ressenti + Première expertise médical %%%
%%%%%%%%%%%%%%%%% -> Ampleur de la blessure %%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if Inconscient == 1 % La personne est inconsciente
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% La variable ExperMed étant une sortie de système flou il n'y a pas de
%%% phase de fuzzification (pour cette variable) mais elle doit être
%%% normalisée pour qu'elle puisse être considéré comme des distributions de
%%% possibilité. Tout d'abord on vérifie que la fonction d'appartenance à
%%% comme hauteur une valeur dépassant hmin, si ce n'est pas le cas le
%%% système n'est pas capable de prendre un décision. 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    if max(csqSFExperMed) < hmin
        disp("Le système n'est pas capable de prendre une décision")
        return;
    end 

    normExperMed = csqSFExperMed/max(csqSFExperMed); % Conséquences ExperMed normalisée
    
    nbrregleAmpleur = length(SFAmpleur.rule); % nombre de règles
    nbCsqSFAmpleur = length(SFAmpleur.output.mf); % nombre de classes de sorties
    csqSFAmpleur = zeros(1,nbCsqSFAmpleur); % Initialisation des sorties
    
    % On complète l'IRR à la main en ajoutant l'antécédent ExperMed
    for i = 1:nbrregleAmpleur
        IRRAmpleur(i,1) = normExperMed(SFAmpleur.rule(i).antecedent(1));
    end
  
    
    % Ici le système est particulier car on a qu'une seule entrée (un tableau
    % de règles à une dimension). Chaque classe de sortie de Ampleur active
    % une conséquence différence 
    declenchementSFAmpleur = IRRAmpleur;
    
    % Boucle sur les règles : pour chaque conséquence on ne garde que le max 
    for i = 1:nbrregleAmpleur
        csqSFAmpleur(SFAmpleur.rule(i).consequent)= max(csqSFAmpleur(SFAmpleur.rule(i).consequent), declenchementSFAmpleur(i));
    end
    
    % Affichage des conséquences floues finales
    csqSFAmpleurTxt = 'Conséquence SFAmpleur = {';
    for i = 1:nbCsqSFAmpleur
        csqSFAmpleurTxt = strcat(csqSFAmpleurTxt, '(', convertStringsToChars(SFAmpleur.output.mf(i).name), ';', num2str(csqSFAmpleur(i)), '),');
    end 
    csqSFAmpleurTxt = strcat(csqSFAmpleurTxt(1:end-1), '}');
    
    disp(csqSFAmpleurTxt)

    
else % La personne n'est pas inconsciente
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Les variables ExperMed et GraviteRessentie sont des sorties de systèmes flous 
%%% il n'y a pas de phases de fuzzification (pour cette variable) mais elles doivent être
%%% normalisées pour qu'elles puissent être considéré comme des distributions de
%%% possibilité. Tout d'abord on vérifie que les 2 fonctions d'appartenance
%%% ont comme hauteur une valeur dépassant hmin, si ce n'est pas le cas le
%%% système n'est pas capable de prendre un décision. 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    if max(csqSFExperMed) < hmin || max(csqGraviteRessentie) < hmin
        disp("Le systéme n'est pas capable de prendre une décision")
        return;
    end 

    normExperMed = csqSFExperMed/max(csqSFExperMed); % Conséquence ExperMed normalisée
    normGraviteRessentie = csqGraviteRessentie/max(csqGraviteRessentie); % Conséquence GraviteRessentie normalisé
    
    nbrregleAmpleur = length(SFAmpleur.rule); % nombre de règles
    nbCsqSFAmpleur = length(SFAmpleur.output.mf); % nombre de classes de sorties
    csqSFAmpleur = zeros(1,nbCsqSFAmpleur); % Iniatialisation des conséquences
    
    % On crée l'IRR à la main, boucle sur les régles
    for i = 1:nbrregleAmpleur
        IRRAmpleur(i,1) = normExperMed(SFAmpleur.rule(i).antecedent(1)); 
        IRRAmpleur(i,2) = normGraviteRessentie(SFAmpleur.rule(i).antecedent(2));
    end
    
    % Maintenant que l'on a crée l'IRR à la main on applique le min comme précédemment
    declenchementSFAmpleur = min(IRRAmpleur, [], 2);
    
    % Boucle sur les règles : pour chaque conséquence on ne garde que le max 
    for i = 1:nbrregleAmpleur
        csqSFAmpleur(SFAmpleur.rule(i).consequent)= max(csqSFAmpleur(SFAmpleur.rule(i).consequent), declenchementSFAmpleur(i));
    end
    
    % Affichage des conséquences floues finales
    csqSFAmpleurTxt = 'Conséquence SFAmpleur = {';
    for i = 1:nbCsqSFAmpleur
        csqSFAmpleurTxt = strcat(csqSFAmpleurTxt, '(', convertStringsToChars(SFAmpleur.output.mf(i).name), ';', num2str(csqSFAmpleur(i)), '),');
    end 
    csqSFAmpleurTxt = strcat(csqSFAmpleurTxt(1:end-1), '}');
    
    disp(csqSFAmpleurTxt)
    
end 





%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%% Agitation + temps attendu -> Mal Etre %%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% On utilise evalfis affin de récupérer les données liées à notre système flou
[MalEtre, IRRMalEtre, ORRMalEtre, ARRMalEtre] = evalfis(SFAgitationTemps, [Agite, Attente]);

% IRR est une matrice où chaque lignes correspond à une règle et où les
% colonnes représente les prémisses.
% On calcule chaque degré de déclenchement de chaque règle avec
% comme ET et comme pseudo-implication le min 
declenchementSFMalEtre = min(IRRMalEtre, [], 2);

nbrregleMalEtre = length(SFAgitationTemps.rule); % nombre de règles
nbCsqSFMalEtre = length(SFAgitationTemps.output.mf); % nombre de classes de sorties
csqSFMalEtre = zeros(1,nbCsqSFMalEtre); % Initialisation des conséquences

% Boucle sur les règles : pour chaque conséquences on ne garde que le max 
for i = 1:nbrregleMalEtre
    csqSFMalEtre(SFAgitationTemps.rule(i).consequent)= max(csqSFMalEtre(SFAgitationTemps.rule(i).consequent), declenchementSFMalEtre(i));
end

% Affichage des conséquences floues finales
CsqSFMalEtreTxt = 'Conséquence SFMalEtre = {';
for i = 1:nbCsqSFMalEtre
    CsqSFMalEtreTxt = strcat(CsqSFMalEtreTxt, '(', convertStringsToChars(SFAgitationTemps.output.mf(i).name), ';', num2str(csqSFMalEtre(i)), '),');
end 
CsqSFMalEtreTxt = strcat(CsqSFMalEtreTxt(1:end-1), '}');

disp(CsqSFMalEtreTxt)


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%% Mal Etre + Age -> Circonstances favorisante %%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% La variable MalEtre étant une sortie de système flou il n'y a pas de
%%% phase de fuzzification (pour cette variable) mais elle doit être
%%% normalisée pour qu'elle puisse être considéré comme des distributions de
%%% possibilité. Tout d'abord on vérifie que la fonction d'appartenance a
%%% comme hauteur une valeur dépassant hmin, si ce n'est pas le cas le
%%% système n'est pas capable de prendre un décision. 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if max(csqSFMalEtre) < hmin
    disp("Le systéme n'est pas capable de prendre une décision")
    return;
end 

normCsqMalEtre = csqSFMalEtre/max(csqSFMalEtre); % Conséquence MalEtre normalisée

% On appelle evalfis ici pour fuzzifier l'âge du patient qui n'est pas une
% sortie de système flou précédent 
[CircFav, IRRCircFav, ORRCircFav, ARRCircFav] = evalfis(SFCircFav, [0, Age]);

nbrregleCircFav = length(SFCircFav.rule); % nombre de règles 

% On compléte l'IRR à la main en ajoutant l'antécédent MalEtre
for i = 1:nbrregleCircFav
    IRRCircFav(i,1) = normCsqMalEtre(SFCircFav.rule(i).antecedent(1));
end

% Maintenant que l'on a créé l'IRR à la main on applique le min 
declenchementSFCircFav = min(IRRCircFav, [], 2);

nbrregleCircFac = length(SFCircFav.rule); % nombre de règles
nbCsqSFCircFac = length(SFCircFav.output.mf); % nombre de classes de sorties
csqSFCircFac = zeros(1,nbCsqSFCircFac); % Initialisation des conséquences 

% Boucle sur les régles : pour chaque conséquences on ne garde que le max 
for i = 1:nbrregleCircFac
    csqSFCircFac(SFCircFav.rule(i).consequent)= max(csqSFCircFac(SFCircFav.rule(i).consequent), declenchementSFCircFav(i));
end

% Affichage des conséquences floues finales
CsqSFCircFacTxt = 'Conséquence CircFav = {';
for i = 1:nbCsqSFCircFac
    CsqSFCircFacTxt = strcat(CsqSFCircFacTxt, '(', convertStringsToChars(SFCircFav.output.mf(i).name), ';', num2str(csqSFCircFac(i)), '),');
end 
CsqSFCircFacTxt = strcat(CsqSFCircFacTxt(1:end-1), '}');

disp(CsqSFCircFacTxt) 



%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%% Temps prise en charge + Occupation %%%%%%%%%%%%%%%%%%%
%%%%% -> Disponibilité des services pour le soin considéré%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% On utilise evalfis affin de récupérer les données liées à notre système flou
[Disponibilite, IRRDisponibilite, ORRDisponibilite, ARRDisponibilite] = evalfis(SFTempsDispService, [TempsCharge, Occupation]);

% IRR est une matrice où chaque ligne correspond à une règle et où les
% colonnes représentent les prémisses.
% On calcule chaque degrés de déclenchement de chaque règle avec
% comme ET et comme pseudo-implication le min 
declenchementSFDisponibilite = min(IRRDisponibilite, [], 2);

nbrregleDisponibilite = length(SFTempsDispService.rule); % nombre de règles
nbCsqSFDisponibilite = length(SFTempsDispService.output.mf); % nombre de classes de sorties
csqSFDisponibilite = zeros(1,nbCsqSFDisponibilite); % initialisation des conséquences 

% Boucle sur les règles : pour chaque conséquence on ne garde que le max 
for i = 1:nbrregleDisponibilite
    csqSFDisponibilite(SFTempsDispService.rule(i).consequent)= max(csqSFDisponibilite(SFTempsDispService.rule(i).consequent), declenchementSFDisponibilite(i));
end

% Affichage des conséquences floues finales
CsqSFDisponibiliteTxt = 'Conséquence SFDisponibilite = {';
for i = 1:nbCsqSFDisponibilite
    CsqSFDisponibiliteTxt = strcat(CsqSFDisponibiliteTxt, '(', convertStringsToChars(SFTempsDispService.output.mf(i).name), ';', num2str(csqSFDisponibilite(i)), '),');
end 
CsqSFDisponibiliteTxt = strcat(CsqSFDisponibiliteTxt(1:end-1), '}');

disp(CsqSFDisponibiliteTxt)




%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% CircFav + Disponibilité ->  Possibilité Intervention/Contexte salle d’attente %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Les variables CircFac et Disponibilite sont des sorties de systèmes flous 
%%% il n'y a pas de phases de fuzzification (pour cette variable) mais elles doivent être
%%% normalisées pour qu'elles puissent être considérées comme des distributions de
%%% possibilité. Tout d'abord on vérifie que les 2 fonctions d'appartenance
%%% ont comme hauteur une valeur dépassant hmin, si ce n'est pas le cas le
%%% système n'est pas capable de prendre un décision. 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if max(csqSFCircFac) < hmin || max(csqSFDisponibilite) < hmin 
    disp("Le systéme n'est pas capable de prendre une décision")
    return;
end 

normCircFac = csqSFCircFac/max(csqSFCircFac); % Conséquence CircFac normalisée
normDisponibilite = csqSFDisponibilite/max(csqSFDisponibilite);  % Conséquence Disponibilite normalisée


nbrreglePossibInter = length(SFPossibInter.rule); % nombre de règles
nbCsqSFPossibInter = length(SFPossibInter.output.mf); % nombre de classes de sortie
csqSFPossibInter = zeros(1,nbCsqSFPossibInter); % Initialisation des conséquences 

% On crée l'IRR à la main 
for i = 1:nbrreglePossibInter
    IRRPossibInter(i,1) = normCircFac(SFPossibInter.rule(i).antecedent(1));
    IRRPossibInter(i,2) = normDisponibilite(SFPossibInter.rule(i).antecedent(2));
end

% Maintenant que l'on a créé l'IRR à la main on applique le min 
declenchementSFPossibInter = min(IRRPossibInter, [], 2);

% Boucle sur les régles : pour chaque conséquence on ne garde que le max 
for i = 1:nbrreglePossibInter
    csqSFPossibInter(SFPossibInter.rule(i).consequent)= max(csqSFPossibInter(SFPossibInter.rule(i).consequent), declenchementSFPossibInter(i));
end

% Affichage des conséquences floues finales
csqSFPossibInterTxt = 'Conséquence SFPossibInter = {';
for i = 1:nbCsqSFPossibInter
    csqSFPossibInterTxt = strcat(csqSFPossibInterTxt, '(', convertStringsToChars(SFPossibInter.output.mf(i).name), ';', num2str(csqSFPossibInter(i)), '),');
end 
csqSFPossibInterTxt = strcat(csqSFPossibInterTxt(1:end-1), '}');

disp(csqSFPossibInterTxt)




%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Contrainte de Temps + Importance de la Contrainte -> Imperatif %%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% On utilise evalfis afin de récupérer les données liées à notre système flou
[Imperatif, IRRImperatif, ORRImperatif, ARRImperatif] = evalfis(SFImperatif, [ContrainteTemps, ImportanceContrainte]);

% IRR est une matrice ou chaque ligne correspond à une règle et où les
% colonnes représentent les prémisses.
% On calcule chaque degré de déclenchement de chaque règle avec
% comme ET et comme pseudo-implication le min 
declenchementSFImperatif = min(IRRImperatif, [], 2);
 
nbrregleImperatif = length(SFImperatif.rule); % nombre de règles
nbCsqSFImperatif = length(SFImperatif.output.mf); % nombre de classes de sorties
csqSFImperatif = zeros(1,nbCsqSFImperatif); % Initialisation des conséquences 

% Boucle sur les règles : pour chaque conséquence on ne garde que le max 
for i = 1:nbrregleImperatif
    csqSFImperatif(SFImperatif.rule(i).consequent)= max(csqSFImperatif(SFImperatif.rule(i).consequent), declenchementSFImperatif(i));
end

% Affichage des conséquences floues finales
CsqSFImperatifTxt = 'Conséquence SFImperatif = {';
for i = 1:nbCsqSFImperatif
    CsqSFImperatifTxt = strcat(CsqSFImperatifTxt, '(', convertStringsToChars(SFImperatif.output.mf(i).name), ';', num2str(csqSFImperatif(i)), '),');
end 
CsqSFImperatifTxt = strcat(CsqSFImperatifTxt(1:end-1), '}');

disp(CsqSFImperatifTxt);




%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Imperatif + Importance du métier/vie -> Circonstance personnelles %%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% La variable Imperatif étant une sortie de système flou il n'y a pas de
%%% phase de fuzzification (pour cette variable) mais elle doit être
%%% normalisée pour qu'elle puisse être considérée comme des distributions de
%%% possibilités. Tout d'abord on vérifie que la fonction d'appartenance a
%%% comme hauteur une valeur dépassant hmin, si ce n'est pas le cas le
%%% système n'est pas capable de prendre un décision. 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if max(csqSFImperatif) < hmin
    disp("Le systéme n'est pas capable de prendre une décision")
    return;
end 

normCsqImperatif = csqSFImperatif/max(csqSFImperatif); % Conséquence Imperatif normalisée

% On appelle evalfis ici pour fuzzifié 'l'Importance du métier/vie du patient' qui n'est pas une
% sortie de système flou précédent 
[CircPerso, IRRCircPerso, ORRCircPerso, ARRCircPerso] = evalfis(SFCircPerso, [0, Importance]);
nbrregleCircPerso = length(SFCircPerso.rule);

% On compléte l'IRR à la main en ajoutant l'antécédent Imperatif
for i = 1:nbrregleCircPerso
    IRRCircPerso(i,1) = normCsqImperatif(SFCircPerso.rule(i).antecedent(1));
end

% Maintenant que l'on a créé l'IRR à la main on applique le min 
declenchementSFCircPerso = min(IRRCircPerso, [], 2);

nbrregleCircPerso = length(SFCircPerso.rule); % nombre de régles
nbCsqSFCircPerso = length(SFCircPerso.output.mf); % nombre de classes de sorties
csqSFCircPerso = zeros(1,nbCsqSFCircPerso); % Initialisation des conséquences

% Boucle sur les régles : pour chaque conséquence on ne garde que le max 
for i = 1:nbrregleCircPerso
    csqSFCircPerso(SFCircPerso.rule(i).consequent)= max(csqSFCircPerso(SFCircPerso.rule(i).consequent), declenchementSFCircPerso(i));
end

% Affichage des conséquences floues finales
CsqSFCircPersoTxt = 'Conséquence SFCircPerso = {';
for i = 1:nbCsqSFCircPerso
    CsqSFCircPersoTxt = strcat(CsqSFCircPersoTxt, '(', convertStringsToChars(SFCircPerso.output.mf(i).name), ';', num2str(csqSFCircPerso(i)), '),');
end 
CsqSFCircPersoTxt = strcat(CsqSFCircPersoTxt(1:end-1), '}');

disp(CsqSFCircPersoTxt)





%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Possibilité Intervention + Circonstance personnelles -> Contexte %%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Les variables PossibInter et CircPerso sont des sorties de systèmes flous 
%%% il n'y a pas de phases de fuzzification (pour cette variable) mais elles doivent être
%%% normalisées pour qu'elles puissent être considérées comme des distributions de
%%% possibilités. Tout d'abord on vérifie que les 2 fonctions d'appartenance
%%% ont comme hauteur une valeur dépassant hmin, si ce n'est pas le cas le
%%% système n'est pas capable de prendre un décision. 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if max(csqSFPossibInter) < hmin || max(csqSFCircPerso) < hmin
    disp("Le systéme n'est pas capable de prendre une décision")
    return;
end 

normPossibInter = csqSFPossibInter/max(csqSFPossibInter); % Conséquence PossibInter normalisée
normCircPerso = csqSFCircPerso/max(csqSFCircPerso); % Conséquence CircPerso normalisée


nbrregleContexte = length(SFContexte.rule); % nombre de régles
nbCsqSFContexte = length(SFContexte.output.mf); % nombre de classes de sorties
csqSFContexte = zeros(1,nbCsqSFContexte); % Initialisation des conséquences 

% On crée l'IRR à la main
for i = 1:nbrregleContexte
    IRRContexte(i,1) = normPossibInter(SFContexte.rule(i).antecedent(1));
    IRRContexte(i,2) = normCircPerso(SFContexte.rule(i).antecedent(2));
end

% Maintenant que l'on a crée l'IRR à la main on applique le min 
declenchementSFContexte = min(IRRContexte, [], 2);

% Boucle sur les régles : pour chaque conséquences on ne garde que le max 
for i = 1:nbrregleContexte
    csqSFContexte(SFContexte.rule(i).consequent)= max(csqSFContexte(SFContexte.rule(i).consequent), declenchementSFContexte(i));
end

% Affichage des conséquences floues finales
csqSFContexteTxt = 'Conséquence SFContexte = {';
for i = 1:nbCsqSFContexte
    csqSFContexteTxt = strcat(csqSFContexteTxt, '(', convertStringsToChars(SFContexte.output.mf(i).name), ';', num2str(csqSFContexte(i)), '),');
end 
csqSFContexteTxt = strcat(csqSFContexteTxt(1:end-1), '}');

disp(csqSFContexteTxt)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%% Ampleur de la blessure + Contexte -> Niveau de priorité %%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Les variables Contexte et Ampleur sont des sorties de systèmes flous 
%%% il n'y a pas de phases de fuzzification (pour cette variable) mais elles doivent être
%%% normalisées pour qu'elles puissent être considérées comme des distributions de
%%% possibilités. Tout d'abord on vérifie que les 2 fonctions d'appartenance
%%% ont comme hauteur une valeur dépassant hmin, si ce n'est pas le cas le
%%% système n'est pas capable de prendre un décision. 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if max(csqSFContexte) < hmin || max(csqSFAmpleur) < hmin
    disp("Le systéme n'est pas capable de prendre une décision")
    return;
end 

normAmpleur = csqSFAmpleur/max(csqSFAmpleur); % Conséquence Ampleur normalisée
normSFContexte = csqSFContexte/max(csqSFContexte); % Conséquence Contexte normalisée


nbrreglePriorite = length(SFPriorite.rule); % nombre de règles 
nbCsqSFPriorite = length(SFPriorite.output.mf); % nombre de classes de sorties
csqSFPriorite = zeros(1,nbCsqSFPriorite); % initialisation des conséquences 

% On crée l'IRR
for i = 1:nbrreglePriorite
    IRRPriorite(i,1) = normAmpleur(SFPriorite.rule(i).antecedent(1));
    IRRPriorite(i,2) = normSFContexte(SFPriorite.rule(i).antecedent(2));
end

% Maintenant quel'on a crée l'IRR à la main on applique le min 
declenchementSFPriorite = min(IRRPriorite, [], 2);

% Boucle sur les régles : pour chaque conséquences on ne garde que le max 
for i = 1:nbrreglePriorite
    csqSFPriorite(SFPriorite.rule(i).consequent)= max(csqSFPriorite(SFPriorite.rule(i).consequent), declenchementSFPriorite(i));
end

% Affichage des conséquences floues finales
csqSFPrioriteTxt = 'Conséquence SFPriorite = {';
for i = 1:nbCsqSFPriorite
    csqSFPrioriteTxt = strcat(csqSFPrioriteTxt, '(', convertStringsToChars(SFPriorite.output.mf(i).name), ';', num2str(csqSFPriorite(i)), '),');
end 
csqSFPrioriteTxt = strcat(csqSFPrioriteTxt(1:end-1), '}');

disp(csqSFPrioriteTxt)

%%%%%%%%%% Obtention du Scoring :

Conseq = [0 20 40 60 80 100];

%%%%%%% On choisit ZZ-2 pour défuzzifier la sortie afin de se rapprocher de
%%%%%%% façon plus importante des conséquence de plus haut degré que la méthode du barycentre
Score = (sum(Conseq.*(csqSFPriorite.^2)))/(sum(csqSFPriorite.^2));

% Si le système a résussie à prendre une décision on affiche le ré   sultat

fprintf("\nVoici le score final : %f\n",Score)

