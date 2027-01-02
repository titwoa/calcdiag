# Fiche de calcul

- **Projet** : Maison d'exemple, plancher de l'étage
- **Lieu** : commune à préciser
- **Objet** : P2, poutre du garage
- **Date** : 02/01/2027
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

**Convient : Flexion, 0,79**

| Vérification | Taux | 1 au plus |
| ------------ | ---- | --------- |
| Flexion      | 0,79 | OK        |

## Limites

- **Hypothèses** : flexion seule, aciers sur un lit
- **Non vérifié** : effort tranchant, flèche, ancrages, fissuration, feu

Programme : `verifier.py`, données : `poutre_ba.toml`

Relu par : ............................  Le : ..............
