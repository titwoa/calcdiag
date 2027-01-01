# Fiche de calcul

- **Projet** : Maison d'exemple, plancher de l'étage
- **Lieu** : commune à préciser
- **Objet** : relevé poutres.csv
- **Date** : 01/01/2027
- **Auteur** : OLT

## Données d'entrée (m, kN/m)

| Repère | Portée | Largeur b | Hauteur h | Permanente g | Exploitation q |
| ------ | ------ | --------- | --------- | ------------ | -------------- |
| P1     | 4,5    | 0,20      | 0,22      | 1,5          | 3              |
| P2     | 4,0    | 0,20      | 0,22      | 1,5          | 3              |
| P3     | 4,5    | 0,20      | 0,22      | 1,5          | 1,5            |
| P4     | 3,2    | 0,15      | 0,20      | 1,2          | 3              |
| P5     | 5,1    | 0,22      | 0,28      | 1,8          | 3              |

## Résultats

**Portée à réduire : P1**

| Repère | Taux | Ce qui décide | Portée à viser, m |
| ------ | ---- | ------------- | ----------------- |
| P1     | 1,10 | Flèche, L/250 | 4,35              |
| P2     | 0,77 | Flèche, L/250 |                   |
| P3     | 0,77 | Flèche, L/250 |                   |
| P5     | 0,77 | Flèche, L/250 |                   |
| P4     | 0,71 | Flexion       |                   |

## Limites

- **Hypothèses** : bois C18 abrité, charge de moyen terme (kmod 0,8)
- **Non vérifié** : appuis, assemblages, vibrations, feu

Programme : `trouver_portee_bois.py`, données : `poutres.csv`

Relu par : ............................  Le : ..............
