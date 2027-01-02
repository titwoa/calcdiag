# Fiche de calcul

- **Projet** : Maison d'exemple, plancher de l'étage
- **Lieu** : commune à préciser
- **Objet** : D1, dalle du 1er étage, couloir
- **Date** : 02/01/2027
- **Auteur** : OLT

## Données d'entrée (m, kN, kPa)

| Donnée          | Valeur  | Origine                            |
| --------------- | ------- | ---------------------------------- |
| **ÉLÉMENT**     |         |                                    |
| Portée          | 3,60    | entre appuis, dans le sens porteur |
| Largeur b       | 1,00    | la bande calculée                  |
| Hauteur h       | 0,15    |                                    |
| Hauteur utile d | 0,12    | du haut aux aciers                 |
| **CHARGES**     |         | sur 1 m de large : kN/m² = kN/m    |
| Permanente g    | 5,25    | dalle 3,75 et revêtement 1,5       |
| Exploitation q  | 1,5     | logement                           |
| **MATÉRIAU**    |         |                                    |
| Béton fck       | 25 000  | supposé                            |
| Acier fyk       | 500 000 | supposé                            |

## Résultats

**Il faut 3,00 cm² d'acier par mètre**

| Résultat, par mètre | Valeur    |
| ------------------- | --------- |
| Moment              | 15,1 kN·m |
| Acier, mini         | 3,00 cm²  |
| ST 35               | 3,85 cm²  |
| ST 50               | 5,03 cm²  |
| ST 40 C             | 3,85 cm²  |
| HA8 / 16 cm         | 3,12 cm²  |
| HA10 / 25 cm        | 3,16 cm²  |
| HA12 / 25 cm        | 4,52 cm²  |

## Limites

- **Hypothèses** : flexion seule, dalle portant dans un sens
- **Non vérifié** : effort tranchant, flèche, ancrages, fissuration, feu

Programme : `choisir_treillis_dalle.py`, données : `dalle_ba.toml`

Relu par : ............................  Le : ..............
