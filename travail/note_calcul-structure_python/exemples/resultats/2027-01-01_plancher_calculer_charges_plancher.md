# Fiche de calcul

- **Projet** : Maison d'exemple, plancher de l'étage
- **Lieu** : commune à préciser
- **Objet** : PL1, plancher du 1er étage
- **Date** : 01/01/2027
- **Auteur** : OLT

## Données d'entrée (m, kN/m²)

| Donnée                | Valeur   | Origine                       |
| --------------------- | -------- | ----------------------------- |
| **COUCHES**           |          | épaisseur, de haut en bas     |
| chene D30             | 0,014    |                               |
| panneau de particules | 0,022    |                               |
| laine minerale        | 0,10     |                               |
| plaque de platre      | 0,013    |                               |
| **SOLIVES**           |          |                               |
| Bois                  | bois C24 |                               |
| Largeur b             | 0,05     |                               |
| Hauteur h             | 0,20     |                               |
| Entraxe               | 0,50     |                               |
| **USAGE**             |          |                               |
| Exploitation q        | 1,5      | logement                      |
| Cloisons              | 0,5      | cloisons légères, déplaçables |

## Résultats

**g = 0,53 kN/m², q = 2,00 kN/m²**

| Charge                | kN/m² |
| --------------------- | ----- |
| chene D30             | 0,09  |
| panneau de particules | 0,18  |
| laine minerale        | 0,05  |
| plaque de platre      | 0,13  |
| solives               | 0,08  |
| g, permanente         | 0,53  |
| q, exploitation       | 2,00  |

## Limites

- **Hypothèses** : poids du catalogue, à comparer au sondage
- **Non vérifié** : charge concentrée, cloisons lourdes

Programme : `calculer_charges_plancher.py`, données : `plancher.toml`

Relu par : ............................  Le : ..............
