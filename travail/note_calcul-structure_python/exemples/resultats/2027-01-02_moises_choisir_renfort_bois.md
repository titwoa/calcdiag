# Fiche de calcul

- **Projet** : Maison d'exemple, plancher de l'étage
- **Lieu** : commune à préciser
- **Objet** : P3, poutre du 1er étage, à moiser
- **Date** : 02/01/2027
- **Auteur** : OLT

## Données d'entrée (m, kN, kPa)

| Donnée          | Valeur      | Origine                       |
| --------------- | ----------- | ----------------------------- |
| **ÉLÉMENT**     |             |                               |
| Portée          | 5,50        | mesurée                       |
| Largeur b       | 0,20        | mesurée                       |
| Hauteur h       | 0,22        |                               |
| **CHARGES**     |             | par mètre de poutre           |
| Permanente g    | 1,5         | plancher, relevé au sondage   |
| Exploitation q  | 3,0         | 1,5 kN/m², tous les 2 m       |
| **MATÉRIAU**    |             | bois C18, supposé             |
| Flexion fm      | 18 000      |                               |
| Cisaillement fv | 3 400       |                               |
| Module E        | 9 000 000   |                               |
| **RENFORT**     |             | un U de chaque côté           |
| Nombre          | 2           |                               |
| Limite fy       | 235 000     | acier S235                    |
| Module E        | 210 000 000 |                               |
| Hauteur maxi    | 0,20        | caché dans la hauteur du bois |
| Familles        | ["UPE"]     | ou ["UPE", "UPN"]             |

## Résultats

**Convient : UPE 120, 0,93**

| Profilé | Taux | Ce qui décide | 1 au plus |
| ------- | ---- | ------------- | --------- |
| UPE 80  | 1,51 | Flèche, L/250 | **NON**   |
| UPE 100 | 1,21 | Flèche, L/250 | **NON**   |
| UPE 120 | 0,93 | Flèche, L/250 | OK        |

## Limites

- **Hypothèses** : bois et acier plient ensemble, poutre étayée
- **Non vérifié** : éclisse, boulons, appuis, déversement, feu

Programme : `choisir_renfort_bois.py`, données : `moises.toml`

Relu par : ............................  Le : ..............
