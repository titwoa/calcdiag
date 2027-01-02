# Fiche de calcul

- **Projet** : Maison d'exemple, plancher de l'étage
- **Lieu** : commune à préciser
- **Objet** : P3, poutre du 1er étage, à soulager
- **Date** : 02/01/2027
- **Auteur** : OLT

## Données d'entrée (m, kN, kPa)

| Donnée          | Valeur        | Origine                     |
| --------------- | ------------- | --------------------------- |
| **ÉLÉMENT**     |               |                             |
| Portée          | 5,50          | mesurée                     |
| Largeur b       | 0,20          | mesurée                     |
| Hauteur h       | 0,22          |                             |
| **CHARGES**     |               | par mètre de poutre         |
| Permanente g    | 1,5           | plancher, relevé au sondage |
| Exploitation q  | 3,0           | 1,5 kN/m², tous les 2 m     |
| **MATÉRIAU**    |               | bois C18, supposé           |
| Flexion fm      | 18 000        |                             |
| Cisaillement fv | 3 400         |                             |
| Module E        | 9 000 000     |                             |
| **RENFORT**     |               | profilé posé sous la poutre |
| Nombre          | 1             |                             |
| Limite fy       | 235 000       | acier S235                  |
| Module E        | 210 000 000   |                             |
| Hauteur maxi    | 0,15          | passage à garder dessous    |
| Familles        | ["IPE", "HE"] | un U seul se vrille         |

## Résultats

**Convient : HE 140 A, 0,75**

| Profilé  | Taux | Ce qui décide | 1 au plus |
| -------- | ---- | ------------- | --------- |
| IPE 80   | 1,79 | Flèche, L/250 | **NON**   |
| IPE 100  | 1,57 | Flèche, L/250 | **NON**   |
| IPE 120  | 1,32 | Flèche, L/250 | **NON**   |
| IPE 140  | 1,06 | Flèche, L/250 | **NON**   |
| HE 100 A | 1,29 | Flèche, L/250 | **NON**   |
| HE 120 A | 1,02 | Flèche, L/250 | **NON**   |
| HE 100 B | 1,17 | Flèche, L/250 | **NON**   |
| HE 140 A | 0,75 | Flèche, L/250 | OK        |

## Limites

- **Hypothèses** : bois et acier plient ensemble, poutre étayée
- **Non vérifié** : éclisse, boulons, appuis, déversement, feu

Programme : `choisir_renfort_bois.py`, données : `renfort.toml`

Relu par : ............................  Le : ..............
