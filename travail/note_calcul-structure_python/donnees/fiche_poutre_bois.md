# Fiche de calcul

- **Projet** : Maison d'exemple, plancher de l'étage
- **Lieu** : commune à préciser
- **Objet** : P1, poutre du 1er étage, séjour
- **Date** : 02/01/2027
- **Auteur** : OLT

## Données d'entrée (m, kN, kPa)

| Donnée          | Valeur    | Origine                     |
| --------------- | --------- | --------------------------- |
| **ÉLÉMENT**     |           |                             |
| Portée          | 4,50      | mesurée, entre appuis       |
| Largeur b       | 0,20      | mesurée en 3 points         |
| Hauteur h       | 0,22      |                             |
| **CHARGES**     |           | par mètre de poutre         |
| Permanente g    | 1,5       | plancher, relevé au sondage |
| Exploitation q  | 3,0       | 1,5 kN/m², tous les 2 m     |
| **MATÉRIAU**    |           | bois C18, supposé           |
| Flexion fm      | 18 000    | flexion                     |
| Cisaillement fv | 3 400     | cisaillement                |
| Module E        | 9 000 000 | raideur                     |

## Résultats

**Ne convient pas : Flèche, L/250, 1,10**

| Vérification  | Taux | 1 au plus |
| ------------- | ---- | --------- |
| Flexion       | 0,92 | OK        |
| Cisaillement  | 0,36 | OK        |
| Flèche, L/250 | 1,10 | **NON**   |

## Limites

- **Hypothèses** : bois abrité, charge de moyen terme (kmod 0,8), fluage 0,6
- **Non vérifié** : appuis, assemblages, vibrations, feu

Programme : `verifier.py`, données : `poutre_bois.toml`

Relu par : ............................  Le : ..............
