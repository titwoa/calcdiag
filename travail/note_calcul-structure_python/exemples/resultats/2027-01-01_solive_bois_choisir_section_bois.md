# Fiche de calcul

- **Projet** : Maison d'exemple, plancher de l'étage
- **Lieu** : commune à préciser
- **Objet** : S1, solive neuve, chambre
- **Date** : 01/01/2027
- **Auteur** : OLT

## Données d'entrée (m, kN, kPa)

| Donnée          | Valeur     | Origine                   |
| --------------- | ---------- | ------------------------- |
| **ÉLÉMENT**     |            |                           |
| Portée          | 4,00       | entre appuis              |
| Entraxe         | 0,50       | d'une solive à l'autre    |
| **CHARGES**     |            | par m² de plancher, kN/m² |
| Permanente g    | 0,5        | plancher et solives       |
| Exploitation q  | 1,5        | logement                  |
| **MATÉRIAU**    |            | bois C24, neuf            |
| Flexion fm      | 24 000     |                           |
| Cisaillement fv | 4 000      |                           |
| Module E        | 11 000 000 |                           |

## Résultats

**Convient : 50 × 200 mm**

| Section     | Taux | Ce qui décide |
| ----------- | ---- | ------------- |
| 50 × 200 mm | 0,73 | Flèche, L/250 |
| 50 × 225 mm | 0,51 | Flèche, L/250 |
| 65 × 175 mm | 0,84 | Flèche, L/250 |

## Limites

- **Hypothèses** : bois abrité, charge de moyen terme (kmod 0,8), fluage 0,6
- **Non vérifié** : appuis, maintien latéral, vibrations, feu

Programme : `choisir_section_bois.py`, données : `solive_bois.toml`

Relu par : ............................  Le : ..............
