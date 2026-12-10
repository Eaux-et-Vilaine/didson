load_package <- function(x)
{
  if (!is.character(x)) stop("Package should be a string")
  if (!require(x,character.only = TRUE))
  {
    install.packages(x, lib=.libPaths()[1],repos="http://cran.us.r-project.org", dep=TRUE)
    if(!require(x,character.only = TRUE)) stop("Package not found")
  }
}
load_package("RODBC")
load_package("stacomirtools")
load_package("stringr")
load_package("plyr")
load_package("lubridate")
load_package("DBI")
load_package('RPostgres') # one can use RODBC, here I'm using direct connection via the sqldf package
setwd("C:/workspace/didson/")
#load_package("SIVA")
load_package("readxl")
if (!exists("userdistant") |
    !exists("passworddistant"))
    stop('Il faut configurer Rprofile.site avec les bons mots de passe et user')
host <- Sys.getenv("hostmercureinternal") #"hostmercure")  
password <- Sys.getenv("passcedric") 
user <-  Sys.getenv("usercedric")
Sys.timezone()
#Sys.setenv(TZ='GMT')
datawd <- "C:/temp/2025_2026/"
#######################################################################
## essai de connection à la base didson
#req<-new("RequeteODBC")
#req@baseODBC<-c("didson_distant",passworddistant,userdistant)
#req@sql<-"select * from   did.t_didsonfiles_dsf"
#re<-connect(req)
#odbcCloseAll()
#req
## fin de l'essai
# écriture dans la base
## création du fichier de structure

# récupération du fichier excel


xls.file <- str_c(datawd, "depouillement_2025_TOTAL.xlsx")
file.exists(xls.file)
ta <- readxl::read_xlsx(
    path = xls.file,
    sheet = "depouillement",
    range = readxl::cell_cols("A:T"),
    col_names = TRUE,
    col_types =
        c(
            rep("date", 2),
            "text",
            rep("numeric", 5),
            "logical",
            "text",
            #"character", # to fix when format is 1970 see below erreur 2023
            rep("date",2),
            "text",
            rep("numeric", 2),
            rep("text", 2),
            rep("numeric", 2),
            "text"
        )
)
# verification que readxl prend bien la locale
attributes (ta$dsf_timeinit) #UTC wrong
attributes (ta$dsf_timeend) # UTC wrong
# erreur en 2023 le format ne passait pas
#ta$dsr_readinit <- openxlsx::convertToDateTime(ta$dsr_readinit, origin = "1900-01-01")
attributes (ta$dsr_readinit) #UTC wrong
attributes (ta$dsr_readend)  #UTC wrong
head(ta$dsf_timeinit)
#head(as.POSIXct(format(ta$dsf_timeinit), tz="Europe/Paris"))
ta$dsf_timeinit <- as.POSIXct(format(ta$dsf_timeinit), tz="Europe/Paris")
# ATTENTION LORS DU CHANGEMENT d'HEURE ON PEUT VIRER LES TIMES ! vérifier la sortie !
# BIEN METTRE 03:00 et pas 02:00 sur la date de fin de la dernière ligne avant changement d'heure
ta$dsf_timeend <- as.POSIXct(format(ta$dsf_timeend), tz="Europe/Paris")
ta$dsr_readinit <- as.POSIXct(format(ta$dsr_readinit), tz="Europe/Paris")
ta$dsr_readend <- as.POSIXct(format(ta$dsr_readend), tz="Europe/Paris")
ta$dsf_position <- tolower(ta$dsf_position)

# vérifier que le nom du fichier correspond bien à la date
View(head(ta))

# pas de sauvegarde
# nrow(ta)
#colnames(ta)
ta <- killfactor(ta)
# est ce qu'il y a des echogrammes ?
ta[(ta$dsr_csotdb == "echo" & !is.na(ta$dsr_csotdb)), ]
ta <- ta[!(ta$dsr_csotdb == "echo" & !is.na(ta$dsr_csotdb)), ]

# check this because it may mean that you are missing some files
ta <- ta[!is.na(ta$dsf_filename), ]
ta <- ta[!is.na(ta$dsf_fls_id), ]  # CHECK WHAT YOU DO HERE 
ta$dsf_readok <- TRUE
ta$dsf_readok[is.na(ta$dsr_eelplus)] <- FALSE
# nrow(ta)
# 2015 10630
# 2016 9511
# 2017 5810
# 2018 9705
# 2019 7681 ?
# 2020 9552
# 2021
# 2022 9995
# 2023 9482

#####################################################
# t_didsonfiles_dsf
# POUR NETTOYAGE EN CASCADE VOIR
# SI SUPPRESSION NECESSAIRES
# voir scan_didsontxt.sql
#####################################################
dsf <- ta[, grep("dsf", colnames(ta))]
dsf[is.na(dsf$dsf_filename), ]

# TODO 2027 check this, added 2026 but not tested.
if (grepl("_HF", dsf$dsf_filename[1])){
  dsf$dsf_filename <- gsub("HF_", "", dsf$dsf_filename)
}

table(dsf$dsf_distancestart) 
# 3    4 4.83  4.9 4.91    5 
# 42 2947  542  344  661  488 


# Pour dsf je selectionne les données uniques 
# (parfois plusieurs lectures pour un fichier) dans dsr , plus loin,
#  on gardera ces doublons
dupl <- dsf$dsf_filename[duplicated(dsf$dsf_filename)]

# 2015 10608
# 2016 7
# 2018 1
# 2019 0
# 2022 0
# 2023 11
# 2024 1 => viré c'est une erreur
# 2025 0
#stopifnot(is.null(dupl))
dsf <- dsf[!duplicated(dsf$dsf_filename), ]
# 2015 8886
# 2016 9504
# 2018 7681
# 2019 9552
# 2023 9471
# 2024 9229
# 2025 8373 # commence en novembre
#str(dsf)
#dsf<-prepare_for_sql(dsf) # quote character et POSIXt>> character
#str(dsf)
summary(dsf$dsf_incl)


# ATTENTION AU CHANGEMENT D'HEURE, CERTAINS FICHIERS N'EXISTENT PAS
# Le format a été converti en tz=Europe/Paris
# Pour retrouver les lignes avant la conversion de GMT en CET on peut lancer :

# Ci dessous je corrige le problème en forcant en CET ce qui transforme en
# NA les données sur 4 lignes (1 complète 02:00 à 2:30, deux à moitié) 

#dsf$dsf_timeend <- lubridate::force_tz(dsf$dsf_timeend, tzone = "CET")
#dsf$dsf_timeinit <- lubridate::force_tz(dsf$dsf_timeinit, tzone = "CET")
#dsf <- dsf[!is.na(dsf$dsf_timeinit),]
#dsf[dsf$dsf_timeinit=='2022-03-27 01:30:00' ,"dsf_timeend"]<-'2022-03-27 03:00:00'



   

dsf[dsf$dsf_timeend <= dsf$dsf_timeinit,]
dsf[is.na(dsf$dsf_timeinit),]
dsf <- dsf[!is.na(dsf$dsf_timeinit),]

dsf$dsf_position <- tolower(dsf$dsf_position)

# 2025-2026
# There has been an error in the measurement on the cabl
# NE PAS GARDER EN 2026-2027 !!!!!!!!!!!!
dsf$dsf_depth[dsf$dsf_depth == -4.5 & !is.na(dsf$dsf_depth)] <- -3.7


#sqldf("alter table did.t_didsonfiles_dsf drop CONSTRAINT c_ck_dsf_incl")
#sqldf("alter table did.t_didsonfiles_dsf add CONSTRAINT c_ck_dsf_incl CHECK (dsf_incl < 40::numeric AND dsf_incl > (-80)::numeric)")
#sqldf("delete from did.t_didsonfiles_dsf where dsf_id>=30000")
#sqldf("delete from did.t_didsonread_dsr where dsr_dsf_id>=80000")
#sqldf("select max( dsf_id) from did.t_didsonfiles_dsf")
#sqldf("SELECT * FROM did.t_didsonfiles_dsf
# 2016 100219
# 2017  110504
# 2019  142458
#sqldf("select max( dsr_id) from did.t_didsonread_dsr")
# 2016 36058
#2017 38169
#
con <- dbConnect(Postgres(), 		
    dbname="didson", 		
    host=host,
    port=5432, 		
    user= user, 		
    password= password)
# Here I create a table with timezone, it doesn't help, when writing dbWrite table adds two hours
# in the doc they say that dbWriteTable might do mistakes... Well here it's a big one !
DBI::dbExecute(con, "DROP TABLE IF exists temp_dsf")
DBI::dbExecute(con, "CREATE TABLE temp_dsf (like did.t_didsonfiles_dsf)")
DBI::dbWriteTable(con, "temp_dsf", dsf, overwrite = TRUE)
# so now we have gained one to two hours ... figure...
# this seems to work 	(cast(dsf_timeinit as timestamptz) at time zone 'GMT')::timestamptz 

DBI::dbExecute(con, statement =
    "insert into did.t_didsonfiles_dsf(
        dsf_timeinit,
        dsf_timeend,
        dsf_position,
        dsf_incl,
        dsf_distancestart,
        dsf_depth,
        dsf_fls_id,
        dsf_readok,
        dsf_filename)
        select 
			dsf_timeinit, 
       dsf_timeend,
        dsf_position,
        dsf_incl,
        dsf_distancestart,
        dsf_depth,
        dsf_fls_id,
        dsf_readok,
        dsf_filename
 from temp_dsf"
) # 9993 # 8373 # 9471 # 9229 # 8683




## pb d'encrassement des lentilles+ turbidite
#sqldf("update did.t_didsonfiles_dsf set dsf_fls_id=3 where dsf_timeinit>='2013-12-30 09:00:00' and
#				dsf_timeend<='2014-01-06 17:00:00'")
#sqldf("update did.t_didsonfiles_dsf set dsf_fls_id=1 where dsf_timeinit>='2013-12-18 10:00:00' and
#				dsf_timeend<='2013-12-18 15:30:00'")
#sqldf("update did.t_didsonfiles_dsf set dsf_fls_id=1 where dsf_timeinit>='2013-12-23 21:00:00' and
#				dsf_timeend<='2013-12-24 11:30:00'")
#sqldf("update did.t_didsonfiles_dsf set dsf_fls_id=2 where dsf_fls_id=3 and dsf_timeinit>='2013-10-01'")
## cable arraché
#sqldf("update did.t_didsonfiles_dsf set dsf_fls_id=1 where dsf_timeinit>='2014-01-29 23:30:00' and
#				dsf_timeend<='2014-02-05 16:00:00'")
## plantage bizarre du rotateur
#sqldf("update did.t_didsonfiles_dsf set dsf_fls_id=1 where dsf_timeinit>='2014-04-02 16:00:00' and
#				dsf_timeend<='2014-04-06 11:30:00'")

######################""
# INTEGRATION DE LA TABLE DSR
#####################
dsr <-
    ta[, c(match("dsf_filename", colnames(ta)), grep("dsr", colnames(ta)))]#3365 # 8374 # 9482
colnames(dsr)


# Tests : il peut y avoir des champs textes dans les dates
attributes(dsr$dsr_readend)
attributes(dsr$dsr_readinit)
#dsr$dsr_readend <-  lubridate::force_tz(dsr$dsr_readend,  tz = "CET")
#dsr$dsr_readinit <- lubridate::force_tz(dsr$dsr_readinit, tz = "CET")



Hmisc::describe(dsr)
table(dsr$dsr_csotdb)
dsr$dsr_csotdb <- as.numeric(gsub(",", ".", dsr$dsr_csotdb))
#dsr$dsr_eelplus<-as.numeric(dsr$dsr_eelplus)
#dsr$dsr_eelminus<-as.numeric(dsr$dsr_eelminus)
dsr$dsr_eelminus[is.na(dsr$dsr_eelminus)] <- 0
dsr$dsr_eelplus[is.na(dsr$dsr_eelplus)] <- 0
dsr$dsr_complete[dsr$dsr_complete == "eg"] <- 1
dsr$dsr_complete <- as.logical(as.numeric(dsr$dsr_complete))
dsr$dsr_complete[is.na(dsr$dsr_complete)] <- FALSE
#dsr[is.na(dsr$dsr_reader),"dsr_readinit"]
# ATTENTION PEUT VIRER DES DONNEES VERIFIER !!!!
dsr <-
    dsr[!is.na(dsr$dsr_reader), ] # J'utilise dsr_reader .... vérifier quand même ci dessus
sum(dsr$dsr_reader == "")
sum(dsr$dsr_reader == " ")
dsr[dsr$dsr_reader == " ", ]
dsr <- dsr[!dsr$dsr_reader == " ", ]
dsr <- dsr[!dsr$dsr_reader == "", ]
dsr$dsr_reader <-
    str_c(toupper(substring(dsr$dsr_reader, 1, 1)), substring(dsr$dsr_reader, 2, 50))
unique(dsr$dsr_reader)
table(dsr$dsr_reader)
#Brice Gerard
#740   2370
#198   1590
#689   1359
#1014  1388
#3432   162
#3569   452
#70     3124
#1182   1827 
#500     2713
#315     1156
dsf <- DBI::dbGetQuery(con,"select * from   did.t_didsonfiles_dsf")
dsf <- dsf[, c("dsf_id", "dsf_filename")]




dsr <- merge(dsf, dsr, by = "dsf_filename")
dsr <- chnames(dsr, "dsf_id", "dsr_dsf_id")
#vérif
head(dsr[, c(
    "dsr_dsf_id",
    "dsr_readinit",
    "dsr_readend",
    "dsr_reader",
    "dsr_eelplus",
    "dsr_eelminus",
    "dsr_csotdb",
    "dsr_complete",
    "dsr_muletscore",
    "dsr_fryscore",
    "dsr_comment"
)])
DBI::dbExecute(con, "DROP TABLE IF EXISTS temp_dsr")
dsr$dsr_readinit <- format(dsr$dsr_readinit)
dsr$dsr_readend <- format(dsr$dsr_readend)
DBI::dbWriteTable(con, "temp_dsr",dsr,overwrite = TRUE)
DBI::dbExecute(con, statement =
    "insert into did.t_didsonread_dsr(
        dsr_dsf_id,
        dsr_readinit,
        dsr_readend,
        dsr_reader,
        dsr_eelplus,
        dsr_eelminus,
        dsr_csotdb,
        dsr_complete,
        dsr_muletscore,
        dsr_fryscore,
        dsr_comment)
        select dsr_dsf_id,
         (cast(dsr_readinit as timestamptz) at time zone 'GMT' at time zone 'UTC')::timestamptz,
         (cast(dsr_readend as timestamptz) at time zone 'GMT')::timestamptz ,
        dsr_reader,
        dsr_eelplus,
        dsr_eelminus,
        dsr_csotdb::numeric,
        dsr_complete,
        dsr_muletscore,
        dsr_fryscore,
        dsr_comment from temp_dsr"
) # 4021 #3194 # 3009 #3213 # 1471

DBI::dbExecute(con, statement =        
        "update did.t_didsonread_dsr set
        dsr_readinit=temp_dsr.dsr_readinit::timestamp FROM temp_dsr
        WHERE (t_didsonread_dsr.dsr_dsf_id, t_didsonread_dsr.dsr_readend::timestamp)=(temp_dsr.dsr_dsf_id,temp_dsr.dsr_readend::timestamp)"
) # 4021 #3194 #3213 # 1264 # 1471

# !! CHECK THAT dsr_readinit has not shifted from the content in R
