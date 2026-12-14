# scan_aristxt
# fichier de lecture des fichiers d�pouillement, voir fiche recette
# Author: cedric.briand
#############################################

require(stacomirtools)
require(stringr)
require(plyr)
require("safer")
require("getPass")
require('DBI') # mimict sql queries in a data.frame
require('RPostgres') # one can use RODBC, here I'm using direct connection via the sqldf package
setwd("C:/workspace/didson")



####################################
# Lecture des fichers txt provenant du aris.
#####################################
#install.packages("R.utils")

datawd <- "C:/temp/2025_2026/f/"
# datawd<-"F:/projets/devalaison/fichier_txt_pb/"
listoffiles <- list.files(str_c(datawd)) # list of files
listoffiles <- listoffiles[grep(".txt", listoffiles)]
chemins <- str_c(datawd, listoffiles)
default_user <- "Gerard" # default user when missing
progress <- winProgressBar(
  title = "Chargement des fichiers texte",
  label = "progression %",
  min = 0,
  max = length(chemins),
  initial = 0,
  width = 400
)

#----- chargement des fichiers déjà rentrés pour vérification --------------------------------------

con <- dbConnect(Postgres(),
  dbname = "didson",
  host = Sys.getenv("hostmercureinternal"),
  port = 5432,
  user =  Sys.getenv("usermercure"),
  password = Sys.getenv("passmercure")
)
drr_id <- dbGetQuery(con, "select drr_id from did.t_didsonreadresult_drr
join did.t_didsonfiles_dsf on drr_dsf_id=dsf_id where dsf_timeinit>'2013-09-01'")
fichiers_dans_la_base <- vector() # vecteur vide qui stockera les valeurs de fichiers deja rentres

for (i in 1:length(chemins)) {
  result <- list()
  setWinProgressBar(progress, i, label = listoffiles[i])
  # ouverture de la connection
  con <- file(chemins[i], open = "r")
  # la fonction readLines renvoit un vecteur charactere, un element par ligne
  re <- readLines(con, warn = FALSE)
  close(con) # je referme la connexion

  # background substraction in some files, removing it
  if (length(grep("Background Subtraction ENABLED", re)) > 0) {
    re <- re[-((grep("Background Subtraction ENABLED", re) - 1):grep("Factor A", re))]
  }
  poissons_start <- which(re == "*** Manual Marking (Manual Sizing:  Q = Quality, N = Repeat Count) ***") + 4
  poissons_end <- which(re == "*** Source File Key ***") - 3
  # probleme de format de fichier
  if (length(poissons_end) == 0) {
    poissons_end <- which(re == "END") - 1
  }
  # certains fichiers n'ont pas de poissons, ca ne sert a rien de les charger...;
  if (poissons_end >= poissons_start) {
    # ooooooooooooooooooooooooooooooooooooooooooooooooooo
    # I Extraction des donnes concernant le resume du fichier ------
    # ooooooooooooooooooooooooooooooooooooooooooooooooooo

    # Total correspond aux quatre premieres lignes.
    total <- killfactor(data.frame(
      "count" = sapply(strsplit(re[1:4], "="), "[[", 1),
      "number" = as.numeric(sapply(strsplit(re[1:4], "="), "[[", 2))
    ))
    total2 <- killfactor(as.data.frame(t(total[, 2, drop = FALSE])))
    colnames(total2) <- total$count
    result[["total"]] <- total2

    # ooooooooooooooooooooooooooooooooooooooooooooooooooo
    # II Function time and number of frames -----------
    # ooooooooooooooooooooooooooooooooooooooooooooooooooo

    aris_time <- c(
      strsplit(re[6], "= "),
      strsplit(re[7], "= "),
      strsplit(re[8], "= "),
      strsplit(re[9], "= ")
    )

    # ooooooooooooooooooooooooooooooooooooooooooooooooooo
    # III Image parameters ------------------------------
    # ooooooooooooooooooooooooooooooooooooooooooooooooooo


    image <- c(
      strsplit(re[13], ": "),
      strsplit(re[14], "= "),
      strsplit(re[15], "= "),
      strsplit(re[16], "= "),
      strsplit(re[17], "= "),
      strsplit(re[18], "= "),
      strsplit(re[19], "= ")
    )

    if (length(image[[2]]) == 1) {
      message(
        sprintf(
          "File %s no editor id, default set to %s",
          tail(strsplit(image[[1]][2], "\\\\")[[1]], 1),
          default_user
        )
      )
      image[[2]][2] <- default_user
    }

    # il peut y avoir des lignes avec un seul élément, ce qui fait planter la ligne d'après,
    # les lignes à un élément deviennent des lignes à 2.
    # aris[[which(sapply(aris,function(X) length(X))==1)]]<-
    # 		c(aris[[which(sapply(aris,function(X) length(X))==1)]],"?")
    aris <- data.frame(
      "parm" = gsub("\\s", "", sapply(c(aris_time, image), "[[", 1)),
      "value" = gsub("\\s", "", sapply(c(aris_time, image), "[[", 2))
    )
    aris <- killfactor(aris)
    aris$value <- gsub(",", ".", aris$value)
    aris$value[c(7, 8)] <- as.numeric(gsub("dB", "", aris$value[c(7, 8)]))
    aris$value[11] <- as.numeric(gsub("degC", "", aris$value[11]))
    aris2 <- killfactor(as.data.frame(t(aris)[2, , drop = FALSE]))
    colnames(aris2) <- aris$parm
    aris2[, c(1, 2, 7:11)] <- as.numeric(aris2[, c(1, 2, 7:11)])
    result[["aris"]] <- aris2
    filename <- tail(strsplit(result[["aris"]]$CountFileName, "\\\\")[[1]], 1)

    # ooooooooooooooooooooooooooooooooooooooooooooooooooo
    # IV Extraction des données de *** Manual Marking.... ***
    # ooooooooooooooooooooooooooooooooooooooooooooooooooo
    # A partir de maintenant, la référence des lignes va dépendre du nombre de poissons dans
    # le tableau, il faut aller chercher les références des lignes
    colnames_poissons <- c(
      "File", "total", "frame", "dir", "radius_m", "theta", "l_cm", "dr_cm", "ldr", "aspect", "time", "date",
      "latitude1", "latitude2", "latitude3", "latitude4", "latitude_unit", "longitude1", "longitude2", "longitude3", "longitude4", "longitude_unit", "pan", "tilt", "roll", "species", "motion", "move", "q", "n", "comment"
    )
    poissons <- re[poissons_start:poissons_end]
    di <- matrix(NA, nrow = length(poissons), ncol = length(colnames_poissons))
    for (k in 1:length(poissons)) {
      li <- strsplit(poissons[k], "\\s+")[[1]][-1]
      if (length(li) == 0) {
        # empty line 
        di <- di[-k, ,drop = FALSE] # remove this last line
        message(sprintf("File : %s, removed addional empty line at line %s in fish", listoffiles[i], k))
        break()
      }
      # Fix latitude and Longitude
      if (li[13] != "N" | li[18] != "E") {
        stop(sprintf(
          "malformed poisson files %s, row %s, missing values check format",
          filename,
          k
        ))
      }
      # Latitude = as.numeric(li[15]) + as.numeric(sub(",", ".", li[17], fixed = TRUE))/60
      # Longitude = as.numeric(li[20]) + as.numeric(sub(",", ".", li[22], fixed = TRUE))/60
      # final check on file format
      # li2 <- c(li[1:13], Latitude, Longitude, li[24:length(li)])
      if (!li[27] %in% c("Running", "Backsliding", "Hanging", "Tethered", "Milling")) {
        stop(sprintf(
          "malformed poisson files %s, row %s, missing values check format",
          filename,
          k
        ))
      }
      # the last comment may have a lot of words...
      if (length(li) > length(colnames_poissons)) {
        li[length(colnames_poissons)] <- paste(li[length(colnames_poissons):length(li)], collapse = " ")
      }
      di[k, 1:length(colnames_poissons)] <- li[1:length(colnames_poissons)]
    }
    colnames(di) <- colnames_poissons
    di <- killfactor(as.data.frame(di))
    # transformation des nombres en numeriques
    di[, c(1:3, 5:8, 23:25, 29:30)] <- apply(di[, c(1:3, 5:8, 23:25, 29:30)], 2, function(X) as.numeric(gsub(",", ".", X)))
    di <- di[!is.na(di$File), ]
    result[["poissons"]] <- di
    # Some files have been manually corrected but not the sums.
    if (result$total[1, 1] != nrow(result$poissons)) message(sprintf("File : %s, the number of fish counted doesn't correspond, manual correction", listoffiles[i]))
    # this is different to the default setting. This filed is not really used later on by Vilaine's program.
    # In the file we created by the Aris currently we have  :  result[["total"]][1, 1] <- sum(di$dir == "Up") + sum(di$dir != "Up")
    # To be checked if the program needs to be shared !!!!
    result[["total"]][1, 1] <- sum(di$dir == "Up") - sum(di$dir != "Up") # Total Fish
    result[["total"]][1, 2] <- sum(di$dir == "Up") # Upstream
    result[["total"]][1, 3] <- sum(di$dir != "Up") # Downstream
    # ooooooooooooooooooooooooooooooooooooooooooooooooooo
    # V Extraction des donnees de *** source file key *** ----------
    # ooooooooooooooooooooooooooooooooooooooooooooooooooo
    rfk <- which(re == "*** Source File Key ***")
    filekey <- re[(rfk + 2):(rfk + 5)]
    # gsub("\\s","" enleve tous les espaces qu'ils soient \t tabulation ou blanc
    # regexpr recherche la positon d'un caractere
    path <- gsub("\\s", "", substr(filekey[1], regexpr("Source File Name:", filekey[1])[1] + 17, nchar(filekey[1])))
    source_file_date <- gsub("\\s", "", substr(filekey[2], regexpr("Source File Date:", filekey[2])[1] + 20, nchar(filekey[1])))
    source_file_start <- gsub("\\s", "", substr(filekey[3], regexpr("Source File Start:", filekey[3])[1] + 20, nchar(filekey[1])))
    source_file_end <- gsub("\\s", "", substr(filekey[4], regexpr("Source File End:", filekey[4])[1] + 20, nchar(filekey[1])))

    
    name <- sub(".aris", "", tail(strsplit(path, "\\\\")[[1]], 1), fixed = TRUE)
    
    # check date
    
    date_from_filename <- stringr::str_extract(listoffiles[i], "(?<=FCe_).*(?=_ID)")
    date_from_filename <- lubridate::ymd(strsplit(date_from_filename,"_")[[1]][1])
    date <- lubridate::dmy(source_file_date)
    date_within_filename <- lubridate::ymd(strsplit(name,"_")[[1]][1])
    if (date != date_within_filename) {
    message(sprintf("Minor internal bug :file : %s, Source File Date %s does not correspond to date in file name %s",
                    listoffiles[i],
                    date,
                    name)
    )
    }
    if (date_from_filename != date_within_filename) {
      stop(sprintf("file : %s, The name of the file in path %s does not correspond to date in file name %s you need to check",
                      listoffiles[i],
                      name)
      )
    }
    result[["filekey"]] <- data.frame(
      "filename" = name,
      "path" = path,
      "date" = source_file_date,
      "start" = source_file_start,
      "end" = source_file_end
    )

    t_arisfiletemp_dsft <- cbind(
      result[["filekey"]],
      result[["aris"]],
      result[["total"]]
    )
    rownames(t_arisfiletemp_dsft) <- i
    cf <- t_arisfiletemp_dsft$CountFileName
    id <- substr(cf, regexpr("FC", cf), nchar(cf) - 4)
    t_arisfiletemp_dsft$id <- id
    t_poissonsfile_psf <- result[["poissons"]]
    t_poissonsfile_psf$id <- id
    # Teste si le nom du fichier est dejadans la base, renverra une alerte en fin de boucle pour tous les noms de fichiers
    if (t_arisfiletemp_dsft$id %in% drr_id$drr_id) fichiers_dans_la_base <- c(fichiers_dans_la_base, listoffiles[i])
    # en fin de boucle empilement des fichiers
    if (i == 1) {
      all_t_poissonsfiletemp_psf <- t_poissonsfile_psf
      all_t_arisfiletemp_asft <- t_arisfiletemp_dsft
    } else {
      all_t_poissonsfiletemp_psf <- rbind(all_t_poissonsfiletemp_psf, t_poissonsfile_psf)
      all_t_arisfiletemp_asft <- rbind(all_t_arisfiletemp_asft, t_arisfiletemp_dsft)
    }
  } # end if poissons_end>=poissons_start
}
if (length(fichiers_dans_la_base) > 0) {
  print("Attention les fichiers suivants ont déjà été rentrés !!! \n")
  print(fichiers_dans_la_base)
}


close(progress)


# -- fin de  lecture des fichers txt provenant du aris.------------------------------------------


# Intégration des données dans la base ------------------------------------------------------------


colnames(all_t_poissonsfiletemp_psf) <-
  tolower(gsub("\\s", "", str_c(
    "psf_", colnames(all_t_poissonsfiletemp_psf)
  )))
colnames(all_t_arisfiletemp_asft) <-
  tolower(gsub("\\s", "", str_c(
    "asft_", colnames(all_t_arisfiletemp_asft)
  )))

colnames(all_t_arisfiletemp_asft)[20] <- "asft_unknown"
stopifnot(sum(duplicated(all_t_arisfiletemp_asft$asft_id)) == 0)
#id_duplicated <- all_t_arisfiletemp_asft[duplicated(all_t_arisfiletemp_asft$asft_id),"asft_id"]
#all_t_arisfiletemp_asft[all_t_arisfiletemp_asft$asft_id %in% id_duplicated,]
# all_t_arisfiletemp_asft[duplicated(all_t_arisfiletemp_asft$asft_id),]
# Creation des tables temporaires.

# fix bug with date in ARIS files ----------------------------------------------
#' @param filename : a vector of filename
#' @return A vector of date
get_date_from_filename <- function(filename){
  d <- str_split(filename,"_")
  d <- sapply(d, function(X)X[1])
  d <- as.Date(d)
  return(d)
}

#' @param filename : a vector of filename
#' @return A vector of horodate formatted like hh:mm:ss
get_hms_from_filename <- function(filename){
  d <- str_split(filename,"_")
  t <- sapply(d, function(X)X[2])
  hour <- substring(t,1,2)
  minute <- substring(t,3,4)
  second <- substring(t,5,6)
  horodate <- paste0(hour,":" , minute, ":", second)
  return(lubridate::hms(horodate))
}

date <- get_date_from_filename(all_t_arisfiletemp_asft$asft_filename)
time <- get_hms_from_filename(all_t_arisfiletemp_asft$asft_filename)

all_t_arisfiletemp_asft$asft_date <- date
all_t_arisfiletemp_asft$asft_start <- sprintf("%02d:%02d:%02d",
                                              lubridate::hour(time),
                                              lubridate::minute(time),
                                              lubridate::second(time))
end <- time + lubridate::minutes(30)
all_t_arisfiletemp_asft$asft_end  <- sprintf("%02d:%02d:%02d",
                                             lubridate::hour(end),
                                             lubridate::minute(end),
                                             lubridate::second(end))


con <- dbConnect(Postgres(),
                 dbname = "didson",
                 host = Sys.getenv("hostmercureinternal"),
                 port = 5432,
                 user =  Sys.getenv("usermercure"),
                 password = Sys.getenv("passmercure")
)
# DBI::dbExecute(con, "drop table if exists did.t_arisfiletemp_dsft")
tt <- DBI::Id(schema = "did", table = "t_arisfiletemp_asft")
DBI::dbWriteTable(con, name = tt, value = all_t_arisfiletemp_asft, overwrite = TRUE)
# DBI::dbExecute(con, "drop table if exists did.t_poissonsfiletemp_psf")
ttp <- DBI::Id(schema = "did", table = "t_poissonsfiletemp_psf")
DBI::dbWriteTable(con, name = ttp, value = all_t_poissonsfiletemp_psf, overwrite = TRUE)


# Mise à jour des tables finales.
# fait un insert into à partir des données des tables temporaires
# Mais lancer l'ensemble du script sql scan_arisfile.sql


######################################################
# bout de script pour fichiers manquants (A ne lancer que pour ajouter les fichiers supplémentaires si erreur
########################################################

con <- dbConnect(Postgres(),
                 dbname = "didson",
                 host = Sys.getenv("hostmercureinternal"),
                 port = 5432,
                 user =  Sys.getenv("usermercure"),
                 password = Sys.getenv("passmercure")
)
#DBI::dbExecute(con, "drop table if exists did.t_arisfiletemppb_dsft")
tt <- DBI::Id(schema = "did",    table = "t_arisfiletemppb_dsft")
DBI::dbWriteTable(con, name= tt,  value = all_t_arisfiletemp_asft, overwrite = TRUE)
ttp <- DBI::Id(schema = "did",    table = "t_poissonsfiletemppb_psf")
DBI::dbWriteTable(con, name = ttp,  value = all_t_poissonsfiletemp_psf, overwrite = TRUE)



