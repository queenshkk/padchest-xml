# Projet PadChest - XML et BD avancées
## 1. Présentation
Dans ce projet, nous avons dû convertir un fichier CSV contenant des informations sur des radiographies en un fichier XML.
Ensuite, nous avons utilisé :
- DTD et XSD pour vérifier la structure du XML
- SAX et DOM pour calculer des statistiques
- XSLT pour afficher les données en HTML
- BaseX pour exécuter des requêtes XQuery
Nous avons également utilisé RESTXQ pour afficher les résultats des requêtes dans un navigateur.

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

Les rapports sont regroupés au début du document XML afin d'éviter de répéter le même rapport pour plusieurs images.

Un patient peut avoir plusieurs études et une étude peut contenir plusieurs images.

Chaque rapport possède un ID unique. Chaque image possède un attribut IDREF permettant de référencer le rapport qui lui correspond.

### Problèmes rencontrés avec le CSV
- Certains enregistrements occupent plusieurs lignes. Nous les regroupons avant de les traiter et vérifions qu'ils contiennent 36 champs.
- Si l'identifiant du patient ou de l'étude est manquant, l'image est ignorée.
- Les valeurs manquantes de naissance et de sexe ne sont pas écrites dans le XML.
- Les années de naissance sont converties de `1930.0` en `1930`.
- En cas d'informations contradictoires pour un patient, nous conservons celles du premier enregistrement.
- Les projections `UNK` (8 images) et `EXCLUDE` (11 images), ainsi que le sexe `O`, sont conservés.
- Les caractères spéciaux sont échappés pour respecter la syntaxe XML.
- Un dernier enregistrement incomplet provoque une erreur.
- Les labels vides et les valeurs `nan` sont ignorés dans les statistiques de fréquence des labels.
- Dans XQuery, les labels et les localisations sont associés uniquement au sein d'une même phrase.

### Justification de nos choix de modélisation
La hiérarchie Patient → Etude → Image permet d'éviter de répéter les informations du patient pour chaque radiographie.

Les rapports sont regroupés dans un élément Rapports, car plusieurs images peuvent partager le même rapport.

Les attributs id (ID) et rapportRef (IDREF) permettent d'identifier les éléments et de relier chaque image à son rapport.

Les identifiants et les références sont représentés par des attributs, tandis que les autres informations sont représentées par des éléments XML.

Les labels, les localisations et les codes CUI sont conservés sous forme de texte, comme dans le CSV, afin de simplifier la conversion.

## 3. Exécution du projet
**Dans IntelliJ**
1. Ouvrir un terminal dans le dossier du projet et exécuter :
    .\mvnw.cmd clean compile

Le fichier CSV doit être placé à la racine du projet.

2. Conversion CSV --> XML

    .\mvnw.cmd exec:java "-Dexec.mainClass=hepl.xml.laboxml.conversion.ConversionXML"

3. Génération de l'extrait XML (200)

    .\mvnw.cmd exec:java "-Dexec.mainClass=hepl.xml.laboxml.xslt.GenerationExtrait"

4. Validation DTD et statistiques SAX

    .\mvnw.cmd exec:java "-Dexec.mainClass=hepl.xml.laboxml.sax.ValidationSAX"

5. Validation XSD

    .\mvnw.cmd exec:java "-Dexec.mainClass=hepl.xml.laboxml.xsd.ValidationXSD"

6. Validation DTD et statistiques DOM

    .\mvnw.cmd exec:java "-Dexec.mainClass=hepl.xml.laboxml.dom.ValidationDOM"

7. Transformation XSLT

    .\mvnw.cmd exec:java "-Dexec.mainClass=hepl.xml.laboxml.xslt.TransformationXSLT"

Ouvrir le fichier 4_xslt/resultat.html dans un navigateur.

**Dans BaseX GUI 12.4**
1. Ouvrir Database → New
2. Sélectionner le fichier PadChest.xml
3. Nommer la base de données PadChest
4. Ouvrir et exécuter les quatre requêtes du dossier 5_xquery

**Pour RESTXQ**

Copier padchest-rest.xqm dans le dossier webapp de BaseX, puis lancer BaseX HTTP Server (Start)

Tester les adresses suivantes dans un navigateur :
- localhost:8080/padchest/images
- localhost:8080/padchest/patients
- localhost:8080/padchest/right
- localhost:8080/padchest/labels
- localhost:8080/padchest/patients/pneumonia
- localhost:8080/padchest/paires

## 4. Résultats
**Statistiques SAX et DOM (mêmes résultats) :**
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
**Validation XSD**

Nous avons créé un fichier XSD pour mieux vérifier notre XML.

Nous avons ajouté des règles pour les champs Naissance, Sexe, Projection, Pediatric, MethodProjection, MethodLabel et ImageDir. 

Nous avons aussi utilisé `xs:key` et `xs:keyref` pour vérifier que chaque image fait référence à un rapport médical existant.

La DTD vérifie la structure mais ne peut pas contrôler le texte des éléments. Le XSD ajoute les énumérations et les types.

Les listes de labels, de localisations et de codes sont restées en xs:string, car ce sont des listes écrites en texte dans le CSV.

En validant le fichier complet, nous avons trouvé la projection EXCLUDE, qui n'était pas prévue. Nous l'avons ajoutée au XSD.

Nous avons testé le fichier XML complet avec ValidationXSD.java. La validation a réussi.

**Analyse DOM**

Nous avons créé ValidationDOM.java pour lire le XML avec DOM.

Nous avons calculé les mêmes statistiques : le nombre d'images, les patients distincts, les images avec loc right, les projections et le top 10 des labels.

Nous avons obtenu les mêmes résultats qu'avec SAX.

SAX lit le fichier de haut en bas et ne garde que ses compteurs, alors que DOM construit tout l'arbre du document en mémoire. DOM demande donc beaucoup plus de mémoire.

Sur notre ordinateur, DOM a fonctionné avec les réglages par défaut de Java. Sur un ordinateur disposant de moins de mémoire, DOM pourrait provoquer une erreur OutOfMemoryError.

SAX consomme moins de mémoire, car il ne construit pas l'arbre XML complet.

**Amélioration XSLT**

Nous avons amélioré notre page HTML en ajoutant du CSS dans le fichier XSLT.

Nous avons ajouté des couleurs, des espacements et des titres de colonnes qui restent visibles quand on descend dans la page.

Nous avons également ajouté un bouton « Voir les détails » pour chaque image. Il permet d'afficher les informations complémentaires et le rapport médical associé, sans surcharger le tableau principal.

Nous avons également utilisé xsl:key pour retrouver les rapports médicaux à partir de leur identifiant. Cela permet d'éviter de parcourir tous les rapports pour chaque image.

**RESTXQ avec BaseX**

Nous avons utilisé le serveur HTTP de BaseX pour afficher des résultats XQuery dans un navigateur.

Nous avons créé le fichier padchest-rest.xqm et testé 6 adresses :
- http://localhost:8080/padchest/images : 160 861 images
- http://localhost:8080/padchest/patients : 67 625 patients
- http://localhost:8080/padchest/right : 30 123 images avec loc right
- http://localhost:8080/padchest/labels : les 10 labels les plus fréquents
- http://localhost:8080/padchest/patients/pneumonia : la liste des patients ayant le label pneumonia (on peut changer le label dans l'adresse)
- http://localhost:8080/padchest/paires : les 10 paires (label, localisation) les plus fréquentes

## 6. Répartition du travail
**Ntema'A Sonfack Wamba Guillaumy**
- Conversion du fichier CSV vers XML
- Création des classes Java et gestion des données
- Réalisation de la DTD et du XSD

Nguyen Dang Quynh Tram
- Validation et calcul des statistiques avec SAX et DOM, validation XSD
- Génération de l'extrait XML et création de la page HTML avec XSLT
- Réalisation des requêtes XQuery et du service RESTXQ

## 7. Utilisation de l'IA
Nous avons utilisé ChatGPT pour nous aider à comprendre certaines notions du cours et à corriger des erreurs dans notre code.

Par exemple, ChatGPT nous a aidés à gérer les enregistrements du CSV sur plusieurs lignes.

Nous l'avons aussi utilisé pour comprendre et corriger nos requêtes XQuery, notre fichier XSD, le programme DOM et RESTXQ.

ChatGPT nous a également aidés à comprendre les références ID/IDREF, à organiser les rapports médicaux partagés et à créer la génération de extrait.xml avec XSLT.

Pour la version finale, nous avons aussi utilisé Claude pour relire le projet. Il nous a signalé les problèmes (CSV tronqué, copies de code en double, extrait trop gros, XSD trop permissif) et nous a expliqué comment les corriger. Nous avons fait les modifications nous-mêmes dans IntelliJ, puis nous avons tout retesté (programmes Java, BaseX et adresses RESTXQ).