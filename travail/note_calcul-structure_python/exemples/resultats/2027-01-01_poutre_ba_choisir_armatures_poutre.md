# Fiche de calcul

- **Projet** : Maison d'exemple, plancher de l'étage
- **Lieu** : commune à préciser
- **Objet** : P2, poutre du garage
- **Date** : 01/01/2027
- **Auteur** : OLT

## Données d'entrée (m, kN, kPa)

| Donnée          | Valeur  | Origine                      |
| --------------- | ------- | ---------------------------- |
| **ÉLÉMENT**     |         |                              |
| Portée          | 5,00    | mesurée                      |
| Largeur b       | 0,30    |                              |
| Hauteur h       | 0,50    |                              |
| Hauteur utile d | 0,45    | du haut aux aciers, au radar |
| Acier tendu As  | 9,42e-4 | 3 HA20, après sondage        |
| **CHARGES**     |         | par mètre de poutre          |
| Permanente g    | 18,0    | poids de la poutre compris   |
| Exploitation q  | 12,0    |                              |
| **MATÉRIAU**    |         |                              |
| Béton fck       | 25 000  | supposé, à carotter          |
| Acier fyk       | 500 000 | supposé                      |

## Résultats

**Il faut 7,27 cm² d'acier**

| Résultat    | Valeur     |
| ----------- | ---------- |
| Moment      | 132,2 kN·m |
| Acier, mini | 7,27 cm²   |
| 5 HA14      | 7,70 cm²   |
| 4 HA16      | 8,04 cm²   |
| 3 HA20      | 9,42 cm²   |
| 2 HA25      | 9,82 cm²   |

## Limites

- **Hypothèses** : flexion seule, barres sur un lit
- **Non vérifié** : effort tranchant, flèche, ancrages, fissuration, feu

Programme : `choisir_armatures_poutre.py`, données : `poutre_ba.toml`

Relu par : ............................  Le : ..............
