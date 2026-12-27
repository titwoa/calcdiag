---
onglet: "Ouvrage"
titre: "L'ouvrage et son relevé"
chapeau: "Le point de départ : ce qui vaut pour tout le bâtiment. Les autres onglets reprennent ces valeurs."
groupes: { ouvrage: "Relevé", charges: "Charge d'exploitation", materiaux: "Béton et acier", sol: "Sol" }
fiche: { nom: "Nom de l'ouvrage", date: "Date du relevé", auteur: "Relevé par" }
communs_aide: "Case vide : chaque onglet garde sa propre valeur. Case remplie : tous les onglets la reprennent, et vous pouvez encore la changer dans l'un d'eux."
rien: "non précisé"
usage_titre: "Remplir d'après l'usage"
usages:
  A: "Habitation"
  B: "Bureaux"
  C1: "Salle avec tables (école, restaurant)"
  C2: "Salle à sièges fixes"
  C3: "Circulations de lieux publics"
  C4: "Salle de danse ou de sport"
  C5: "Lieux de foule (concert, tribune)"
  D1: "Commerce de détail"
  D2: "Grand magasin"
  E1: "Stockage, archives"
acier_titre: "Remplir d'après l'époque"
aciers:
  lisse: "Barres lisses"
  ha58: "Barres à reliefs, 1958 à 1965"
  ha66: "Barres à reliefs, 1966 à 1978"
  ha83: "Barres à reliefs, 1979 à 1985 environ"
  ha95: "Barres à reliefs, après 1985 environ"
  ha_inconnu: "Barres à reliefs, date inconnue"
  tout_inconnu: "Barres jamais vues"
champs:
  q: "Charge répartie"
  psi2: "Part de longue durée ψ₂"
  Q: "Charge d'un pied ou d'une charge isolée"
  plat: "Côté de la platine"
  fck: "Béton, fck"
  fyk: "Acier, fyk"
aides:
  charges: "Valeurs conseillées par l'Eurocode 1 (tableaux 6.2 et 6.4) et l'Eurocode 0. L'annexe nationale française peut les modifier : elle n'a pas été lue. Une charge pesée ou lue sur une fiche vaut mieux."
  usage: "Attention : ces charges sont les valeurs conseillées de l'Eurocode, pas celles de l'annexe nationale française, qui n'a pas été lue. En France, certaines peuvent être plus fortes, par exemple pour un commerce. Vérifiez la valeur avant de vous y fier."
  materiaux: "Dates et nuances : {renvoi:f-nuances}. Une date ne prouve pas la nuance : dégagez une barre."
  sol: "Une seule valeur pour tout le bâtiment suppose un sol partout semblable. Les onglets Portance, Dallage, Semelle isolée et Semelle filante la reprennent."
fichier:
  enregistrer: "Enregistrer le relevé"
  tableur: "Résultats pour tableur"
  tableur_vide: "Aucun élément rempli : il n'y a pas encore de résultat à écrire."
  tableur_ecrit: "Tableau enregistré dans vos téléchargements."
  tableur_colonnes: ["Élément", "Taux", "Taux au plus bas", "Taux au plus haut", "Réponse", "Valeurs mesurées ou lues", "Valeurs supposées"]
  ouvrir: "Ouvrir un relevé"
  effacer: "Tout effacer"
  enregistre: "Relevé enregistré dans vos téléchargements."
  ouvert: "Relevé ouvert : {n}."
  refuse: "Ce fichier n'est pas un relevé de ce site. Rien n'a changé."
  remplacer: "Remplacer le relevé en cours par celui du fichier ? Enregistrez-le d'abord si vous voulez le garder."
  effacer_sur: "Effacer tout le relevé, dans tous les onglets ? Enregistrez-le d'abord si vous voulez le garder."
  efface: "Relevé effacé."
memoire_refusee: "Ce navigateur refuse de garder les données : enregistrez le relevé dans un fichier avant de fermer la page."
bilan:
  titre: "Où en est le relevé ?"
  texte: "Un onglet apparaît ici dès que vous y changez une valeur."
  vide: "Aucun onglet rempli pour l'instant. Commencez par les valeurs communes, à gauche, puis ouvrez un élément."
  element: "Élément"
  taux: "Taux"
  plage: "Avec les doutes"
  issue: "Réponse"
  origines: "Origine des valeurs"
  compte: "connues : {m} ; supposées : {s}"
  propres: "; différentes des valeurs communes : {n}"
carottes:
  titre: "Le béton, d'après les carottes"
  texte: "Écrasement de cylindres prélevés dans l'ouvrage. Mettre ensemble seulement les carottes d'un même béton."
  f: "Résistance à l'écrasement (MPa)"
  D: "Diamètre (mm)"
  l: "Longueur (mm)"
  fis: "Ramenée à l'ouvrage (MPa)"
  non: "non retenue"
  oter: "Retirer cette carotte"
  trois: "Il faut au moins 3 carottes, de 50 mm de diamètre ou plus, et de longueur comprise entre 1 et 2 fois le diamètre."
  resultat: "{n} carottes : moyenne {m} MPa, écart type retenu {s} MPa, coefficient {k}. Résistance dans l'ouvrage : {is} MPa. Pour les calculs, divisée par 0,85 : <b>fck = {f} MPa</b>."
  hors_norme: "Moins de {n} carottes : le résultat est abaissé d'après les statistiques, mais il sort du cadre de la norme."
  dispersion: "Résultats très dispersés ({v} %) : il y a peut-être deux bétons différents. Séparer les zones."
  utiliser: "Utiliser {f} MPa dans tous les onglets"
resume:
  titre: "Avancement"
  remplis: "éléments remplis"
  faible: "Le plus chargé"
  reste: "À remplir, s'il y en a"
  communs: "Valeurs communes"
  nombre: "{n} valeurs communes."
  aucun: "Aucune pour l'instant."
guide:
  - "{renvoi:f-fiche-releve} : la fiche de relevé à photocopier"
  - "{renvoi:t-doutes} : chiffrer ses doutes"
  - "{renvoi:t-carottes} : combien de carottes ?"
  - "{renvoi:f-carottes-exploiter} : exploiter les carottes"
  - "{renvoi:f-nuances} : les nuances d'acier"
---

Un bâtiment existant ne se calcule pas pièce par pièce, chacun dans son coin. Le même béton, le même acier et le même sol reviennent partout. Cette page les réunit.

## Les valeurs communes

Remplissez à gauche ce que vous savez pour tout le bâtiment. Chaque onglet reprend ces valeurs et l'indique sous la case : « valeur commune ». Si un élément est différent, changez la valeur dans son onglet : elle ne vaut alors que pour lui. Un bouton permet de revenir à la valeur commune.

Une charge répartie en kN/m² vaut pour les planchers et le dallage. La poutre et les semelles demandent une charge par mètre ou en kN : l'onglet Descente de charges fait la conversion.

## Les doutes

Peu de valeurs sont sûres dans un ouvrage existant. Sous chaque case, le bouton ± permet de dire : au plus bas, au plus haut, et d'où vient la valeur. La page calcule deux plages : la plus probable, où les doutes ne tombent pas tous du même côté, et la plus large, où toutes les valeurs sont mauvaises, ou bonnes, en même temps. Chaque onglet donne alors une réponse parmi cinq.

- **Oui, malgré les doutes** : même avec toutes les valeurs défavorables en même temps, la charge passe.
- **Oui, probablement : à confirmer par une mesure** : la charge passe dans la plage probable, mais pas si tout est défavorable en même temps. La page donne ce taux extrême.
- **Non, même dans le cas favorable** : inutile de mesurer davantage, il faut alléger ou renforcer.
- **Non, probablement : à confirmer par une mesure** : la charge ne passerait que si tout était favorable en même temps.
- **Mesurez d'abord** : la réponse dépend d'une valeur mal connue. La page dit laquelle, et comment la mesurer.

Le bouton « Proposer des doutes » remplit des fourchettes types, celles du guide. Ce sont des hypothèses de départ, pas des mesures. La page calcule l'effet de chaque doute pris seul, puis les combine. Pour la plage probable, elle suppose les doutes indépendants et ajoute leurs effets en carré. Ce n'est pas une garantie : des doutes liés entre eux, comme deux mesures faites avec le même appareil mal réglé, peuvent tous se tromper du même côté.

## Vérifié, dépassé, ou pas de verdict

Une vérification peut avoir quatre issues.

- **Vérifié** : l'effet de la charge reste sous la limite, et la formule s'applique.
- **Dépassé** : la limite est dépassée.
- **Hors domaine** : la formule ne vaut plus. C'est le cas d'un béton plus faible que C12/15, d'une poutre qui a trop ou trop peu d'acier, ou de cadres trop espacés.
- **Non vérifié** : la page ne sait pas conclure. C'est le cas de l'ancrage de barres lisses, ou dont on ignore la surface.

Dans les deux derniers cas, le taux est donné pour information, mais la page n'écrit jamais « vérifié » et ne donne pas de charge admissible. Un taux au-dessus de 1 reste un dépassement.

## Le béton, d'après les carottes : pas à pas

La plus petite carotte ne donne pas la résistance du béton, la moyenne non plus.

**1. Corriger chaque carotte.** Une carotte courte ou fine ne donne pas le même résultat qu'une carotte normale.

<div class="formule">f<sub>is</sub> = K<sub>1</sub> × K<sub>2</sub> × résistance mesurée</div>

K<sub>1</sub> corrige l'effet du diamètre. K<sub>2</sub> = 0,18 × longueur / diamètre + 0,64 corrige l'effet de la longueur.

**2. Retirer une marge.** On garde le plus petit de deux résultats.

<div class="formule">f<sub>ck,is</sub> = le plus petit de (moyenne − k<sub>n</sub> × dispersion) et (plus petite valeur + 1 à 4 MPa)</div>

k<sub>n</sub> est d'autant plus grand qu'il y a peu de carottes. La dispersion compte pour 8 % de la moyenne au moins.

**3. Passer à la résistance de calcul f<sub>ck</sub>.** Le béton d'un ouvrage résiste moins que celui des éprouvettes coulées pour l'essai.

<div class="formule">f<sub>ck</sub> = f<sub>ck,is</sub> / 0,85</div>

La norme demande au moins 8 carottes, ou 12 si elles font moins de 75 mm de diamètre.

## L'acier, selon l'époque

La limite élastique a presque doublé entre les barres lisses anciennes et les barres d'aujourd'hui. À date inconnue, restez à 400 MPa au plus pour des barres à reliefs, et à 235 MPa pour des barres lisses. Une barre dégagée se reconnaît à ses reliefs ; un essai de traction tranche.

## Garder le relevé

La page garde vos saisies dans ce navigateur, sur cet appareil. « Enregistrer le relevé » écrit un fichier que vous pouvez rouvrir ailleurs, ou transmettre à un ingénieur. Rien n'est envoyé sur Internet.

## Comment ce calcul est contrôlé

À chaque génération de la page, {exemple:n_ouvrage} résultats (carottes, doutes, descente de charges) sont comparés à ceux des programmes du guide ou à un calcul refait à part. L'écart le plus grand est de {exemple:e_ouvrage} %. En cas de désaccord, la page n'est pas produite.

## Questions fréquentes

### Pourquoi noter l'origine de chaque valeur ?

Dans six mois, personne ne saura si 25 MPa était mesuré ou supposé. L'origine figure dans la note en PDF. L'ingénieur qui relira saura quoi vérifier en premier.

### Je n'ai que deux carottes. Que faire ?

Deux carottes ne permettent aucun calcul statistique. Gardez une valeur basse, notez-la comme supposée, avec un doute large.

### Deux poutres différentes dans le même bâtiment ?

Chaque onglet ne garde qu'un élément. Enregistrez le relevé sous un autre nom pour chaque variante, par exemple « Atelier, poutre 2 ».
