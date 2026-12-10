SET SEARCH_PATH TO did, public;

/*
scan_didsontxt.sql
AttentiON il faut avoir lancé scan_didson.R
et integration_bd.R (pour intégrer les fichiers excel)
ATTENTION TRAVAILLER SUR UNE COPIE LOCALE. LES CHANGEMNTS DE LA BASE HISTORIQUE
SE SONT FAITS AVEC L'INTERFACE GRAPHIQUE !!!!!!!!
NE PAS CHANGER LES DONNEES HISTORIQUES

POUR MODIFIER LES DONNEES UTILISER DIDSON2.odb dans le dossier workspace/p/didson. Cette interface fonctionne mais attentiON avec l'ascenseur.... 
RESTER CLIQUE POUR N'ENVOYER QU'UNE COMMANDE
*/
STOP ERROR IF ALL LAUNCHED YOU DONT WANT TO DO THAT





--SELECT * FROM t_didsonfiles_dsf;
--SELECT * FROM did.t_poissonsfiletemp_psf;
-- vérificatiON qu'il n'y a pas eu deux enregistrements dans la base
/*
NETTOYAGE SI BUG DANS IMPORT FICHIER DSF 
*/
/*
DELETE FROM did.t_poissonfile_psf WHERE psf_drr_id in 
(SELECT drr_id FROM t_didsonreadresult_drr
	WHERE drr_dsf_id in (SELECT dsf_id FROM t_didsonfiles_dsf where
			dsf_season='2025-2026')
	);

DELETE  FROM t_didsonreadresult_drr
	WHERE drr_dsf_id in (SELECT dsf_id FROM t_didsonfiles_dsf where
			dsf_season='2025-2026');
	
DELETE  FROM t_didsonread_dsr
	WHERE dsr_dsf_id in (SELECT dsf_id FROM t_didsonfiles_dsf where
      dsf_season='2024-2025'); 
      
DELETE  FROM t_didsonfiles_dsf
	where
      dsf_season='2024-2025';
*/






-- ATTENTION THE CONTENT OF FILE t_arisfiletemp_asft MIGHT BE WRONG IF THE BOX APPEND TO EXISTING FILE HAS BEEN MARKED
-- BUT THE NAME IS TAKEN FROM THE HEAD OF THE text file line 6 so this should not be a problem
ALTER TABLE did.t_arisfiletemp_asft ADD CONSTRAINT c_pk_dsft_id PRIMARY KEY (dsft_id);



-- changements spécifiques à l'import 2013"
/*
UPDATE t_arisfiletemp_asft SET 
	dsft_filename= substring(dsft_filename,1,16)||'0'||substring(dsft_filename,18,10) 
	WHERE substring(dsft_filename,17,1)='1';--30
*/
-- corrections pre contrainte 2019
/*
 * 
UPDATE did.t_arisfiletemp_asft SET (dsft_filename,dsft_id)=('2019-12-15_023000_HF','FC_CSOT_2019-12-15_023000_HF') 
WHERE dsft_id='FC_CSOT_2019-12-15_020000_HF'
AND dsft_upstream=2; --1
 */

-- vérificatiON que le fichier dsf est déjà dans la base
-- la requête qui suit doit renvoyer zéro lignes 
SELECT * FROM t_didsonfiles_dsf 
      FULL OUTER JOIN t_arisfiletemp_asft 
      ON dsf_filename=asft_filename WHERE dsf_id IS NULL; -- doit renvoyer zero lignes
-- vérificatiON que les poissons n'ont pas été rentrés les uns à la suite des autres
SELECT * FROM did.t_poissonsfiletemp_psf WHERE psf_file>1; -- doit renvoyer zero lignes

/*
BEGin;
UPDATE did.t_poissonsfiletemp_psf SET psf_file =1 WHERE psf_file>1;
UPDATE did.t_arisfiletemp_asft SET dsft_filename='2019-01-26_040000_HF' WHERE dsft_filename='2019-01-26_040001_HF'; --1
COMMIT; 
*/
SELECT * FROM did.t_arisfiletemp_asft; -- doit renvoyer les lignes avec l'année en cours (ou les lignes supplémentaires à ajouter)

/* corrections 2016
SELECT * FROM t_didsonfiles_dsf WHERE dsf_season='2015-2016' ORDER BY dsf_timeinit ;
SELECT dsf_incl,dsf_depth FROM t_didsonfiles_dsf  WHERE dsf_timeinit>'2016-04-27 16:00:00';
UPDATE t_didsonfiles_dsf  SET (dsf_incl,dsf_depth)=(-7,0) WHERE dsf_timeinit>='2016-04-27 16:00:00'; --159
SELECT dsf_timeinit, dsf_incl,dsf_depth FROM t_didsonfiles_dsf  WHERE dsf_season='2015-2016'  AND dsf_position='volet';
UPDATE t_didsonfiles_dsf SET dsf_incl=-7 WHERE dsf_season='2015-2016'  AND dsf_position='volet';
*/


/* 
corrections 2017
UPDATE t_arisfiletemp_asft SET dsft_filename='2017-04-04_183000_HF' WHERE  dsft_filename='2017-04-04_183001_HF'

*/
-- pour vérifier jointure (il doit y avoir des lignes complètes et d'autres non)
SELECT * FROM t_didsonfiles_dsf 
FULL OUTER JOIN t_arisfiletemp_asft ON dsf_filename=asft_filename
WHERE dsf_season IS NULL
ORDER BY dsf_timeinit;

/*runnonce IGNORE ME
ALTER TABLE did.t_didsonfiles_dsf ADD COLUMN dsf_season character varying(30);
UPDATE did.t_didsonfiles_dsf SET dsf_season='2012-2013' WHERE  dsf_timeinit>='2012-09-01 00:00:00' AND dsf_timeinit<='2013-05-01 00:00:00';
UPDATE did.t_didsonfiles_dsf SET dsf_season='2013-2014' WHERE  dsf_timeinit>='2013-09-01 00:00:00' AND dsf_timeinit<='2014-05-01 00:00:00';
UPDATE did.t_didsonfiles_dsf SET dsf_season='2014-2015' WHERE  dsf_timeinit>='2014-09-01 00:00:00' AND dsf_timeinit<='2015-05-01 00:00:00';
SELECT * FROM did.t_didsonfiles_dsf  WHERE dsf_season IS NULL;
ALTER TABLE did.t_didsonfiles_dsf ADD COLUMN dsf_mois integer;
*/

/* runonce
ALTER TABLE did.t_didsonreadresult_drr ADD CONSTRAINT c_pk_drr_id primary key (drr_id);
ALTER TABLE t_didsonreadresult_drr ADD CONSTRAINT c_fk_drr_dsf_id foreign key (drr_dsf_id) references did.t_didsonfiles_dsf(dsf_id);
ALTER TABLE t_didsonreadresult_drr ADD CONSTRAINT c_fk_drr_dsr_id foreign key (drr_dsr_id) references did.t_didsonread_dsr(dsr_id);
ALTER TABLE t_didsonread_dsr ADD COLUMN dsr_csotismin boolean;
DROP TABLE if exists t_didsonreadresult_drr;
ALTER TABLE t_arisfiletemp_asft rename to t_didsonreadresult_drr;
ALTER TABLE t_didsonreadresult_drr rename column dsft_id to drr_id;
ALTER TABLE t_didsonreadresult_drr rename column "dsft_unknown" to drr_unknown;
ALTER TABLE t_didsonreadresult_drr rename column dsft_downstream to drr_downstream;
ALTER TABLE t_didsonreadresult_drr rename column dsft_upstream to drr_upstream;
ALTER TABLE t_didsonreadresult_drr rename column dsft_totalfish to drr_totalfish;
ALTER TABLE t_didsonreadresult_drr rename column dsft_windowend_m to drr_windowend_m;
ALTER TABLE t_didsonreadresult_drr rename column dsft_windowstart_m to drr_windowstart_m;
ALTER TABLE t_didsonreadresult_drr rename column dsft_csotminthreshold_db to drr_csotminthreshold_db;
ALTER TABLE t_didsonreadresult_drr rename column "dsft_csotmincluster_cm2" to drr_csotmincluster_cm2;
ALTER TABLE t_didsonreadresult_drr rename column dsft_threshold_db to drr_threshold_db;
ALTER TABLE t_didsonreadresult_drr rename column dsft_intensity_db to drr_intensity_db;
ALTER TABLE t_didsonreadresult_drr rename column dsft_editorid to drr_editorid;
ALTER TABLE t_didsonreadresult_drr rename column dsft_countfilename to drr_countfilename;
ALTER TABLE t_didsonreadresult_drr rename column dsft_upstreammotiON to drr_upstreammotion;
ALTER TABLE t_didsonreadresult_drr rename column dsft_end to drr_end;
ALTER TABLE t_didsonreadresult_drr rename column dsft_start to drr_start;
ALTER TABLE t_didsonreadresult_drr rename column dsft_date to drr_date;
ALTER TABLE t_didsonreadresult_drr rename column dsft_path to drr_path;
ALTER TABLE t_didsonreadresult_drr rename column dsft_filename to drr_filename;
ALTER TABLE t_didsonreadresult_drr ADD COLUMN drr_dsf_id integer;
ALTER TABLE t_didsonreadresult_drr ADD COLUMN drr_dsr_id integer;

create table t_poissonfile_psf AS SELECT * FROM t_poissonsfiletemp_psf --2541
ALTER TABLE t_poissonfile_psf rename column psf_id to psf_drr_id;
ALTER TABLE t_poissonfile_psf ADD COLUMN psf_id serial primary key;
ALTER TABLE did.t_poissonfile_psf ADD CONSTRAINT c_fk_psf_drr_id foreign key (psf_drr_id) references did.t_didsonreadresult_drr(drr_id);

*/


/*
 * Problème d'arrondi sur les horodates en 2022
 * 
 */
SELECT * FROM did.t_didsonfiles_dsf WHERE dsf_timeinit !=
 date_trunc('second', dsf_timeinit + INTERVAL '0.5' SECOND)

 /*
UPDATE did.t_didsonfiles_dsf SET dsf_timeinit= date_trunc('second', dsf_timeinit + INTERVAL '0.5'SECOND) 
WHERE  dsf_timeinit>='2021-09-01 00:00:00' 
AND dsf_timeinit<='2022-05-01 00:00:00';
*/

*/
-- mise à jour du champ dsf_season
--SELECT * FROM did.t_didsonfiles_dsf WHERE dsf_season IS NULL;
select 
          dsf_timeinit,
         (cast(dsf_timeinit as timestamptz) at time zone 'GMT' at time zone 'UTC')::timestamptz,
         (cast(dsf_timeinit as timestamptz) at time zone 'GMT')::timestamptz 
         from temp_dsf LIMIT 1;


SELECT * FROM did.t_didsonfiles_dsf WHERE dsf_season='2019-2020';
SELECT * FROM did.t_didsonfiles_dsf WHERE dsf_season='2017-2018';
SELECT * FROM did.t_didsonfiles_dsf WHERE dsf_season='2020-2021';
SELECT * FROM did.t_didsonfiles_dsf WHERE dsf_season='2021-2022';
SELECT * FROM did.t_didsonfiles_dsf WHERE dsf_season='2023-2024';
SELECT * FROM did.t_didsonfiles_dsf WHERE dsf_season='2024-2025';
SELECT * FROM did.t_didsonfiles_dsf WHERE dsf_season='2025-2026';
UPDATE did.t_didsonfiles_dsf SET dsf_season='2015-2016' WHERE  dsf_timeinit>='2015-09-01 00:00:00' AND dsf_timeinit<='2016-05-01 00:00:00'; --10608
UPDATE did.t_didsonfiles_dsf SET dsf_season='2016-2017' WHERE  dsf_timeinit>='2016-09-01 00:00:00' AND dsf_timeinit<='2017-05-01 00:00:00'; --9277
UPDATE did.t_didsonfiles_dsf SET dsf_season='2017-2018' WHERE  dsf_timeinit>='2017-09-01 00:00:00' AND dsf_timeinit<='2018-05-01 00:00:00'; --5784
UPDATE did.t_didsonfiles_dsf SET dsf_season='2018-2019' WHERE  dsf_timeinit>='2018-09-01 00:00:00' AND dsf_timeinit<='2019-05-01 00:00:00'; --7602
UPDATE did.t_didsonfiles_dsf SET dsf_season='2019-2020' WHERE  dsf_timeinit>='2019-09-01 00:00:00' AND dsf_timeinit<='2020-05-01 00:00:00'; --9551
UPDATE did.t_didsonfiles_dsf SET dsf_season='2020-2021' WHERE  dsf_timeinit>='2020-09-01 00:00:00' AND dsf_timeinit<='2021-05-01 00:00:00'; --10175
UPDATE did.t_didsonfiles_dsf SET dsf_season='2021-2022' WHERE  dsf_timeinit>='2021-09-01 00:00:00' AND dsf_timeinit<='2022-05-01 00:00:00'; --9993
UPDATE did.t_didsonfiles_dsf SET dsf_season='2022-2023' WHERE  dsf_timeinit>='2022-09-01 00:00:00' AND dsf_timeinit<='2023-05-02 00:00:00'; --8367
UPDATE did.t_didsonfiles_dsf SET dsf_season='2023-2024' WHERE  dsf_timeinit>='2023-09-01 00:00:00' AND dsf_timeinit<='2024-05-02 00:00:00'; --9469
UPDATE did.t_didsonfiles_dsf SET dsf_season='2024-2025' WHERE  dsf_timeinit>='2024-09-01 00:00:00' AND dsf_timeinit<='2025-05-02 00:00:00'; --9889
UPDATE did.t_didsonfiles_dsf SET dsf_season='2025-2026' WHERE  dsf_timeinit>='2025-09-01 00:00:00' AND dsf_timeinit<='2026-05-02 00:00:00'; --8683
UPDATE did.t_didsonfiles_dsf SET dsf_season='2025-2026' WHERE  dsf_timeinit>='2025-09-01 00:00:00' AND dsf_timeinit<='2026-05-02 00:00:00'; --8683
UPDATE did.t_didsonfiles_dsf SET dsf_sonar='Aris' WHERE  dsf_season='2025-2026'; -- On a mise le didson mais il n'a pas marché et il n'y a pas eu de lectures

UPDATE did.t_didsonfiles_dsf SET dsf_filename =  REPLACE(dsf_filename, '_HF', '')  WHERE  dsf_season='2025-2026';  --8683


UPDATE did.t_didsonfiles_dsf SET dsf_mois =EXTRACT(month FROM dsf_timeinit);--109909  Insertion des données des tables temporaires 
-- verif qu'elles sont déjà dedans (avant DELETE)


SELECT * FROM did.t_didsonfiles_dsf 
JOIN did. t_didsonread_dsr ON dsr_dsf_id = dsf_id
WHERE  dsf_season='2025-2026';

-- verif qu'elles sont déjà dedans (avant DELETE) : doit ne rien renvoyer
SELECT * FROM t_poissonfile_psf WHERE psf_drr_id in
(SELECT psf_id FROM t_poissonsfiletemp_psf);

-- A ne lancer que pour les données supplémentaires (intégrées après coup... changement de nom de table)
SELECT * FROM t_poissonfile_psf WHERE psf_drr_id in
(SELECT psf_id FROM t_poissonsfiletemppb_psf);

-- suppressions au cas ou il y aurait déjà eu des imports
DELETE FROM t_poissonfile_psf WHERE psf_drr_id in
(SELECT psf_id FROM t_poissonsfiletemp_psf);--851


DELETE FROM t_didsonreadresult_drr WHERE drr_id in
(SELECT asft_id FROM t_arisfiletemp_asft) ;--364


SELECT * FROM did.t_arisfiletemp_asft WHERE asft_id = 'FCe_2025-11-14_230000_ID_';


/*
INSERTION DES RESULTATS DES TABLES TEMPORAIRES DANS LA BASE
*/

INSERT INTO t_didsonreadresult_drr(
drr_id,drr_unknown,drr_downstream,drr_upstream,drr_totalfish,drr_windowend_m,
drr_windowstart_m,drr_threshold_db,
drr_intensity_db,drr_editorid,drr_countfilename,drr_end,drr_start,
drr_date,drr_path,drr_filename, drr_watertemperature
) SELECT 
asft_id,asft_unknown,asft_downstream,asft_upstream,asft_totalfish,asft_windowend,
asft_windowstart,asft_threshold,
asft_intensity,asft_editorid,asft_countfilename,asft_end,asft_start,
asft_date,asft_path,asft_filename, asft_watertemperature
 FROM 
did.t_arisfiletemp_asft;--1323 # 2014 902 2015 951 2016 1421 2017 477 2018 (+34+4+38(jour) 2018) 848 2019 690 2020 985 2021 811 2022 780 2023 903 2024 910 2025 418 2025-2026(aris)




-- !!!! a ne lancer que pour les données supplémentaires
INSERT INTO t_didsonreadresult_drr(
drr_id,drr_unknown,drr_downstream,drr_upstream,drr_totalfish,drr_windowend_m,
drr_windowstart_m,drr_csotminthreshold_db,drr_csotmincluster_cm2,drr_threshold_db,
drr_intensity_db,drr_editorid,drr_countfilename,drr_upstreammotion,drr_end,drr_start,
drr_date,drr_path,drr_filename, drr_sonar, drr_watertemperature
) SELECT 
asft_id,asft_unknown,asft_downstream,asft_upstream,asft_totalfish,asft_windowend,
asft_windowstart,asft_threshold_db,
asft_intensity_db,asft_editorid,asft_countfilename,asft_upstreammotion,asft_end,asft_start,
asft_date,asft_path,asft_filename, 'aris',  asft_watertemperature
 FROM 
did.t_arisfiletemppb_asft
--WHERE dsft_id !='FC_CSOT_2023-01-28_000000_HF_P1049';
 --2 (2019) 20(2022)



INSERT INTO t_poissonfile_psf
(psf_drr_id,psf_comment,psf_n,psf_q,psf_move,psf_motion,psf_species,psf_roll,psf_tilt,
psf_pan,psf_longitude_unit,psf_longitude4,psf_longitude3,psf_longitude2,psf_longitude1,
psf_latitude_unit,psf_latitude4,psf_latitude3,psf_latitude2,psf_latitude1,psf_date,psf_time,
psf_aspect,psf_ldr,psf_dr_cm,psf_l_cm,psf_theta,psf_radius_m,psf_dir,psf_frame,psf_total,psf_file)
 SELECT 
 psf_id,psf_comment,psf_n,psf_q,psf_move,psf_motion,psf_species,psf_roll,psf_tilt,
psf_pan,psf_longitude_unit,psf_longitude4,psf_longitude3,psf_longitude2,psf_longitude1,
psf_latitude_unit,psf_latitude4,psf_latitude3,psf_latitude2,psf_latitude1,psf_date,psf_time,
psf_aspect,psf_ldr,psf_dr_cm,psf_l_cm,psf_theta,psf_radius_m,psf_dir,psf_frame,psf_total,psf_file
 FROM did.t_poissonsfiletemp_psf;--3429 --1972 -- 2303 --4744 --2031 --1314 (+44+4+87(jour) 2018) 1742 2019 1432 2020 2044 2021 1942 2022 2429 2023 2079 2024 1920 2025 997 (2025-2026 aris)

 
 
 
-- a ne lancer que pour les données supplémentaires
INSERT INTO t_poissonfile_psf
(psf_drr_id,psf_comment,psf_n,psf_q,psf_move,psf_motion,psf_species,psf_roll,psf_tilt,
psf_pan,psf_longitude_unit,psf_longitude4,psf_longitude3,psf_longitude2,psf_longitude1,
psf_latitude_unit,psf_latitude4,psf_latitude3,psf_latitude2,psf_latitude1,psf_date,psf_time,
psf_aspect,psf_ldr,psf_dr_cm,psf_l_cm,psf_theta,psf_radius_m,psf_dir,psf_frame,psf_total,psf_file)
 SELECT 
 psf_id,psf_comment,psf_n,psf_q,psf_move,psf_motion,psf_species,psf_roll,psf_tilt,
psf_pan,psf_longitude_unit,psf_longitude4,psf_longitude3,psf_longitude2,psf_longitude1,
psf_latitude_unit,psf_latitude4,psf_latitude3,psf_latitude2,psf_latitude1,psf_date,psf_time,
psf_aspect,psf_ldr,psf_dr_cm,psf_l_cm,psf_theta,psf_radius_m,psf_dir,psf_frame,psf_total,psf_file
 FROM did.t_poissonsfiletemppb_psf; --3 (2019) 66(2022)

/*
Attention si le nombre de lignes renvoyé est indentique à l'année dernière, 
tu as oublié t'intégrer le fichier t_didsonfile_dsf il faut lancer le programme
integration_bd.R en vérifiant que les identifiants sqldf de connexion pointent bien vers la bonne base
*/

 --- UPDATE did.t_didsonfiles_dsf as dsf SET dsf_filename =  replace(dsf_filename, '_HF', '') WHERE dsf_season = '2025-2026'; -- 8683


 
SELECT count(*) FROM t_didsonfiles_dsf  dsf JOIN  t_didsonread_dsr dsr ON dsr_dsf_id = dsf_id
JOIN t_didsonreadresult_drr drr ON drr_filename=dsf_filename;  --1322 --2455 -- 3518 --4940 -5660 --6195 --6234--7082 -- 7774 -- 8759 --9570 -- 10372 --11290 --12651 (2025-2026 aris)

SELECT count(*) FROM t_didsonfiles_dsf  dsf JOIN  t_didsonread_dsr dsr ON dsr_dsf_id = dsf_id
JOIN t_didsonreadresult_drr drr ON drr_filename=dsf_filename
WHERE dsf_season = '2025-2026'; --452

/*
##################################
creation des drr_dsf_id : ON joint les fichiers texte de lecture didson aux fichiers de la base
##################################

##########################
RECHERCHE DES FICHIERS DOUBLES
sera règlé plus loin par la fixatiON d'un csotismin
donc ne pas s'affoler sur cette requete ON traite ce cas plus loin
###########################
*/
SELECT * FROM (
SELECT dsf_id,dsf_season, dsf_timeinit,dsr_csotismin, dsr_id,drr_id,drr_dsf_id,drr_dsr_id,dsr_reader,dsr_csotdb, drr_threshold_db,dsr_eelplus,dsr_eelminus,drr_totalfish,drr_upstream,drr_downstream,drr_filename,
count (*) OVER (PARTITION BY drr_id) AS countdrr,
count (*) OVER (PARTITION BY dsr_id) AS countdsr 
FROM   t_didsonfiles_dsf  dsf 
JOIN  t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
JOIN t_didsonreadresult_drr drr ON drr_filename=dsf_filename
ORDER BY countdsr, dsf_id desc) sub
WHERE dsf_season='2024-2025'
and countdrr>1
; --128 2015 4 2016 8 2017 44 2018 0 2019 0 2020 0 2021 0 2022 4 2023 32 2024 0 2025 0 2026


/*
2016
Après avoir travaillé je sais que les fichiers poissON sont que pour les csot 2.1 pour le cas suivant
UPDATE t_didsonread_dsr SET dsr_csotismin=TRUE WHERE dsr_id=35182;
UPDATE t_didsonread_dsr SET dsr_csotismin=TRUE WHERE dsr_id=35030;

*/
/*
##########################
MISE A JOUR DES LIENS
cette procédure ne devrait plus être aussi fastidieuse une fois que seront renseignés les utilisateurs dans les lectures
des fichiers didson.
###########################
*/
-- ci dessous certains fichiers n'ont pas encore le drr_dsr_id renseigné. Ca se fait ci dessous là c'est pour voir
SELECT * FROM t_didsonreadresult_drr WHERE drr_dsr_id IS NULL;--1037 2015 1421 2016 849 2019 811 2022

recherche des fichiers avec plusieurs lecteurs
le script donne un count drr et un count dsr
normalement une double lecture correspond à 4 lignes 

SELECT * FROM (
SELECT dsf_id,dsr_id,dsr_csotismin,drr_id,drr_dsf_id,drr_dsr_id,dsr_reader,dsr_csotdb, drr_threshold_db,dsr_eelplus,dsr_eelminus,drr_totalfish,drr_upstream,drr_downstream,drr_filename,
count (*) OVER (PARTITION BY drr_id) AS countdrr,
count (*) OVER (PARTITION BY dsr_id) AS countdsr 
FROM   t_didsonfiles_dsf  dsf 
JOIN  t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
JOIN t_didsonreadresult_drr drr ON drr_filename=dsf_filename
WHERE dsf_season='2020-2021'
ORDER BY countdsr, dsf_id desc) toto
WHERE countdsr>1 or countdrr>1;

/* 
Le fait d'avoir plusieurs fichiers pose évidemment des problèmes de jointure
Ci dessous une requete sans trop d'intérêt qui donne les problèmes
Il y en a beaucoup qui ne sont pas bons, mais le champ drr_totalfish ne semble pas très bien renseigné !
Il peut y avoir par exemple des lamproies et des silures.
C'est corrigé plus loin
*/

SELECT drr_id,dsr_eelplus, dsr_eelminus,dsr_eelplus-dsr_eelminus AS total,drr_totalfish,drr_upstream,drr_downstream
FROM t_didsonfiles_dsf  dsf JOIN  t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
JOIN t_didsonreadresult_drr drr ON drr_filename=dsf_filename
WHERE drr_totalfish!=(dsr_eelplus-dsr_eelminus)
AND dsf_season='2025-2026'
ORDER BY drr_id; --319  -- 12 2016-2017 --5 2017-2018 --6 2018-2019 --5 2019-2020 --17 2020-2021 13 2021-2022 98 2022-2023 195 2023-2024 127 2024_2025 120 2025_2026


/*
Etape 0 mise a jour des dsf_id....
Clé primaire sur drr_id, à partir du nom du ficher drr_filename
*/

--UPDATE t_didsonreadresult_drr SET drr_dsr_id=NULL;

WITH dsf_drr AS 
  (
  SELECT dsf_id,drr_id FROM   t_didsonfiles_dsf  dsf 
  JOIN t_didsonreadresult_drr drr ON drr_filename=dsf_filename
  AND dsf_season='2025-2026'
  )
UPDATE t_didsonreadresult_drr SET drr_dsf_id=dsf_drr.dsf_id FROM dsf_drr
WHERE dsf_drr.drr_id=t_didsonreadresult_drr.drr_id 
AND drr_dsf_id IS NULL
;--1306	--2205 -- 3182 --5  --1420 (2016) --716 (2017) --477 2018 (+34 +4 + 38 2018) 848 2019 -- 690 + 2 2020 833 2022 
-- 902 2023 909 2024-2025 418 2025-2026

/*
MISE A JOUR DES dsr_id
Etape 1 recherche des relations 1 a 1
Il n'est pas possible de mettre un partitiON by dans une clause WHERE d'ou la requête un peu compliquée
comptage des dsf_id, et SELECTiON de ceux ou il n'y a qu'un dsf_id
!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
ATTENTION METTRE A JOUR LA DATE (SAISON)!
!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

*/



UPDATE t_didsonreadresult_drr SET (drr_dsr_id, drr_dsf_id)=(dsr_id, dsf_id) FROM 
(
	SELECT dsf_id, dsf_filename, dsr_id, drr_id FROM  t_didsonfiles_dsf  dsf 
	JOIN  t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
	JOIN t_didsonreadresult_drr drr ON drr_filename=dsf_filename
	WHERE dsf_id in (
	SELECT dsf_id FROM (
	SELECT dsf_id,
	count (*) OVER (PARTITION BY drr_id)
	FROM   t_didsonfiles_dsf  dsf 	JOIN  t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
					JOIN t_didsonreadresult_drr drr ON drr_filename=dsf_filename
					WHERE dsf_season='2025-2026')sub
	WHERE count=1)
) uqr	
WHERE uqr.drr_id=t_didsonreadresult_drr.drr_id 
AND drr_dsr_id IS NULL
;
--1095	--868 --1418(2016) -- 712 (2017) --456 (2018) (+33 +4 + 37 2018) 847 2019 690 +2  
-- 2020 985 2021 811 2022 778 (+20) 2023 885 (2024) 909 (2025) 384 (2026)






/*
Etape 2 recherche des relations 1 a 1

*/

		
-- On met drr_csotminthreshold_db pour les nuls
UPDATE t_didsonreadresult_drr SET drr_csotminthreshold_db = 0 
WHERE drr_csotminthreshold_db IS NULL AND
	drr_id in (
	SELECT drr_id FROM t_didsonfiles_dsf 
	JOIN t_didsonreadresult_drr ON drr_dsf_id=dsf_id 
	WHERE dsf_season='2025-2026'
	); --98 --3 -- 67 --37 (2016) --36 (2017) --26 3(2018) -- 8 2 2020 0 2021 29 2022 1 2023 29 2024 2 2025 384 2026


-- Fichiers qui ne sont toujours pas rattaché	(pas de drr_dsf_id) la jointure doit renvoyer deux lectures pour un meme filename.
-- En 2025-2026 c'est tous des fichiers comme ça C:\ArisData\FCe_2025-12-07_213000_ID_.txt

SELECT *  FROM   t_didsonfiles_dsf 
JOIN  t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
JOIN t_didsonreadresult_drr drr ON (drr_filename)=(dsf_filename)
WHERE drr_dsr_id IS NULL
AND dsf_season='2025-2026'
ORDER BY dsf_id; --2 (2016) 3 (2017) 21 (2018) 0 (2019) 0 (2020) 0 (2021) 0 (2022) 1 (0)(2023) 0 (2025) 68 (2026)

-- En 2026 j'ai 68 lignes avec des fichiers qui ont deux entrées en drr (et une seule en dsr .... c'est un problème il faut que je recrée des lignes)
-- on retrouve ci dessous en comptant les lignes

SELECT dsf_id, dsf_filename, dsr_id, drr_id FROM  t_didsonfiles_dsf  dsf 
  JOIN  t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
  JOIN t_didsonreadresult_drr drr ON drr_filename=dsf_filename
  WHERE dsf_id in (
  SELECT dsf_id FROM (
  SELECT dsf_id,
  count (*) OVER (PARTITION BY drr_id)
  FROM   t_didsonfiles_dsf  dsf   JOIN  t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
          JOIN t_didsonreadresult_drr drr ON drr_filename=dsf_filename
          WHERE dsf_season='2025-2026') sub
  WHERE count> 1); -- 68 lignrd pour lesquelles j'ai deux lectures dans dsr et un fichier dans dsr, 
  -- je joins le nom qui est sur la feuille excel.



/*
Etape 3
Uitilisation du nom pour faire une jointure sur le nom du fichier dsf_filename = drr_filename = 2025-12-07_213000
Et sur le drr_id reconstitué à partir du lecteur les fichiers comme ça : FCe_2025-12-07_213000_ID_ n'auront pas de jointure
*/

-- Je reconstitue le nom du fi
WITH sub AS (
SELECT dsf_id,
dsr_id,
drr_id,
'FCe_'|| drr_filename || '_ID_' || lower(dsr_reader) AS filename,
drr_dsr_id,
dsr_reader,
dsr_csotdb,
dsr_csotismin, 
drr_csotminthreshold_db,
dsr_eelplus,
dsr_eelminus,
drr_totalfish,
drr_upstream,
drr_downstream,
drr_filename,
count (*) OVER (PARTITION BY drr_id) AS countdrr,
count (*) OVER (PARTITION BY dsr_id) AS countdsr FROM   t_didsonfiles_dsf  dsf 
JOIN  t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
JOIN t_didsonreadresult_drr drr ON (drr_filename)=(dsf_filename)
AND 'FCe_'|| drr_filename || '_ID_' || lower(dsr_reader) = drr_id
WHERE drr_dsr_id IS NULL
AND dsf_season='2025-2026'
)
UPDATE t_didsonreadresult_drr SET drr_dsr_id=dsr_id FROM sub
WHERE sub.drr_id = t_didsonreadresult_drr.drr_id
AND countdrr = 1; --29


-- A ce stade j'en ai règlé mais pas la totalité
-- En utilisant le tableau ci dessous mettre à jour les drr_id qui finissent sans nom d'utilisateur
-- leur mettre soit brice soit gérard, ça génère le script de correction collé pour 2026 en dessous.

SELECT dsf_id,
dsr_id,
drr_id,
'FCe_'|| drr_filename || '_ID_' || lower(dsr_reader) AS filename,
drr_dsr_id,
dsr_reader,
dsr_csotdb,
dsr_csotismin, 
drr_csotminthreshold_db,
dsr_eelplus,
dsr_eelminus,
drr_totalfish,
drr_upstream,
drr_downstream,
drr_filename,
count (*) OVER (PARTITION BY drr_id) AS countdrr,
count (*) OVER (PARTITION BY dsr_id) AS countdsr FROM   t_didsonfiles_dsf  dsf 
JOIN  t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
JOIN t_didsonreadresult_drr drr ON (drr_filename)=(dsf_filename)
--AND 'FCe_'|| drr_filename || '_ID_' || lower(dsr_reader) = drr_id
WHERE drr_dsr_id IS NULL
AND dsf_season='2025-2026'

-- J'ai des majuscules (Gerard au lieu de gerard) et des champs vides
-- Je commence par Gerard


/*
 2026 ----------------------------------------
*/
/*
UPDATE did.t_didsonreadresult_drr
  SET drr_id='FCe_2025-12-07_213000_ID_brice'
  WHERE drr_id='FCe_2025-12-07_213000_ID_';
UPDATE did.t_didsonreadresult_drr
  SET drr_id='FCe_2025-12-07_220000_ID_brice'
  WHERE drr_id='FCe_2025-12-07_220000_ID_';
UPDATE did.t_didsonreadresult_drr
  SET drr_id='FCe_2025-12-19_200000_ID_brice'
  WHERE drr_id='FCe_2025-12-19_200000_ID_';
UPDATE did.t_didsonreadresult_drr
  SET drr_id='FCe_2025-12-22_220000_ID_brice'
  WHERE drr_id='FCe_2025-12-22_220000_ID_';

WITH sub AS (
SELECT dsf_id,
dsr_id,
drr_id,
'FCe_'|| drr_filename || '_ID_' || lower(dsr_reader) AS filename,
drr_dsr_id,
dsr_reader,
dsr_csotdb,
dsr_csotismin, 
drr_csotminthreshold_db,
dsr_eelplus,
dsr_eelminus,
drr_totalfish,
drr_upstream,
drr_downstream,
drr_filename,
count (*) OVER (PARTITION BY drr_id) AS countdrr,
count (*) OVER (PARTITION BY dsr_id) AS countdsr FROM   t_didsonfiles_dsf  dsf 
JOIN  t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
JOIN t_didsonreadresult_drr drr ON (drr_filename)=(dsf_filename)
AND 'FCe_'|| drr_filename || '_ID_' || lower(dsr_reader) = drr_id
WHERE drr_dsr_id IS NULL
AND dsf_season='2025-2026'
)
UPDATE t_didsonreadresult_drr SET drr_dsr_id=dsr_id FROM sub
WHERE sub.drr_id = t_didsonreadresult_drr.drr_id
AND countdrr = 1; --4
*/

-- vérification


SELECT * FROM t_didsonreadresult_drr WHERE drr_dsr_id IS NULL ORDER BY drr_dsf_id; --27  1 2017 24 2018  --0 2019 --0 2020 --0 2021 --0 2023 12 2024 7 2025 => 0 2025



/*
Etape 5

*/

SELECT * FROM  t_didsonfiles_dsf  dsf JOIN  t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id WHERE 
dsf_id in 
(SELECT drr_dsf_id FROM t_didsonreadresult_drr WHERE drr_dsr_id IS NULL )
AND dsf_season='2025-2026';--0 --0 2016 --0 2017 --0 2018 --0 2020 --0 2021 --0 2023 22 2024 0 2025 0 2026




/*
DEDOUBLONNAGE : SELECTION DES FICHIERS AVEC MEILLEUR CSOT
*/


 -- ON COMMENCE PAR METTRE FALSE A TOUT LE MONDE (NE JAMAIS MODIFIER LES ANNEES PRECEDENTES !!!)

UPDATE t_didsonread_dsr SET dsr_csotismin=FALSE WHERE dsr_id in
(SELECT dsr_id FROM t_didsonfiles_dsf 
JOIN t_didsonread_dsr ON dsr_dsf_id=dsf_id 
WHERE dsf_season='2025-2026'
); 
--4200 --3110 (2016) 1780 (2017) 2161 2018 3366 2019 2402 2020 3594 2021 4201 2022 3194 2023 3194 2024 3009 2025 3213 2026 1471



 -- CEUX POUR LESQUELS IL N'Y A QU'UNE SEULE LECTURE SON MIN
 
UPDATE t_didsonread_dsr SET dsr_csotismin=TRUE WHERE dsr_id in (
SELECT dsr_id from(
	SELECT count (*) OVER (PARTITION BY dsf_id) c,
	dsr_id from
	t_didsonfiles_dsf  dsf 	
	JOIN  t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
	 WHERE dsf_season='2025-2026'
	ORDER BY dsr_id) sub
WHERE c=1); 
--3557 -6814 -- 9723 lignes pour lesquelles il n'y a qu'une valeur --3072 (2016) 
--1767 (2017) -- 2110 2018 --3364 (2019) --2402 (2020) -- 3597 (2021) -- 4021 (2022) 3192 (2023) 2987 (2023-2024) 3213  (2024-2025) 1437 (2025-2026)



-- This year, arbitrarily, I decide that Gérard is the right reader....

UPDATE t_didsonread_dsr SET dsr_csotismin=TRUE WHERE dsr_id in 
(
  SELECT dsr_id FROM (
    SELECT count (*) OVER (PARTITION BY dsf_id) c,
    dsr_id,
     dsr_reader from
    t_didsonfiles_dsf  dsf  
    JOIN  t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
     WHERE dsf_season='2025-2026'
    ORDER BY dsr_id) sub
  WHERE c=2 AND dsr_reader = 'Gerard'
) -- 17


UPDATE t_didsonread_dsr SET dsr_csotismin=FALSE WHERE dsr_id in 
(
  SELECT dsr_id FROM (
    SELECT count (*) OVER (PARTITION BY dsf_id) c,
    dsr_id,
     dsr_reader from
    t_didsonfiles_dsf  dsf  
    JOIN  t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
     WHERE dsf_season='2025-2026'
    ORDER BY dsr_id) sub
  WHERE c=2 AND dsr_reader = 'Brice'
) -- 17

SELECT * FROM 
 t_didsonfiles_dsf  dsf  
    JOIN  t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
    WHERE dsf_season='2025-2026'
    AND dsr_csotismin IS NULL; --0




/*
Vérification de l'espèce pour les lamproies
*/

SELECT count(*), psf_species FROM t_poissonfile_psf GROUP BY psf_species;

select * from t_poissonfile_psf  where psf_species ='0.00'

/*
26127 2038
460 2238
860 Unknown
3135  2014
*/


UPDATE t_poissonfile_psf SET psf_species='2038' WHERE psf_species='Unknown'; -- 860 


/*
RECHERCHE D'INCOHERENCES ENTRE LE FICHIERS TEXTE POISSONS ET LE FICHIER DE LA BASE
*/




SELECT count(*) FROM t_didsonfiles_dsf  dsf 	JOIN  t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
					JOIN t_didsonreadresult_drr drr ON 	drr_dsr_id=dsr_id;
					--2117 --4629 (2016) --5345 (2017) --5860 (2018) --6746 (2019)  --7438 (2020) 
					--8423 (2021) --9234 (2022) --10033 (2023) -- 10924 (2024) 11846 (2025) 12264 (2026)



					
/*
CORRECTIONS D'ERREURS DE CODAGE
*/		


SELECT psf_move, count(*) FROM  t_didsonfiles_dsf  dsf  
 JOIN t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
 JOIN t_didsonreadresult_drr drr ON  drr_dsr_id=dsr_id
 JOIN did.t_poissonfile_psf ON psf_drr_id = drr_id
 WHERE dsf_season = '2025-2026'
 GROUP BY psf_move ; -- In out is replaced by Down and Up
 
 SELECT psf_motion, count(*)  FROM  t_didsonfiles_dsf  dsf  
   JOIN t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
   JOIN t_didsonreadresult_drr drr ON  drr_dsr_id=dsr_id
   JOIN did.t_poissonfile_psf ON psf_drr_id = drr_id
   WHERE dsf_season = '2025-2026'
   GROUP BY psf_motion ;
 
SELECT distinct psf_comment FROM  t_didsonfiles_dsf  dsf  
   JOIN t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
   JOIN t_didsonreadresult_drr drr ON  drr_dsr_id=dsr_id
   JOIN did.t_poissonfile_psf ON psf_drr_id = drr_id
   WHERE dsf_season = '2025-2026'
-- ATTENTION NE PAS HESITER A CORRIGER LES Mo:Out

   
/* 2026
UPDATE did.t_poissonfile_psf SET psf_comment=(SELECT regexp_replace(psf_comment, 'Inb', 'In')) WHERE psf_comment ='Inb'; --1
*/

-- normalement il ne doit y avoir que deux catégories....
SELECT count(*), psf_dir FROM did.t_poissonfile_psf group by psf_dir;
UPDATE did.t_poissonfile_psf SET psf_dir='Dn' WHERE psf_dir = 'Down'; --262
UPDATE did.t_poissonfile_psf SET psf_dir='Dn' WHERE psf_move = 'Down';--147
UPDATE did.t_poissonfile_psf SET psf_dir='Up' WHERE psf_move = 'Up'; --359

-- SELECT * FROM did.t_poissonfile_psf ;
SELECT psf_move,psf_id FROM did.t_poissonfile_psf WHERE psf_comment like '%Mo:Out%' AND psf_move='<-->';--0
UPDATE did.t_poissonfile_psf SET psf_move='Out' WHERE psf_comment like '%Mo:Out%' AND psf_move='<-->';  --67
SELECT count(*), psf_move FROM did.t_poissonfile_psf WHERE psf_comment like '%Mo:Out%' GROUP BY psf_move ; -- In
UPDATE did.t_poissonfile_psf SET psf_move='InOut' WHERE psf_comment like '%Mo:Out%' AND psf_move IN ('In', 'Up', 'Down'); --5735
--SELECT * FROM did.t_poissonfile_psf WHERE psf_move='InOut';
--SELECT * FROM t_poissonfile_psf WHERE psf_comment like '%contre%';-- contre courant deux lignes
--UPDATE t_poissonfile_psf SET psf_motion='Hanging' WHERE psf_comment like '%contre%';
SELECT * FROM did.t_didsonfiles_dsf  dsf 	JOIN  did.t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
				JOIN did.t_didsonreadresult_drr drr ON 	drr_dsr_id=dsr_id
				JOIN did.t_poissonfile_psf ON psf_drr_id=drr_id
				WHERE psf_species!='2014';--27447 lignes


/*
PROBLEMES D'ADEQUATION ENTRE LE windowstart du DRR et le distance_start du fichier
*/
SELECT dsf_distancestart,drr_windowstart_m,dsf_incl,psf_tilt FROM did.t_didsonfiles_dsf  dsf 	JOIN  did.t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
		JOIN did.t_didsonreadresult_drr drr ON 	drr_dsr_id=dsr_id
		JOIN did.t_poissonfile_psf ON psf_drr_id=drr_id
		WHERE psf_species!='2014'
		AND drr_windowstart_m!=dsf_distancestart; --exactement inverse... 44 lignes 0lignes 2014 0 lignes 2015
		-- 0 lignes 2016 0 lignes 2017 0 lignes 2018 0 lignes 2019 0 2020 0 2021 0 2022 0 2023 0 2024 0 2025
		-- 2026 it's no longer exactly the same
		
SELECT dsf_distancestart,drr_windowstart_m,dsf_incl,psf_tilt FROM did.t_didsonfiles_dsf  dsf  JOIN  did.t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
    JOIN did.t_didsonreadresult_drr drr ON  drr_dsr_id=dsr_id
    JOIN did.t_poissonfile_psf ON psf_drr_id=drr_id
    WHERE psf_species!='2014'
    AND drr_windowstart_m-dsf_distancestart>0.2; -- 0
/*
PROBLEMES D'ADEQUATION ENTRE LES dates du DRR et la date du fichier
*/		
SELECT psf_id, dsf_timeinit, 
    date(dsf_timeinit),
    psf_date, 
    psf_time 
    FROM did.t_didsonfiles_dsf  dsf 	JOIN  did.t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
		JOIN did.t_didsonreadresult_drr drr ON 	drr_dsr_id=dsr_id
		JOIN did.t_poissonfile_psf ON psf_drr_id=drr_id
		WHERE psf_species!='2014'
		AND date(dsf_timeinit)::text!=psf_date; 
		-- deux lignes en 2012 0 lignes 0 lignes(2017) 7 lignes 2018 mais le lendemain... 
		--0 2019 0 2020 0 2021 109 2022 (pb arrondi de dates) 0 2023 0 (2023-2024)
    -- correction manuelle 2022-12-01 17:49:13 psf_id 81107 (décalage de ligne)
    -- correction manuelle 2024-03-17 00:00:00 psf_id 85166 (décalage de ligne)
    -- correction manuelle  (déclage) 2025
/*UPDATE did.t_poissonfile_psf
  SET psf_longitude1='W',psf_tilt=-7.0,psf_longitude2='000',psf_roll=0.0,psf_date='2025-01-10',psf_longitude_unit='m',psf_longitude4='0.0000',psf_total=1.0,psf_ldr='0.0',psf_dir='Dn',psf_longitude3='d',psf_radius_m=11.02,psf_aspect='-nan(ind)',psf_pan=-10.0,psf_frame=4039.0,psf_latitude_unit='m',psf_latitude1='N',psf_latitude3='d',psf_l_cm=95.0,psf_theta=3.7,psf_latitude2='000',psf_latitude4='0.000000',psf_time='02:46:56',psf_dr_cm=0.0
  WHERE psf_id=88853
*/



   --SELECT * FROM did.t_poissonfile_psf WHERE psf_id = 85166
   SELECT *
    FROM did.t_didsonfiles_dsf  dsf   JOIN  did.t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
    JOIN did.t_didsonreadresult_drr drr ON  drr_dsr_id=dsr_id
    JOIN did.t_poissonfile_psf ON psf_drr_id=drr_id
    WHERE psf_species!='2014'
    AND date(dsf_timeinit)::text!=psf_date; -- 0 lignes après le changement en 2023-2024 0 2024-2025

/*  
-- En 2023 - 2024 j'ai 18 lignes qui font chier, ou la date ne correspond plus au fichier du didson (décalage).
--  J'arrive à les identifier avec la requete ci-dessous, dsf_timeinit > newtime evite aussi les problèmes d'arrondi.

  WITH settime AS (
  SELECT (substring(dsf_filename,1,10)||' '||substring(dsf_filename,12,2)||':'||substring(dsf_filename,14,2)||':'||substring(dsf_filename,16,2))::timestamp AS newtime, * 
    FROM did.t_didsonfiles_dsf WHERE dsf_season='2023-2024')
    SELECT * FROM settime WHERE dsf_timeinit > newtime AND dsf_id >=238954
    ORDER BY dsf_timeinit
    
  WITH settime AS (
  SELECT (substring(dsf_filename,1,10)||' '||substring(dsf_filename,12,2)||':'||substring(dsf_filename,14,2)||':'||substring(dsf_filename,16,2))::timestamp AS newtime, * 
    FROM did.t_didsonfiles_dsf WHERE dsf_season='2023-2024'),
  tochange AS (  
  SELECT 
  dsf_id,
  newtime AS new_dsf_timeinit,
  newtime + (30 * interval '1 minute') AS new_dsf_timeend,
  dsf_timeinit,
  dsf_timeend
  FROM settime WHERE dsf_timeinit > newtime AND dsf_id >=238954
   ORDER BY dsf_timeinit)
  UPDATE did.t_didsonfiles_dsf SET 
  dsf_timeinit = new_dsf_timeinit,
  dsf_timeend = new_dsf_timeend
  FROM tochange WHERE tochange.dsf_id = t_didsonfiles_dsf.dsf_id; --18
  
  
  


  
*/    

/*
PROBLEMES D'ADEQUATION ENTRE LES horodates du DRR et l'horodate du fichier

*/	
    

    
SELECT
    dsf_timeinit,
    dsf_timeend,
    dsf_filename,
    psf_date,
    psf_time,
    (psf_date||' '||psf_time)::timestamp AT time ZONE 'Europe/Paris' AS drr_timestamp,     
    drr_filename,
    drr_path,
    psf_drr_id 
    FROM did.t_didsonfiles_dsf  dsf 	
		JOIN  did.t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
		JOIN did.t_didsonreadresult_drr drr ON 	drr_dsr_id=dsr_id
		JOIN did.t_poissonfile_psf ON psf_drr_id=drr_id
		WHERE psf_species!='2014'
		AND date_trunc('minute', (psf_date||' '||psf_time)::timestamp AT time ZONE 'Europe/Paris') < dsf_timeinit
		or date_trunc('minute', (psf_date||' '||psf_time)::timestamp AT time ZONE 'Europe/Paris') > dsf_timeend
		ORDER BY dsf_filename; -- 0 (après correction) 2020  --0 2021 --0 2022 0 (2023-2024 après correction) 

		

/*
VérificatiON et recalcul des nombres de Up et Down dans psf => drr => dsr
ATTENTION drr_upstream correspond au nombre de poissons totaux, y compris les lamproies
IL PEUT ETRE DIFFERENT DE DRR_EELPLUS
Ci DESSOUS ON RECOMPTE LES ANGUILLES DU FICHIER POISSON ET ON MET LES DONNEES
DANS LA TABLE DU DESSUS (DRR)
*/


/*
PREMIERE ETAPE : VERIF DES FICHIERS TOTAUX
IL s'AGIT DE L'ENSMBLE DES POISSONS, LAMPROIES ET ANGUILLES
*/
--SELECT * FROM t_poissonfile_psf;
SELECT distinct on(psf_dir) psf_dir FROM t_poissonfile_psf;
--UPDATE t_poissonfile_psf SET psf_dir='Dn' WHERE psf_dir='??';--2 -- 0 2016 --0 2017 
--UPDATE t_poissonfile_psf SET psf_dir='Up' WHERE psf_dir='UP'; --2 2022

/*
 * 2023
 *
 *   SELECT * FROM t_poissonfile_psf WHERE psf_dir='158' => correction manuelle du meme poisson  qu'avant décalage de lignes FC_CSOT_2022-12-01_173000_HF_P1106
 */


with countfromdsf as(				
	SELECT case when up.psf_drr_id IS not NULL then	up.psf_drr_id
	else dn.psf_drr_id end AS psf_drr_id, -- il faut que je récupère l'id, 
	--et si je prends la ligne dn alors que c'est up je n'ai plus rien, 
	--donc je regarde que je n'ai pas une case vide, et si c'est le cas c'est un dn
	up, 
	dn FROM (
	SELECT  psf_drr_id, count(*) AS up  FROM t_poissonfile_psf WHERE psf_dir='Up'  group by   psf_drr_id, psf_dir) up
	FULL OUTER join
	(SELECT  psf_drr_id, count(*) AS dn FROM t_poissonfile_psf WHERE psf_dir='Dn' group by   psf_drr_id, psf_dir) dn
	ON up.psf_drr_id=dn.psf_drr_id
	)
SELECT * FROM countfromdsf FULL OUTER JOIN t_didsonreadresult_drr drr ON psf_drr_id=drr_id
WHERE drr_upstream!=up; -- Il faut modifier les entrées si des lignes exsitent --0 2016 
--0 2017 --0 2018  --0 2019 2=>0 (2020) 0 2021 -- 2 (2022) 0 (2023-2024) 4=>0 2025



with countfromdsf as(				
SELECT case when up.psf_drr_id IS not NULL then	up.psf_drr_id
	else dn.psf_drr_id end AS psf_drr_id,
	up, 
	dn FROM (
SELECT  psf_drr_id, count(*) AS up  FROM t_poissonfile_psf WHERE psf_dir='Up' group by   psf_drr_id, psf_dir) up
FULL OUTER join
(SELECT  psf_drr_id, count(*) AS dn FROM t_poissonfile_psf WHERE psf_dir='Dn'  group by   psf_drr_id, psf_dir) dn
ON up.psf_drr_id=dn.psf_drr_id)
SELECT * FROM countfromdsf FULL OUTER JOIN t_didsonreadresult_drr drr ON psf_drr_id=drr_id
WHERE drr_downstream!=dn; --0 pas de problème  (2016 un problème en avril 2015) 
--0 2017 0 2020 -- 0 2021 -- 0 2022 --0 2023-2024 --0 2024-2025


/* 2016
UPDATE t_didsonreadresult_drr SET drr_downstream=1 WHERE drr_id='FC_CSOT_2015-04-13_083000_HF_P1703';
*/

/*
DEUXIEME ETAPE : VERIF DES COMPTAGES D'ANGUILLE (ETAPE D'APRES)
NE PAS LANCER LORS DU PREMIER TRAITEMENT (les comptages sont générés ci-dessous)
*/

with countfromdsf as(				
	SELECT case when up.psf_drr_id IS not NULL then	up.psf_drr_id
	else dn.psf_drr_id end AS psf_drr_id, -- il faut que je récupère l'id, 
	--et si je prends la ligne dn alors que c'est up je n'ai plus rien, 
	--donc je regarde que je n'ai pas une case vide, et si c'est le cas c'est un dn
	up, 
	dn FROM (
	SELECT  psf_drr_id, count(*) AS up  FROM t_poissonfile_psf WHERE psf_dir='Up' AND psf_species='2038' group by   psf_drr_id, psf_dir) up
	FULL OUTER join
	(SELECT  psf_drr_id, count(*) AS dn FROM t_poissonfile_psf WHERE psf_dir='Dn'AND psf_species='2038' group by   psf_drr_id, psf_dir) dn
	ON up.psf_drr_id=dn.psf_drr_id
	)
SELECT * FROM countfromdsf FULL OUTER JOIN t_didsonreadresult_drr drr ON psf_drr_id=drr_id
WHERE drr_eelplus!=up; -- Il faut modifier les entrées si des lignes exsitent



with countfromdsf as(				
SELECT case when up.psf_drr_id IS not NULL then	up.psf_drr_id
	else dn.psf_drr_id end AS psf_drr_id,
	up, 
	dn FROM (
SELECT  psf_drr_id, count(*) AS up  FROM t_poissonfile_psf WHERE psf_dir='Up' AND psf_species='2038' group by   psf_drr_id, psf_dir) up
FULL OUTER join
(SELECT  psf_drr_id, count(*) AS dn FROM t_poissonfile_psf WHERE psf_dir='Dn' AND psf_species='2038'  group by   psf_drr_id, psf_dir) dn
ON up.psf_drr_id=dn.psf_drr_id)
SELECT * FROM countfromdsf FULL OUTER JOIN t_didsonreadresult_drr drr ON psf_drr_id=drr_id
WHERE drr_eelminus!=dn; --0 pas de problème



-- il faut rajouter une colonne pour le comptage d'anguilles seulement

/* RUNONCE
ALTER TABLE t_didsonreadresult_drr ADD COLUMN drr_eelplus numeric;
ALTER TABLE t_didsonreadresult_drr ADD COLUMN drr_eelminus numeric;
UPDATE t_didsonreadresult_drr SET drr_eelplus =0;
UPDATE t_didsonreadresult_drr SET drr_eelminus=0;
*/

--je passe par une table temporaire
DROP TABLE IF EXISTS tempcountfromdsf;

CREATE TABLE tempcountfromdsf AS (
  SELECT
    CASE
      WHEN up.psf_drr_id IS NOT NULL THEN up.psf_drr_id
      ELSE dn.psf_drr_id
    END AS psf_drr_id,
    up,
    dn
  FROM
    (
      SELECT
        psf_drr_id,
        count(*) AS up
      FROM
        t_poissonfile_psf
      WHERE
        psf_dir = 'Up'
        AND psf_species = '2038'
      GROUP BY
        psf_drr_id,
        psf_dir
    ) up
  FULL OUTER JOIN
(
      SELECT
        psf_drr_id,
        count(*) AS dn
      FROM
        t_poissonfile_psf
      WHERE
        psf_dir = 'Dn'
        AND psf_species = '2038'
      GROUP BY
        psf_drr_id,
        psf_dir
    ) dn
ON
    up.psf_drr_id = dn.psf_drr_id
);--1272 -- 3090 --5114 (2017) 5628 (2018) 6514 (2019) 7202 (2020) 8182 (2021) 
-- 8989 (2022) 10508 (2023-2024) 11342 (2024-2025)
-- SELECT * FROM tempcountfromdsf;

SELECT * FROM  tempcountfromdsf
  WHERE psf_drr_id in 
  (SELECT drr_id FROM t_didsonfiles_dsf 
  JOIN t_didsonread_dsr ON dsr_dsf_id=dsf_id 
  JOIN t_didsonreadresult_drr ON drr_dsr_id = dsr_id
  WHERE dsf_season='2025-2026')


-- On commence par remettre à zéro
UPDATE t_didsonreadresult_drr SET drr_eelplus =0 WHERE drr_dsr_id in 
	(SELECT dsr_id FROM t_didsonfiles_dsf JOIN t_didsonread_dsr ON dsr_dsf_id=dsf_id 
	WHERE dsf_season='2025-2026'); 
	--1420 (2016) --716 2017 -- 553 (2018) --848 (2019) 692 (2020) 8182 (2021)
	-- 811 (2022) 902 (2023-2024) 910 (2024-2025)
	
-- ci dessous il peut y avoir moins de lignes, correspond aux lamproies
UPDATE t_didsonreadresult_drr SET drr_eelplus= up 
	FROM tempcountfromdsf
	WHERE psf_drr_id=drr_id
	AND drr_dsr_id in 
	(SELECT dsr_id FROM t_didsonfiles_dsf JOIN t_didsonread_dsr ON dsr_dsf_id=dsf_id 
	WHERE dsf_season='2025-2026');
	--1381 (2016) => 1336 après changement lamproies 714 2017 552 (2018) 848 (2019) 
	-- 6891 (2020) 981 (2021) 807 (2022) 768 (2023-2024) 834 (2024-2025)
	
UPDATE t_didsonreadresult_drr SET drr_eelminus=0 WHERE drr_dsr_id in 
	(SELECT dsr_id FROM t_didsonfiles_dsf JOIN t_didsonread_dsr ON dsr_dsf_id=dsf_id 
	WHERE dsf_season='2025-2026'); 
	-- 1420 (2016) 716 (2017) 553 (2018) 848 (2019) 
	-- 692 (2020) 985 (2021) 811 (2022) 902 (2023-2024) 910 (2024-2025)
	
UPDATE t_didsonreadresult_drr SET drr_eelminus= dn 
	FROM tempcountfromdsf
	WHERE psf_drr_id=drr_id AND drr_dsr_id in 
	(SELECT dsr_id FROM t_didsonfiles_dsf JOIN t_didsonread_dsr ON dsr_dsf_id=dsf_id 
	WHERE dsf_season='2025-2026'); 
	--1336 (2016) 714 552 (2018) 848 (2019) 
	--691 (2020) 980 (2021) 811 (2022) 761 (2023) 768 (2024) 834 (2025)
	
UPDATE t_didsonreadresult_drr SET drr_eelminus=0 WHERE drr_eelminus IS NULL AND drr_dsr_id in 
	(SELECT dsr_id FROM t_didsonfiles_dsf JOIN t_didsonread_dsr ON dsr_dsf_id=dsf_id 
	WHERE dsf_season='2025-2026');
	--1062 --1062 --991 (2016) --477 (2017) 479(2018) 636 (2019)
	-- 632 (2020) 807 (2021) 659 (2022) 728 (2023-2024)  684 (2024-2025) 
	
UPDATE t_didsonreadresult_drr SET drr_eelplus=0 WHERE drr_eelplus IS NULL AND drr_dsr_id in 
	(SELECT dsr_id FROM t_didsonfiles_dsf JOIN t_didsonread_dsr ON dsr_dsf_id=dsf_id 
	WHERE dsf_season='2025-2026');
	
	--115--187 --93 (2016) -- 83 (2017) -- 25 (2018) 109 (2019) 
	--32 (2020) 98 (2021) 90 (2022) 19 (2023-2024) 69 (2024-2025)


	

	
	
SELECT dsf_id,
dsf_timeinit, 
dsf_filename, 
dsf_season,
dsr_eelplus+dsr_eelminus-drr_eelplus-drr_eelminus  AS diff, 
dsr_eelplus,
drr_eelplus,
dsr_eelminus,
drr_eelminus FROM 
t_didsonfiles_dsf join
t_didsonread_dsr  ON dsr_dsf_id=dsf_id 
JOIN 
t_didsonreadresult_drr ON drr_dsr_id=dsr_id
WHERE dsr_eelplus+dsr_eelminus-drr_eelplus-drr_eelminus!=0
AND dsr_csotismin
ORDER BY dsf_timeinit; -- 0 2026


SELECT dsf_id, dsr_id,  dsr_csotismin, drr_id, dsf_timeinit, dsf_filename,
dsr_eelplus+dsr_eelminus-drr_eelplus-drr_eelminus  AS diff, 
dsr_eelplus,drr_eelplus,dsr_eelminus,drr_eelminus FROM 
t_didsonfiles_dsf join
t_didsonread_dsr  ON dsr_dsf_id=dsf_id 
LEFT JOIN 
t_didsonreadresult_drr ON drr_dsr_id=dsr_id
WHERE dsr_eelplus>0 AND drr_eelplus IS NULL
AND NOT dsr_pertefichiertxt
AND (dsf_season='2025-2026' )
ORDER BY dsf_timeinit; -- 0 2026





SELECT dsf_timeinit, dsf_filename, dsr_eelplus+dsr_eelminus-drr_eelplus-drr_eelminus  AS diff, dsr_id,drr_id, 
dsr_eelplus,drr_eelplus,dsr_eelminus,drr_eelminus FROM 
t_didsonfiles_dsf join
t_didsonread_dsr  ON dsr_dsf_id=dsf_id 
LEFT JOIN 
t_didsonreadresult_drr ON drr_dsr_id=dsr_id
WHERE dsr_eelplus+dsr_eelminus>0 AND drr_eelminus IS NULL
AND dsf_season='2025-2026'
AND NOT dsr_pertefichiertxt
ORDER BY dsf_timeinit; -- 0 2026



-- RECHERCHE DES INCOHERENCES ENTRE LES COMPTES DSR ET DRR
-- LES CORRECTIONS SONT FAITES SUR L'INTERFACE GRAPHIQUE


SELECT * from(
SELECT dsf_id,drr_dsf_id,drr_dsr_id,drr_id,dsr_csotismin,dsr_eelplus, dsr_eelminus,dsr_eelplus-dsr_eelminus AS dsr_total,
drr_upstream,drr_downstream,drr_eelplus, drr_eelminus,drr_eelplus-drr_eelminus AS drr_total
FROM t_didsonfiles_dsf join
t_didsonread_dsr  ON dsr_dsf_id=dsf_id 
LEFT JOIN t_didsonreadresult_drr drr ON drr_dsr_id=dsr_id) sub
WHERE drr_total!=dsr_total; 

-- 0 2026



/* 
il manque les fichiers pour lesquels il y a des comptages mais pas de correspondance
je passe par un LEFT join il ne doit y avoir que des fichiers de 2012
*/

SELECT * from(
SELECT dsf_filename, dsf_season,dsf_id, drr_dsr_id,drr_id,dsr_csotismin,dsr_eelplus, dsr_eelminus, COALESCE(dsr_eelplus,0)-COALESCE(dsr_eelminus,0) AS dsr_total,
drr_upstream,drr_downstream,drr_eelplus, drr_eelminus,COALESCE(drr_eelplus,0)-COALESCE(drr_eelminus,0) AS drr_total
FROM t_didsonfiles_dsf join
t_didsonread_dsr  ON dsr_dsf_id=dsf_id 
LEFT JOIN t_didsonreadresult_drr drr ON drr_dsr_id=dsr_id) sub
WHERE dsr_total>0 AND drr_total IS NULL
AND dsr_csotismin;

--0 2026


-- ENSEMBLE DES POISSONS COMPTES (DANS LES TABLES POISSONS (DRR)) DANS LES FICHIERS CORRESPONDANT A CSOTISMIN
SELECT dsf_season,sum(drr_eelplus)+sum(drr_eelminus) count FROM t_didsonfiles_dsf 
	JOIN t_didsonread_dsr ON dsr_dsf_id=dsf_id
	LEFT JOIN t_didsonreadresult_drr
	ON drr_dsr_id=dsr_id
	--WHERE dsr_csotismin
    --AND dsr_pertefichiertxt IS FALSE
	group by dsf_season
	ORDER BY dsf_season; 
/*
2012-2013 2615 2726 (2025)
2013-2014 1999 2012  (2025)
2014-2015 1937 2007  (2025)
2015-2016 4071 ->3809 (2017) > 3808 (2021)
2016-2017 2020  2023
2017-2018 1425  1439
2018-2019 1739=> 1736
2019-2020	1434 
2020-2021 1985 
2021-2022 1937 
2022-2023 1582
2023-2024 1690 1648 1691 (2025)
2024-2025 1747
2025-2026 860
*/
-- ENSEMBLE DES POISSONS COMPTES (DANS LES TABLES POISSONS (DRR)) Y COMPRIS LES COMPTAGES MULTIPLES
SELECT dsf_season,sum(drr_eelplus)+sum(drr_eelminus) FROM t_didsonfiles_dsf 
	LEFT JOIN t_didsonread_dsr ON dsr_dsf_id=dsf_id  
	LEFT JOIN t_didsonreadresult_drr ON drr_dsr_id=dsr_id
	group by dsf_season
	ORDER BY dsf_season;  --2729 --1938 --2006(comptés deux fois par brice et gérard) --2152
/*
"2012-2013";2726
"2013-2014";2012
"2014-2015";2007
"2015-2016";4071 => 3809 => 3808
"2016-2017";2023
"2017-2018";1439
"2018-2019";1739 => 1736 
"2019-2020"	1434
2020-2021 1985
2021-2022 1937
2022-2023 1582 => 1648 => 1582 (2025)
2023-2024 1690 => 1691 (2025) 
2024-2025 1690 => 1747 (2025) 
2025-2026 860
*/
-- ENSEMBLE DES POISSONS COMPTES (DANS LES TABLES EXCEL (DSR)) Y COMPRIS LES COMPTAGES MULTIPLES
-- ET AUSSI AVANT QU'ON PASSE EN LAMPROIES
SELECT dsf_season,sum(dsr_eelplus) + sum(dsr_eelminus) 
FROM  t_didsonfiles_dsf 
	LEFT JOIN t_didsonread_dsr ON dsr_dsf_id=dsf_id
	group by dsf_season
	ORDER BY dsf_season; 
/*
"2012-2013";3070
"2013-2014";2012
"2014-2015";2007 
"2015-2016";4079 (reste 4079 car je  n'ai pas modifié les DSR) 3817 (2017) 3816 (2021)
"2016-2017";2023
"2017-2018";1352==>1441
"2018-2019";1739==>1736
"2019-2020";1434
2020-2021 1985
2021-2022 1937
2022-2023 1582
2023-2024 1691 1694 (2025)
2024-2025  1747 (2025)
2025-2026 860
*/



-- ENSEMBLE DES POISSONS COMPTES (DANS LES TABLES EXCEL (DSR)) POUR LES CSOTISMIN
SELECT dsf_season,sum(dsr_eelplus) + sum(dsr_eelminus) 
FROM  t_didsonfiles_dsf 
	LEFT JOIN t_didsonread_dsr ON dsr_dsf_id=dsf_id
	WHERE dsr_csotismin
	AND dsr_pertefichiertxt IS FALSE
	group by dsf_season
	ORDER BY dsf_season;  
/*
dsf_season;count
2012-2013;2615 2586 (2025)
2013-2014;1999 1984 (2025)
2014-2015;1937 1937 (2025)
2015-2016;3808
2016-2017;2020 2020 (2025)
2017-2018;1338 => 1425 1425 (2025)
2018-2019;1739 ==> 1736 
2019-2020;1434 
2020-2021 1985
2021-2022 1937
2022-2023 1581 1581 (2025)
2023-2024 1685 1691 (2025)
2024-2025 1747 (2025)
2025-2026 735

*/

-- ENSEMBLE DES lignes du fichier poisson correspondant à CSOTISMIN
SELECT dsf_season,count(*) 
FROM  t_didsonfiles_dsf 
	JOIN t_didsonread_dsr ON dsr_dsf_id=dsf_id
	JOIN t_didsonreadresult_drr ON drr_dsr_id=dsr_id
	JOIN t_poissonfile_psf ON psf_drr_id=drr_id
	WHERE dsr_csotismin
	AND dsr_pertefichiertxt IS FALSE
	AND psf_species='2038'
	group by dsf_season
	ORDER BY dsf_season; 
/*
"2012-2013";2615 (2025) 2586
"2013-2014";1999 (2025) 1984
"2014-2015";1937 (2025) 1937
"2015-2016";4071->3809=> 3808
"2016-2017";2020 (2025) 2020
"2017-2018";1338 => 1425 (2025) 1425
"2018-2019";1739 =>1736
"2019-2020";1434
2020-2021 1985
2021-2022 1937
2022-2023 1581 (2025) 1581
2023-2024 1685 (2025) 1691
2024-2025 1747 (2025)
2025-2026 735
*/

/* ci dessous la requête est lancée pour permettre de voir les jours ou il n'y a pas le même nombre
de données
A lancer lors le programme plante avec
Error:  chunk 3 (label = d3ej) 
Error : nrow(dddp) == sum(colSums(ddde[, c("drr_eelplus", "drr_eelminus")],  .... n'est pas TRUE
*/

SELECT sub1.dsf_timeinit, dsf_id, count_psf, count_dsr from(
  SELECT dsf_timeinit , dsf_id, count(*)  AS count_psf
  FROM  t_didsonfiles_dsf 
  	JOIN t_didsonread_dsr ON dsr_dsf_id=dsf_id
  	JOIN t_didsonreadresult_drr ON drr_dsr_id=dsr_id
  	JOIN t_poissonfile_psf ON psf_drr_id=drr_id
  	WHERE dsr_csotismin 
  	AND dsr_pertefichiertxt IS FALSE
  	AND psf_species='2038'
  	group by dsf_timeinit, dsf_id) sub1
LEFT JOIN (
  SELECT dsf_timeinit,sum(dsr_eelplus) + sum(dsr_eelminus) AS count_dsr
  FROM  t_didsonfiles_dsf 
  	LEFT JOIN t_didsonread_dsr ON dsr_dsf_id=dsf_id
  	WHERE dsr_csotismin
  	AND dsr_pertefichiertxt IS FALSE
  	group by dsf_timeinit )sub2
ON sub1.dsf_timeinit=sub2.dsf_timeinit
WHERE count_psf!=count_dsr
  ORDER BY sub1.dsf_timeinit;

--0 2025 - 2026




-- SELECT drr_id FROM v_ddde except (SELECT drr_id FROM v_dddpall); -- rien


SELECT * FROM t_poissonfile_psf WHERE psf_species!='2014' AND psf_species!='2038'; --345 (2238 = Silures)

--3343
SELECT count(*) FROM did.t_poissonfile_psf WHERE psf_species='2038' AND  psf_dir='Up'; 
--6171 --9583 --12345 (2018) --15276 (2020) --17063 (2021) 18844 (2022) 21949 (2023-2024) 23506 (2024-2025) 



SELECT count(*) FROM did.t_didsonfiles_dsf  dsf 	
				JOIN  did.t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
				JOIN did.t_didsonreadresult_drr drr ON 	drr_dsr_id=dsr_id
				JOIN did.t_poissonfile_psf ON psf_drr_id=drr_id
				WHERE psf_species!='2014'
				AND  psf_species!='2338'
				AND dsr_csotismin; --6701 --10624 --13720 --15546 --16977 --18965 --20902 --22483 --24365 (2023-2024) 26212 (2024-2025) 27062 (2025-2026)
-- lamproies
SELECT count(*) FROM did.t_didsonfiles_dsf  dsf 	
				JOIN  did.t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
				JOIN did.t_didsonreadresult_drr drr ON 	drr_dsr_id=dsr_id
				JOIN did.t_poissonfile_psf ON psf_drr_id=drr_id
				WHERE psf_species='2014'
				AND dsr_csotismin; --2592 --657 -- 799 --1614 --1896 --1898 --1899 --1957 --1962 --2874 (2023) 3020 (2023-2024) 3075 (2024-2025) 3097 (2025-2026)
				
SELECT count(*), dsf_season, psf_dir FROM did.t_didsonfiles_dsf  dsf   
        JOIN  did.t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
        JOIN did.t_didsonreadresult_drr drr ON  drr_dsr_id=dsr_id
        JOIN did.t_poissonfile_psf ON psf_drr_id=drr_id
        WHERE psf_species='2014'        
        AND dsr_csotismin
       GROUP BY dsf_season, psf_dir;
/*
 * PASSAGE DE LAMPROIES Dn = vers l'amont
|count|dsf_season|psf_dir|
|-----|----------|-------|
|530  |2012-2013 |Dn     |
|111  |2012-2013 |Up     |
|29   |2013-2014 |Dn     |
|143  |2014-2015 |Dn     |
|132  |2014-2015 |Up     |
|655  |2015-2016 |Dn     |
|278  |2015-2016 |Up     |
|7    |2016-2017 |Dn     |
|1    |2016-2017 |Up     |
|10   |2017-2018 |Dn     |
|2    |2018-2019 |Dn     |
|1    |2019-2020 |Dn     |
|58   |2020-2021 |Dn     |
|5    |2021-2022 |Dn     |
|721  |2022-2023 |Dn     |
|191  |2022-2023 |Up     |
|137  |2023-2024 |Dn     |
|25   |2023-2024 |Up     |
|37   |2024-2025 |Dn     |
|2    |2024-2025 |Up     |
|17   |2025-2026 |Dn     |
|5    |2025-2026 |Up     |

*/

-- note ce résulat est probablement faux, il faut prendre les csotismin

SELECT count(*),  psf_species FROM t_poissonfile_psf group by psf_species
/* (2020)
count;psf_species
17183;2038
1921;2014
3;2238
(2021)
1979  2014
19170 2038
4 2238
(2022)
1984  2014
21107 2038
4 2238
(2023)
2896  2014
22689 2038
4 2238
(2023-2024)
3074  2014
24380 2038
213 2238
(2024-2025)
|count |psf_species|
|------|-----------|
|3 113 |2014       |
|26 127|2038       |
|345   |2238       |
(2025-2026)
|count |psf_species|
|------|-----------|
|3 135 |2014       |
|26 987|2038       |
|460   |2238       |


*/




-- Lectures anguilles Anguilles qui  ne sont pas dans les fichiers drr (mauvais correspondance dsr drr)
SELECT * FROM t_didsonfiles_dsf JOIN t_didsonread_dsr ON dsr_dsf_id=dsf_id WHERE (dsr_eelplus>0 or dsr_eelminus>0) and
dsr_id not in (SELECT drr_dsr_id FROM t_didsonreadresult_drr) AND dsr_csotismin ORDER BY dsf_timeinit;
-- 0 2018 --0 2019 --0 2020 --0 2022 --0 2023 --0 (2023-2024) --11=>0 (2024-2024 que des pertes de fichier en 2012-2013) -0 2026


SELECT * FROM t_didsonread_dsr RIGHT JOIN t_didsonreadresult_drr ON drr_dsr_id=dsr_id 
WHERE dsr_eelplus != drr_eelplus
or dsr_eelminus !=drr_eelminus; --0 2018 --0 2020 --0 2022 --0 2023 --0 (2023-2024) --0 (2024-2025) --0 (2025-2026)
/* Je n'ose pas lancer celui-là
UPDATE t_didsonread_dsr SET (dsr_eelplus,dsr_eelminus)=(0,0) WHERE dsr_id in 
(SELECT dsr_id FROM t_didsonfiles_dsf JOIN t_didsonread_dsr ON dsr_dsf_id=dsf_id WHERE (dsr_eelplus>0 or dsr_eelminus>0) and
dsr_id not in (SELECT drr_dsr_id FROM t_didsonreadresult_drr) AND dsr_csotismin ORDER BY dsf_timeinit);
*/

SELECT sum(dsr_eelplus) FROM (SELECT * FROM t_didsonread_dsr  WHERE (dsr_eelplus>0 or dsr_eelminus>0) AND dsr_csotismin and
dsr_id not in (SELECT drr_dsr_id FROM t_didsonreadresult_drr)) sub; --0 (2018) NULL (2020) NULL 2022 NULL 2026


-- tous les fichiers qui ne sont pas CSOTISMIN
SELECT * FROM t_didsonread_dsr 
JOIN t_didsonreadresult_drr
ON drr_dsr_id=dsr_id WHERE dsr_csotismin=FALSE; 
-- 99 2025 c'est les fichiers qui ne sont pas sélectionnés OK



/*
Doublons dans dsf_id
*/
--SELECT * FROM did.v_ddde WHERE dsf_id in (7027,7029,7031,7033,7035,7037,7039,7041,7049,7050,7051,7064) ;




/*
------------------------------------------------
problèmes de lamproies en fin de saison 2015-2016
-------------------------------------------------




SELECT count(*),psf_dir FROM did.t_didsonfiles_dsf  dsf 	
				JOIN  did.t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
				JOIN did.t_didsonreadresult_drr drr ON 	drr_dsr_id=dsr_id
				JOIN did.t_poissonfile_psf ON psf_drr_id=drr_id
				WHERE psf_species='2038'
				AND dsr_csotismin
				AND dsf_season='2015-2016'
				AND psf_date>'2016-04-08' 
				AND psf_l_cm>70
				AND psf_q<5
				group by psf_dir; 

SELECT * FROM did.t_didsonfiles_dsf  dsf 	
				JOIN  did.t_didsonread_dsr dsr ON dsr_dsf_id=dsf_id
				JOIN did.t_didsonreadresult_drr drr ON 	drr_dsr_id=dsr_id
				JOIN did.t_poissonfile_psf ON psf_drr_id=drr_id
				JOIN did.
				WHERE psf_species='2038'
				AND dsr_csotismin
				AND dsf_season='2015-2016'
				AND psf_date>'2016-04-01' 
				AND psf_l_cm>70
				AND psf_q<5; 

/*
Quelles sont les anguilles de plus de 60 qui passent après le 15 mars et surtout
est qu'elles passent pour un petit delta ?
*/

SELECT  count(*),psf_dir FROM (
SELECT *, niveauvilaine30-niveaumer30 AS delta FROM did.v_dddpeall 
				WHERE psf_species='2038'
				AND dsr_csotismin
				AND dsf_season='2015-2016'
				AND psf_date>'2016-03-15' 
				AND psf_l_cm>60
				) sub
WHERE delta<0.5				
group by psf_dir; 


/*
presque toutes les lamproies passent à <0.5
*/

SELECT  count(*),
case when delta<0.5 then '<0.5m'
when delta>0.5 AND delta<1 then '0.5-1m'
else '>1m' end AS delta_cat
 FROM (
SELECT *, niveauvilaine30-niveaumer30 AS delta FROM did.v_dddpeall 
				WHERE psf_species='2014'
				AND dsr_csotismin
				AND dsf_season='2015-2016'				
				AND psf_l_cm>60
				) sub
			
group by delta_cat; 


-- 261 lamproies transformées en anguille en 2015-2016
UPDATE did.t_poissonfile_psf SET (psf_comment,psf_species)=
(coalesce(psf_comment,'')||'Changement 2015-2016, toute ang >60 cm avec delta<0.5 delta et > 1503 devient lamproie','2014') 
WHERE psf_id in (
SELECT  psf_id FROM (
SELECT *, niveauvilaine30-niveaumer30 AS delta FROM did.v_dddpeall 
				WHERE psf_species='2038'
				AND dsr_csotismin
				AND dsf_season='2015-2016'
				AND psf_date>'2016-03-15' 
				AND psf_l_cm>60
				) sub
WHERE delta<0.5	);--261			


-- après avoir relancé les count FROM psf (voir partie)... DROP TABLE if exists tempcountfromdsf; ...
-- ON remet les dsf propre

SELECT sum(diff) from
	(SELECT dsr_id, dsf_id,dsf_timeinit, dsf_filename, dsr_eelplus+dsr_eelminus-drr_eelplus-drr_eelminus  AS diff, 
	dsr_eelplus,drr_eelplus,dsr_eelminus,drr_eelminus FROM 
	t_didsonfiles_dsf join
	t_didsonread_dsr  ON dsr_dsf_id=dsf_id 
	JOIN 
	t_didsonreadresult_drr ON drr_dsr_id=dsr_id
	WHERE dsr_eelplus+dsr_eelminus-drr_eelplus-drr_eelminus!=0
	AND dsf_season='2015-2016'
	AND dsf_timeinit>'2016-03-15 00:00:00' 
	AND dsr_csotismin)sub;--261 (il y en a bien 261 a modifier)

UPDATE t_didsonread_dsr SET (dsr_eelplus,dsr_eelminus) = (drr_eelplus, drr_eelminus) 
FROM (
SELECT dsr_id, dsf_id,dsf_timeinit, dsf_filename, dsr_eelplus+dsr_eelminus-drr_eelplus-drr_eelminus  AS diff, 
dsr_eelplus,drr_eelplus,dsr_eelminus,drr_eelminus FROM 
t_didsonfiles_dsf join
t_didsonread_dsr  ON dsr_dsf_id=dsf_id 
JOIN 
t_didsonreadresult_drr ON drr_dsr_id=dsr_id
WHERE dsr_eelplus+dsr_eelminus-drr_eelplus-drr_eelminus!=0
AND dsf_season='2015-2016'
AND dsf_timeinit>'2016-03-15 00:00:00' 
AND dsr_csotismin)sub
WHERE sub.dsr_id=t_didsonread_dsr.dsr_id; --95 rows
*/

/*
problèmes de temps d'enregistrement
*/

  --------------------------
 with depouillement AS (
  SELECT dsf_timeinit,dsr_id, EXTRACT('month' FROM dsf_timeinit) 
  AS mois,dsr_reader, dsf_position,dsr_readinit,dsr_readend, dsr_readend-dsr_readinit AS temps_lecture , dsr_id
  FROM did.t_didsonread_dsr JOIN did.t_didsonfiles_dsf ON dsf_id=dsr_dsf_id
   --WHERE dsf_timeinit>'2022-09-01 00:00:00' AND dsf_timeinit<'2023-05-01 00:00:00'
   )
  
 SELECT * FROM depouillement WHERE temps_lecture<interval '00:00:00'; --0 2026
 -----------------------------
/*
 UPDATE did.t_didsonread_dsr SET dsr_readend='2016-03-01 16:07:00' WHERE dsr_id=34698;
 UPDATE did.t_didsonread_dsr SET dsr_readend='2016-01-14 12:18:00"' WHERE dsr_id=33824;
  UPDATE did.t_didsonread_dsr SET dsr_readend='2015-11-25 13:30:00' WHERE dsr_id=33006;
  UPDATE did.t_didsonread_dsr SET dsr_readend='2016-06-30 16:44:00' WHERE dsr_id=35726;
  UPDATE did.t_didsonread_dsr SET dsr_readend='2015-12-11 12:32:00' WHERE dsr_id=33331;
*/
 

/*
File status manquants
0	OK	Enregistrement normal
1	Acquisition	Problème d'acquisition
2	Ecriture	Problème d'écriture
3	Qualité	Le fichier existe mais est de mauvaise qualité, ex :perte du fichier père, il ne reste que l'extraction, lecture impossible du fait du colmatage de la lentille
*/

