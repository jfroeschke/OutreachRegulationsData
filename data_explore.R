library(readxl)
library(janitor)
library(dplyr)

df <- read_excel("GOM_Areas_Regulations_Combo_MasterTable_EM.xlsx")

df <- df %>% 
      clean_names()

unique(df$species_group)