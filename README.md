# Projet PadChest - XML et BD avancées
## 1. Présentation
Ce projet consiste à convertir un fichier CSV contenant des données de radiographies en XML, à valider sa structure, à calculer des statistiques et à afficher les données avec XSLT, XQuery et RESTXQ.

## 2. Structure du XML
Nous avons organisé notre XML de cette manière :
```text
PadChest
├── Rapports
│   └── Rapport
└── Patient
    └── Etude
        └── Image
```

Cette hiérarchie évite de répéter les informations des patients. Les rapports sont stockés séparément et reliés aux images grâce aux attributs id (ID) et rapportRef (IDREF).

Les identifiants sont représentés par des attributs et les autres informations par des éléments XML. Les listes de labels, de localisations et de codes CUI sont conservées sous forme de texte.

### Problèmes rencontrés avec le CSV
- Les enregistrements sur plusieurs lignes sont regroupés et le nombre de champs est vérifié (36).
- Les images sans identifiant de patient ou d'étude sont ignorées.
- Les valeurs manquantes de naissance et de sexe ne sont pas écrites.
- Les années de naissance sont converties de 1930.0 en 1930.
- En cas d'informations contradictoires, nous conservons celles du premier enregistrement du patient.
- Les projections UNK et EXCLUDE ainsi que le sexe O sont conservés.
- Les caractères spéciaux sont échappés.
- Un dernier enregistrement incomplet provoque une erreur.
- Les labels vides et nan sont ignorés dans les statistiques.

## 3. Exécution du projet
**Dans IntelliJ (terminal PowerShell)**
Placer le fichier CSV à la racine du projet.
1. Compilation
    .\mvnw.cmd clean compile

2. Conversion CSV vers XML

    .\mvnw.cmd exec:java "-Dexec.mainClass=hepl.xml.laboxml.conversion.ConversionXML"

3. Génération de l'extrait XML (200 images)

    .\mvnw.cmd exec:java "-Dexec.mainClass=hepl.xml.laboxml.xslt.GenerationExtrait"

4. Validation SAX

    .\mvnw.cmd exec:java "-Dexec.mainClass=hepl.xml.laboxml.sax.ValidationSAX"

5. Validation XSD

    .\mvnw.cmd exec:java "-Dexec.mainClass=hepl.xml.laboxml.xsd.ValidationXSD"

6. Validation DOM

    .\mvnw.cmd exec:java "-Dexec.mainClass=hepl.xml.laboxml.dom.ValidationDOM"

7. Transformation XSLT

    .\mvnw.cmd exec:java "-Dexec.mainClass=hepl.xml.laboxml.xslt.TransformationXSLT"

Ouvrir le fichier 4_xslt/resultat.html dans un navigateur.

**Dans BaseX GUI 12.4**
1. Ouvrir Database → New
2. Sélectionner le fichier PadChest.xml
3. Nommer la base de données PadChest
4. Exécuter les quatre requêtes du dossier 5_xquery

**Pour RESTXQ**

Copier padchest-rest.xqm dans le dossier webapp de BaseX et démarrer le serveur HTTP.

Tester les adresses suivantes dans un navigateur :
- localhost:8080/padchest/images
- localhost:8080/padchest/patients
- localhost:8080/padchest/right
- localhost:8080/padchest/labels
- localhost:8080/padchest/patients/pneumonia
- localhost:8080/padchest/paires

## 4. Résultats
SAX et DOM donnent les mêmes résultats :
- Images : 160 861
- Patients distincts : 67 625
- Images contenant `loc right` : 30 123

Les résultats des programmes sont dans 3_parsing/Resultats_SAX.txt et 3_parsing/Resultats_DOM.txt.

**Images par projection :**

| Projection | Nombre |
|---|---:|
| PA | 91 728 |
| L | 49 579 |
| AP_horizontal | 14 346 |
| AP | 4 559 |
| COSTAL | 630 |
| EXCLUDE | 11 |
| UNK | 8 |

**Top 10 des labels :**

| Label | Nombre |
|---|---:|
| normal | 50 616 |
| COPD signs | 23 280 |
| cardiomegaly | 15 028 |
| unchanged | 14 349 |
| aortic elongation | 10 824 |
| pleural effusion | 10 026 |
| scoliosis | 8 335 |
| pneumonia | 8 037 |
| interstitial pattern | 7 831 |
| chronic changes | 7 343 |

**Résultats XQuery :**
- Requête 1 : 30 123 images contenant loc right.
- Requête 2 : les 10 labels les plus fréquents. Nous avons retrouvé les mêmes résultats qu'avec SAX.
- Requête 3 : 4 133 patients avec le label pneumonia, triés par année de naissance. Le label est un paramètre de la requête.
- Requête 4 : les 10 associations entre labels et localisations les plus fréquentes, à partir de LabelsLocalizationsBySentence. Pour chaque image, nous avons parcouru les différentes phrases et associé les labels aux localisations présentes dans une même phrase. Nous avons ensuite compté les occurrences de chaque paire et trié les résultats par ordre décroissant.

| Paire | Nombre |
|---|---:|
| cardiomegaly \| loc cardiac | 16 714 |
| normal \| loc cardiac | 14 145 |
| pleural effusion \| loc pleural | 11 017 |
| aortic elongation \| loc aortic | 10 953 |
| normal \| loc right | 9 117 |
| costophrenic angle blunting \| loc costophrenic angle | 6 679 |
| normal \| loc left | 6 457 |
| pleural effusion \| loc right | 6 296 |
| exclude \| loc right | 5 697 |
| pleural effusion \| loc left | 5 370 |

### Observations sur les données
Plusieurs patients possèdent plusieurs radiographies.

La projection PA et le label normal sont les plus fréquents.

Certaines associations sont particulièrement fréquentes, notamment cardiomegaly avec loc cardiac.

Plusieurs images partagent un même rapport médical, ce qui justifie l'utilisation de ID/IDREF.

## 5. Fonctionnalités supplémentaires — Niveau PRO
**XSD** : ajout de types, d'énumérations et de restrictions, ainsi que de xs:key et xs:keyref pour vérifier les références aux rapports.

**DOM** : mêmes statistiques qu'avec SAX, mais avec une consommation mémoire plus importante, car DOM charge tout l'arbre XML.

**XSLT** : mise en forme CSS, en-têtes fixes, bouton « Voir les détails » et utilisation de xsl:key pour retrouver les rapports.

**RESTXQ** : création d'un module permettant de consulter les résultats XQuery depuis un navigateur.

## 6. Répartition du travail
**Ntema'A Sonfack Wamba Guillaumy**
- Conversion du fichier CSV vers XML
- Création des classes Java et gestion des données
- Réalisation de la DTD et du XSD

**Nguyen Dang Quynh Tram**
- Validation et calcul des statistiques avec SAX et DOM, validation XSD
- Génération de l'extrait XML et création de la page HTML avec XSLT
- Réalisation des requêtes XQuery et du service RESTXQ

## 7. Utilisation de l'IA
Nous avons utilisé ChatGPT pour mieux comprendre certaines notions du cours et nous aider à résoudre des problèmes rencontrés pendant le développement.

Nous avons également utilisé Claude pour relire notre projet et repérer certaines erreurs.

Nous avons notamment corrigé la lecture du CSV, les restrictions du XSD, la génération de l'extrait XML et certaines requêtes XQuery. Nous avons adapté le code à notre projet et testé les modifications dans IntelliJ et BaseX.