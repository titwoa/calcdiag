// Assemblage seulement : le texte est dans content/, la couverture et les parties dans donnees/guides.json, les réglages dans content/communs.typ.
#import "content/communs.typ": *
#show: guide.with("beton")

#include "content/t4_dalle.typ"
#include "content/30_dalle-poutres.typ"
#include "content/t5_poutrelles.typ"
#include "content/40_poutrelles.typ"
#include "content/site/poteau.typ"
#include "content/site/feu.typ"
#include "content/fin.typ"
