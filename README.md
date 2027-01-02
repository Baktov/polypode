# Polypode

*English version: [README.en.md](README.en.md)*

Addon World of Warcraft pour **gérer simplement plusieurs personnages joués dans
plusieurs fenêtres WoW sur le même PC** (multiboxing).

Polypode s'inspire de TeamManager, MAMA, EMA et DynamicBoxer (merci à Moorea, EbonyFaye, la communauté MultiBox), mais vise initialement la simplicité : un roster de vos personnages, des équipes avec leur leader, et une synchronisation
automatique de base entre vos clients — sans configuration complexe.

Des addons compagnons ont étendu les fonctionnalités en s'inspirant également d'addons connus mais adaptés au contexte multibox (MySlot, myAlts, SavedInstances, AlterEgo, Altoholic, CharacterInfo, Narcissus, etc.).

Avec la prise en compte de ces addons est venue l'envie de faire un mode Solo (Monopode :D) qui revient à avoir un équivalent des addons précités (tout en gardant la philosophie de Polypode) : la boucle est bouclée.

> **Langues** : français, anglais, allemand, espagnol, italien et portugais du Brésil, selon la
> langue choisie dans Polypode (option « Langue / Language »). Les traductions ont été faites avec
> l'aide de Claude, l'IA d'Anthropic : les retours de joueurs dont c'est la langue maternelle sont
> les bienvenus ([issue GitHub](https://github.com/Baktov/polypode/issues)).

---

## Installation

1. Télécharger **`Polypode-<version>.zip`** de la [dernière version](https://github.com/Baktov/polypode/releases/latest)
   (pas « Source code », dont le dossier serait à renommer) et le décompresser dans
   `World of Warcraft/_retail_/Interface/AddOns/` : il contient directement le dossier `Polypode`.
   Addons compagnons, même procédure (chacun nécessite Polypode, sauf Map qui fonctionne aussi seul) :
   [Data](https://github.com/Baktov/polypode-data/releases/latest),
   [Histoire](https://github.com/Baktov/polypode-histoire/releases/latest),
   [Map](https://github.com/Baktov/polypode-map/releases/latest),
   [Photo](https://github.com/Baktov/Polypode-Photo/releases/latest),
   [Profil](https://github.com/Baktov/polypode-profil/releases/latest),
   [Suivi](https://github.com/Baktov/polypode-suivi/releases/latest).
2. Activer l'addon dans l'écran de sélection de personnage (AddOns).
3. Répéter sur chaque fenêtre/client WoW que vous utilisez pour multiboxer.

**WoW Forever** (dossier `_forever_`) est aussi pris en charge : ce mode
tourne sur le même moteur que Retail (12.1) avec le contenu d'origine. Copier (ou relier par une
jonction) le dossier `Polypode` dans `World of Warcraft/_forever_/Interface/AddOns/`. Les
fonctions liées à du contenu absent de Forever (gouffres, expéditions, spécialisations...) s'y
désactivent d'elles-mêmes. Les personnages Forever et Retail ne se voient pas entre eux (jeux
et serveurs séparés) : chaque mode a ses propres équipes. Sur Forever, les personnages ont un
prénom et un nom de famille : Polypode les affiche en « Prénom Nom » (listes, barre flottante,
infobulles, quêtes de l'équipe, alertes, mode photo) dès que le Polypode du personnage s'est
annoncé.

---

## Fonctionnement

- À la connexion, Polypode enregistre automatiquement votre personnage courant dans
  un roster partagé (sauvegardé au niveau du compte).
- Si vous êtes en groupe, en raid ou dans une guilde commune avec vos autres clients,
  Polypode annonce votre personnage (nom, classe, niveau) à vos autres clients, qui
  répondent en s'annonçant à leur tour : chaque roster connaît tous les personnages,
  quel que soit l'ordre de connexion. Polypode s'annonce aussi au groupe chaque fois qu'il
  s'agrandit : grouper un personnage déjà connecté suffit pour qu'il reçoive les équipes.
- En plus, Polypode **chuchote** son annonce aux personnages connus de vos comptes (les 12 plus
  récemment vus, pas encore vus connectés), à la connexion, à l'ouverture de la fenêtre (une fois
  par minute au plus) et au clic sur le voyant de synchro : vos clients se trouvent sans attendre
  d'être groupés, même si certains ont un canal dédié et d'autres non.
- **Canal dédié** (optionnel) : le plus simple reste de grouper vos personnages à la première
  connexion (ou d'avoir une guilde commune), sans rien régler. Le canal dédié sert dans les autres
  cas : plusieurs comptes WoW ou Battle.net, personnages sans guilde commune, pas encore groupés.
  C'est un nom de canal commun à vos comptes, saisi dans la fenêtre
  (champ « Canal » à droite du bouton Options) ou dans le panneau d'options. Chaque client le
  rejoint automatiquement (5 secondes après la connexion, pour ne pas prendre le numéro du canal
  Général) sans l'afficher dans le chat. Il joue le rôle d'une guilde commune pour les annonces
  de connexion : vos Polypode se trouvent même sans guilde commune ni groupe, et il est
  prioritaire sur le raid, le groupe et la guilde. Valider par Entrée ou en cliquant ailleurs. Le
  choix est partagé avec vos autres Polypode connectés du même compte Battle.net (un autre compte
  Battle.net ne peut pas changer votre canal : le saisir sur chacun). Nom : sans espace ni « : », ne commençant pas par un chiffre, 31 caractères au
  plus ; vide pour désactiver.
- **Seuls vos personnages sont reconnus** : chaque annonce porte un token d'équipe tiré
  de votre BattleTag (haché, jamais envoyé en clair). Les autres joueurs de la guilde
  qui utilisent Polypode sont ignorés.
- **Autres comptes Battle.net** (multibox avec un second compte Battle.net) : quand un
  personnage d'un compte inconnu s'annonce sur le **canal dédié**, une fenêtre demande
  l'autorisation en affichant le canal (nom et numéro), le personnage, sa classe et son niveau.
  **Autoriser** ajoute ce compte à vos comptes autorisés : il échange alors avec vous comme vos
  propres comptes (roster, équipes, groupage, actions du leader) ; l'autre compte reçoit la
  même demande pour vous. **Refuser** (ou Échap) : plus de demande pour ce compte jusqu'au
  prochain rechargement. Hors canal dédié (guilde, groupe), les comptes inconnus restent ignorés
  sans demande. La liste est partagée entre vos propres clients (pas avec les comptes
  autorisés : pas d'autorisation en cascade) ; `/poly comptes` la montre et
  `/poly retirer-compte <n°>` retire une autorisation. Le bouton **Gestion liste token** (panneau
  d'options, à droite du canal dédié) ouvre une fenêtre avec la liste des comptes autorisés : au
  survol, une infobulle liste les personnages connus de chaque compte ; le bouton **Révoquer** à
  droite retire l'autorisation (synchronisé avec vos autres Polypode). La fenêtre se ferme avec Échap.
- Vous regroupez vos personnages en **équipes**, chacune avec son **leader** (voir
  Fenêtre principale) — base pour de futures actions liées au leader : suivi, assist, etc.
- **Les équipes sont synchronisées automatiquement** entre vos clients Polypode connectés :
  création, ajout/retrait d'un membre et changement de leader sont envoyés aussitôt aux
  autres clients, et deux clients qui se découvrent (connexion, reload) échangent toutes
  leurs équipes. En cas de versions différentes, **la plus récente l'emporte** : un client
  démarré sur une sauvegarde ancienne ne peut pas écraser une modification plus récente.
  C'est indispensable si vos comptes partagent le même fichier de sauvegarde (jonctions
  de dossiers `SavedVariables`) : chaque client réécrit ce fichier en entier à la
  déconnexion, tous doivent donc avoir les mêmes équipes en mémoire.
  Les messages « Aucun joueur nommé … n'est connecté » provoqués par la synchro vers un
  personnage hors ligne sont masqués.
- **Quêtes et dialogues** : quand le leader de l'équipe choisit une quête ou une option dans le
  dialogue d'un PNJ, accepte ou rend une quête, ou ferme DialogueUI, les autres personnages du
  groupe font de même dès que le PNJ leur propose la même chose (options « Suivre les dialogues
  de PNJ du leader », « Accepter automatiquement les quêtes » et « Valider automatiquement les
  quêtes », voir Options). Seules les actions du **leader de l'équipe sélectionnée** sont suivies.
- **Partage automatique des quêtes** : quand le leader accepte une quête que des membres groupés
  de l'équipe n'ont pas prise (PNJ non ouvert chez eux, quête déclenchée par un objet...), il la
  **partage** automatiquement quelques secondes après, et les membres l'acceptent. Un message
  s'affiche à l'écran du leader si la quête n'est pas partageable (à prendre au PNJ), ou si des
  membres ne l'ont toujours pas 15 secondes après (hors de portée, journal plein, prérequis,
  option décochée ou personnage sans Polypode). Les expéditions et objectifs bonus, acceptés
  en entrant dans leur zone, ne sont pas concernés.
- **Cinématiques** : quand le leader passe une cinématique ou une vidéo, les autres personnages
  du groupe la passent aussi (option « Passer automatiquement les cinématiques »).
- **Vols** : quand le leader prend un vol chez un maître de vol, les autres personnages du groupe
  qui ont la carte de vol ouverte prennent le même (option « Prendre automatiquement le vol du leader »).
- **Gouffres et portails** : quand le leader entre dans un gouffre (choix du palier), vote pour en
  sortir ou confirme l'entrée par un portail d'instance, les autres personnages du groupe font de
  même (option « Entrer automatiquement en instance (gouffre, portail) »).
- **Son de l'équipe** : le leader règle le volume principal des autres fenêtres ou coupe / rétablit
  leur son par raccourci clavier (options « Volume envoyé » et « Suivre le son du leader »). Son
  propre son ne change pas.
- **Groupage automatique** : à la connexion d'un personnage membre d'une équipe, si le leader de
  l'équipe est déjà connecté, il l'invite automatiquement et le personnage accepte (option
  « Groupage automatique de l'équipe »). Même chose quand le leader se connecte après ses membres.
  Il faut que les deux se voient (canal dédié, guilde commune ou groupe) et que le leader puisse inviter (seul
  ou chef du groupe, 5 au plus hors raid).
- **Alerte « ne suit plus »** (option) : quand un membre arrête de suivre le leader de l'équipe
  (`/follow` ou raccourci « Suivre le leader » interrompu par un obstacle, un saut, la distance,
  un déplacement manuel...), le leader voit « X ne vous suit plus. » à l'écran avec un son
  d'alerte. Relancer « Suivre le leader » sur un membre qui le suit déjà ne déclenche pas d'alerte.
- Les **ajouts et retraits manuels de personnages** (bouton « Ajouter la cible »,
  `/poly remove`) sont synchronisés de la même façon, avec la même règle de version : un
  personnage retiré ne réapparaît pas via un client qui l'avait encore (il réapparaît
  seulement s'il se reconnecte lui-même avec Polypode).

---

## Fenêtre principale

Ouverte par `/poly ui`, le raccourci clavier ou le bouton de minimap. Le bouton **Options** (en haut
à gauche de la barre de titre) ouvre directement le panneau d'options de Polypode ; **clic droit** :
les raccourcis clavier de WoW, ouverts sur la section **Polypode** dépliée. À sa droite, le
champ **Canal**, la case **Solo** (en rouge, voir « Mode solo » ci-dessous) puis le **voyant de
synchro** : vert **À jour** (plus rien n'est envoyé ni reçu), orange **Synchro** (messages en
attente d'envoi ou reçus depuis moins de 3 secondes), gris **Seul** (aucun autre client Polypode
vu). Au survol : messages à envoyer (équipes et personnages d'abord, puis modules), dernier
message reçu, clients connectés vus ; **clic** : chercher les autres clients tout de suite. Trois cadres
côte à côte :

- **Personnages disponibles** : tous les personnages de votre équipe détectés via les canaux
  (groupe, raid, guilde). Les personnages **connectés** viennent en tête, puis les déconnectés,
  **légèrement grisés** ; ordre alphabétique dans chaque groupe (sans tenir compte des accents ni
  des majuscules). Connecté = vous, un personnage dont le Polypode s'est annoncé pendant la
  session, ou un membre connecté de votre groupe (même sans Polypode) ; l'infobulle l'indique.
  **Regrouper par compte WoW** (option « Personnages disponibles : regrouper par compte ») : un
  en-tête par compte WoW (« - Nom du compte (connectés/total) »), repliable ou dépliable d'un clic,
  puis « Compte non renseigné » pour les personnages sans compte. Un bouton **Tout replier** à droite du titre
  « Personnages disponibles » replie tous les comptes (il devient **Tout déplier** quand tout est
  replié) ; il n'apparaît qu'avec cette option. Le bouton **En Jeu** (à sa gauche, ou seul à
  droite du titre sans regroupement) n'affiche que les personnages **connectés** (simple filtre
  d'affichage, les comptes sans connecté sont masqués) ; actif, il passe sur fond bleu. Il est
  actif par défaut en mode solo (Monopode) et inactif par défaut sinon ; le choix est mémorisé
  pour chaque mode et chaque personnage. Hors mode solo, le bouton **?** (à gauche de **En Jeu**)
  rappelle au survol comment la liste se remplit : découverte des personnages (annonces, canal
  dédié, groupe, guilde, chuchotements, comptes autorisés, cible, import), rapprochements
  automatiques (même personnage, doublons, versions datées), qui est « connecté », les comptes
  (Battle.net reconnu tout seul, nom du compte WoW à donner soi-même) et la gestion
  des sauvegardes à plusieurs comptes (avec ou sans jonctions `mklink /J`, priorité d'envoi). WoW ne donne pas le nom du
  compte WoW aux addons : il se renseigne sur chaque personnage, dans les options (champ **Compte
  WoW de ce personnage**, une fois par personnage) ou par **Alt + clic** sur un personnage dans la
  fenêtre (menu : comptes existants, « Nouveau compte... », « Aucun compte »). **Alt + clic sur
  l'en-tête** d'un compte le **renomme** pour tous ses personnages (un nom existant regroupe les deux
  comptes ; sans effet sur « Compte non renseigné »). Ce rangement est
  partagé avec vos autres Polypode (le plus récent l'emporte). Vos fichiers de compte étant
  communs (jonctions), le nom ne peut être retenu que par personnage. Nom en couleur de classe, puis classe et niveau ;
  `(vous)` marque le personnage courant.
  Bouton **Ajouter la cible** (en haut du cadre) : ajoute le joueur ciblé à la liste, même
  s'il n'a pas Polypode (ex. un ami) ; il peut alors rejoindre une équipe et être invité
  avec elle. L'ajout est partagé avec vos autres Polypode connectés. Le royaume de la cible est
  bien relevé, aussi sur WoW Forever et pour un autre royaume ; si le personnage ajouté a Polypode,
  sa propre annonce remplace l'ajout (places dans les équipes reprises, sans doublon).
  Le **clic droit** sur un personnage demande toujours confirmation. Sans équipe sélectionnée :
  créer une équipe à son nom, avec lui pour leader, ou annuler. Avec une équipe sélectionnée (dont
  il n'est pas membre) : **Ajouter** à cette équipe, **Nouvelle équipe** (le curseur va dans « Nom
  de l'équipe » et le bouton « Créer » clignote en rouge ; le personnage n'y est pas ajouté) ou
  **Annuler** (comme Échap). Le **clic gauche** le retire de l'équipe sélectionnée, après
  confirmation. Les membres de l'équipe sont surlignés en doré. Une infobulle au survol donne le nom du personnage, rappelle ces actions, puis liste les équipes dont il fait déjà partie (l'équipe sélectionnée en vert).
  **Maj + clic** sur un personnage le **supprime** de Polypode, après une confirmation qui liste
  ce qui part avec lui : ses équipes, son compte WoW nommé et les données des addons compagnons
  (relevés de Polypode Data et Polypode Suivi, profils de Polypode Profil rangés sous lui). La
  suppression est partagée avec vos autres Polypode connectés. Le personnage joué ne peut pas être
  supprimé ; un personnage supprimé revient s'il se reconnecte avec Polypode.
  **Sans équipe sélectionnée**, un **clic droit** sur un personnage crée une équipe à son nom
  (« Arthas », ou « Arthas_1 », « Arthas_2 »... si ce nom est déjà pris), avec lui pour membre et
  **leader**, et la sélectionne.
- **Équipes** : saisir un nom dans le champ « Nom de l'équipe » puis valider avec
  **Entrée** ou le bouton **Créer** : l'équipe est créée et ajoutée à la liste (triée par
  nom, mémorisée pour le compte). Hors mode solo, le personnage qui la crée en devient
  **membre et leader** (il peut ensuite s'en retirer). Un nom vide ou déjà utilisé est refusé avec un message
  en rouge à l'écran. **Échap** quitte le champ. **Clic gauche** sur une équipe la sélectionne, **clic droit** la désélectionne (plus aucune équipe sélectionnée, rappelé par une infobulle au survol)
  (surbrillance dorée). L'infobulle d'une équipe donne sa **date de création** (inconnue pour les
  équipes créées avant la version 0.50.0). La sélection est **mémorisée pour chaque personnage** : après une
  déconnexion, une reconnexion ou un reload, la même équipe est sélectionnée, que ce
  personnage en soit le leader ou non (une équipe reçue via « Inviter l'équipe » devient
  aussi la sélection mémorisée).
  **Maj + clic gauche** sur une équipe la **supprime** (sans confirmation), aussi sur vos autres
  Polypode connectés ; une suppression l'emporte sur les copies plus anciennes (clients démarrés
  plus tard, fichier de sauvegarde partagé). Une équipe du même nom peut ensuite être recréée.
  Un **double-clic** sur une équipe ouvre une fenêtre pour la **renommer** (Entrée ou
  « Renommer » pour valider, Échap pour annuler) : membres et leader sont conservés, le
  changement est partagé avec vos autres Polypode, et les personnages qui avaient sélectionné
  l'équipe la retrouvent sous son nouveau nom (même ceux qui se connectent plus tard). Un nom
  vide, déjà pris ou contenant « : » est refusé.
  **Glisser** une équipe (clic gauche maintenu) hors de la fenêtre la sélectionne et la pose en
  **barre flottante** à l'endroit où vous la lâchez (voir Barre flottante d'équipe).
  Chaque équipe porte à droite une **poignée** (six points, dorés au survol) : la tirer fait la même
  chose, et un **clic** dessus sélectionne l'équipe et affiche sa barre sans glisser (pratique à la
  manette) ; clic sur la poignée de l'équipe déjà affichée : la barre est masquée. La première fois,
  la barre se pose à droite de la fenêtre. Tant que la barre n'a jamais servi sur ce personnage,
  une bulle d'aide signale la poignée (après le choix solo / multi).
- **Personnages de l'équipe** : membres de l'équipe sélectionnée, le **leader toujours en tête**
  puis les autres triés par nom, même
  présentation que les personnages disponibles.
  - **Clic gauche** sur un membre : il devient **leader de l'équipe** (surbrillance dorée et
    `[leader]`). Chaque équipe a son propre leader.
  - **Clic droit** : retire le membre de l'équipe, après confirmation ; si c'était le leader,
    l'équipe n'a plus de leader (la confirmation le rappelle).
  - L'infobulle au survol rappelle ces actions et liste les équipes du personnage, avec
    `(leader)` là où il l'est.
  - Bouton **Inviter l'équipe** (en haut du cadre) : invite dans votre groupe tous les
    membres de l'équipe sélectionnée, sauf le personnage courant et ceux déjà groupés.
    **Actif uniquement sur le client du leader de l'équipe** (grisé sinon, l'infobulle
    indique pourquoi : pas d'équipe sélectionnée, pas de leader, autre leader, ou aucun
    autre membre).
    Il faut être seul ou chef du groupe (ou assistant en raid). Un groupe (hors raid) est
    limité à 5 : au-delà, les invitations restantes sont signalées ; convertissez le groupe
    en raid puis cliquez à nouveau. Le bilan s'affiche au centre de l'écran.
    Le même clic envoie aussi l'équipe au Polypode de chaque membre (sur vos autres
    comptes), qui la **sélectionne** : ses personnages apparaissent aussitôt dans
    « Personnages de l'équipe », même avant que les invités aient accepté.

  Les équipes, leurs membres et leur leader sont mémorisés pour le compte ; un personnage
  retiré du roster (`/poly remove`) quitte aussi ses équipes.

Les trois listes défilent (molette ou barre de défilement), sans limite de nombre ; la barre
de défilement n'apparaît que si la liste déborde du cadre.

La fenêtre se **redimensionne** par la poignée du coin bas-droit ; les trois cadres se
partagent la largeur à parts égales. **Deux tailles** sont mémorisées pour le compte : une hors mode
solo (720 × 320 par défaut) et une en mode solo (620 × 320) ; en changeant de mode, la fenêtre reprend
la taille de ce mode. **Double-clic** sur sa barre de titre : retour à la taille par défaut du mode
courant. Si la fenêtre est très réduite en hauteur, le contenu est simplement tronqué.
La fenêtre **s'élargit** à l'ouverture et au changement de mode pour que toute sa barre de titre soit
lisible (Options, Canal, Solo, voyant, boutons des modules, titre et croix), sans dépasser l'écran.
Rendue **plus étroite à la poignée**, elle garde votre choix (à part en mode solo et hors mode solo) ;
le double-clic sur la barre de titre rétablit l'ajustement automatique.

### Fiches en double (WoW Forever)

Sur WoW Forever, un même personnage peut se retrouver deux fois (ou plus) dans « Personnages
disponibles » : royaume qui change d'une session à l'autre, ou arrivé vide après une mise à jour du
jeu. Polypode les reconnaît à leur **prénom et nom de famille** identiques (uniques par région) :

- **à la connexion**, la fenêtre Polypode s'ouvre et une fenêtre propose de les fusionner
  (« Problème de sauvegarde ou de mise à jour du jeu… »), un groupe après l'autre. **Oui** : les
  autres fiches sont fusionnées dans la fiche gardée — le personnage joué, sinon celle rangée dans un
  compte WoW, sinon la plus récente — qui reprend leurs équipes (et le rôle de leader) et leur compte
  WoW s'il lui manque. **Non** : ce groupe n'est plus proposé à la connexion ;
- une **icône d'alerte** reste devant chacune de ces fiches dans la liste ; **clic** : menu « Garder
  cette fiche, fusionner… » (une autre fiche, ou toutes les autres s'il y en a plus de deux), avec la
  même confirmation ;
- `/poly annuler-fusion` annule la dernière fusion (toutes ses fiches) ; le groupe n'est alors plus
  proposé à la connexion.

Les modules reportent leurs données sur la fiche gardée (Data : sections les plus récentes ; Suivi : informations et journal de quêtes les plus récents ; Map : position ; Profils : profils rangés sous elle) ; un module trop ancien garde celles de l'autre fiche sans les effacer. La fiche du personnage joué n'est jamais fusionnée dans une autre. Sur Retail, deux
personnages de même prénom sur deux royaumes sont différents : rien n'est proposé.

---

## Importer des personnages

Polypode ne connaît un personnage qu'après sa première connexion avec l'addon. Pour composer des
équipes à l'avance, on peut **importer la liste de ses personnages** :

1. Hors du jeu, le programme [`tools/import_bnet.py`](tools/import_bnet.py) récupère auprès de
   Blizzard (API Battle.net) tous les personnages des comptes WoW de votre compte Battle.net et
   écrit `polypode_import.txt` (mode d'emploi : [`tools/IMPORT_BNET.md`](tools/IMPORT_BNET.md)).
   Il ne sort que les personnages absents du roster et peut être relancé à volonté.
2. Dans le jeu, `/poly import` ou le bouton **Importer des personnages** du panneau d'options ouvre
   une fenêtre où coller ces lignes (Ctrl+V), puis **Importer**. On peut aussi taper une ligne par
   personnage : `Nom-Royaume;CLASSE;niveau;compte` (seul le nom est obligatoire ; sans royaume,
   celui du personnage connecté ; lignes vides et lignes commençant par `#` ignorées).

Les personnages inconnus sont ajoutés au roster et partagés avec vos autres Polypode, rangés dans
le compte WoW indiqué. Un personnage déjà connu n'est pas modifié (il reçoit seulement le compte
indiqué s'il n'en a pas), un personnage retiré n'est pas recréé : importer deux fois la même liste
ne crée aucun doublon. Le compte rendu (ajoutés, déjà connus, retirés, lignes illisibles)
s'affiche sous la zone de texte. Un personnage importé apparaît sans être connecté ; sa première
connexion complète le reste.

## Mode solo

Pour jouer **un seul personnage** : case **Solo** (en rouge, à droite du champ Canal de la fenêtre
principale) ou première option du panneau, **Mode solo** (en rouge). Réglage propre à chaque
personnage.

Au **premier lancement de Polypode sur un personnage**, la case **Solo** est signalée par un halo
doré qui pulse et une bulle d'aide, à chaque ouverture de la fenêtre, jusqu'à ce que vous fassiez
le choix : cocher la case (un seul personnage), la décocher, ou fermer la bulle par sa croix
(plusieurs personnages).

- La fenêtre ne garde que **Personnages disponibles**, sur toute sa largeur ; les cadres
  « Équipes » et « Personnages de l'équipe » sont masqués, et la fenêtre est un peu plus étroite
  (620 pixels par défaut ; sa taille en mode solo est gardée à part de la taille normale).
  Le titre de la fenêtre devient **Monopode**.
  Le bouton **Ajouter la cible** est masqué (il sert à composer des équipes) et la liste remonte
  à sa place.
- Les clics d'équipe sur les personnages sont sans effet ; Alt + clic (compte WoW) et Maj + clic
  (suppression) restent.
- **Glisser votre personnage** (la ligne « (vous) », ou sa **poignée** à droite) hors de la liste
  en fait une **barre flottante** ; un clic sur la poignée l'affiche ou la masque sans glisser.
  Comme une équipe : votre nom en couleur de classe, clic droit pour déplier sa ligne
  (niveau, niveau d'objet, vie, durabilité), même poignée, cadenas, croix et **colonne des boutons
  des modules**. Pas d'invitation ni de partage de position. Son affichage est mémorisé à part :
  la barre d'équipe revient en quittant le mode solo.
- Modules : **Suivi** liste toujours tous
  les personnages (case « Tous les personnages » cochée et grisée) ; **Profils**, **Photo** et
  **Data** restent disponibles.

## Barre flottante d'équipe

Petite barre posée sur l'écran de jeu, sortie de la fenêtre principale en **glissant** une équipe
du cadre « Équipes ». Elle affiche le nom de **l'équipe sélectionnée** et son nombre de
personnages, et suit la sélection (clic sur une autre équipe, synchro). Hors mode solo, seule une
équipe dont **le personnage connecté est membre** peut être sortie en barre ou affichée : sinon un
message demande de l'y ajouter d'abord (clic droit sur lui dans « Personnages disponibles »), et une
barre déjà affichée se masque tant que l'équipe sélectionnée ne le contient pas.

- **Icône Polypode** (tout à gauche, la même que le bouton de minimap) : un clic ouvre ou ferme
  la fenêtre principale de Polypode ; un **clic droit** ouvre une **petite fenêtre d'options** à côté
  de l'icône (cases, curseurs et listes du panneau d'options, mêmes réglages ; déplaçable, Échap ou
  croix pour la fermer ; bouton **Toutes les options** pour le panneau complet, avec le canal dédié
  et le compte WoW). De même, un clic droit sur le bouton d'un module ouvre la petite fenêtre de ses
  options, s'il en a (Data, Photo, Suivi).
- **Clic gauche** : invite l'équipe dans votre groupe, exactement comme le bouton **Inviter
  l'équipe** de la fenêtre principale (réservé au leader de l'équipe ; sinon un message rouge
  explique pourquoi, rappelé dans l'infobulle).
- **État des membres** : à droite de chaque personnage, un libellé indique s'il est **hors
  groupe**, **hors ligne**, **déconnecté**, **mort** ou **loin** (hors de portée), et une fine
  **barre de vie** verte souligne chaque membre groupé (masquable par l'option « Barre d'équipe :
  barre de vie des membres »). La ligne d'un personnage hors ligne ou
  déconnecté est estompée. Mis à jour en continu tant que la liste est dépliée.
- **Boutons des modules** (option « Barre d'équipe : boutons des modules », cochée par
  défaut) : contre la barre, une colonne verticale de petits boutons reprend ceux des addons
  compagnons installés (Data, Photo, Profils, Suivi...). Pour rester discrets, seules les
  **trois premières lettres** du nom s'affichent, en petite police ; le clic et l'infobulle sont
  les mêmes que dans la fenêtre Polypode (Photo : clic droit = options). **Chaque bouton se
  choisit et se range** dans les options, sous cette case : une ligne par addon compagnon
  installé (case d'affichage, flèches ▲ ▼ pour l'ordre), et les boutons « Tous » / « Aucun ». Colonne **à gauche**
  par défaut, **à droite**, ou rangée **horizontale** au-dessus de la barre (option « Barre
  d'équipe : côté des boutons »).
- **Boutons au survol** : la souris sur la barre fait apparaître deux petits boutons (à gauche du
  cadenas ; au-dessus de l'icône en barre réduite). Le premier **réduit** la barre à l'icône ou la
  **rétablit** (nom et liste) ; le second change la **disposition des boutons des modules** à chaque
  clic : à gauche, à droite, horizontal, puis de nouveau à gauche. Ces deux réglages sont aussi en tête
  de la petite fenêtre d'options (clic droit sur l'icône).
- **Barre réduite** (option « Barre d'équipe : réduite à l'icône ») : seule l'**icône Polypode**
  reste, dans un cadre de la taille d'un bouton de module (nom, liste des personnages, croix et
  poignée masqués). Les boutons des modules sont alors **dessous en colonne** (à gauche, à
  droite), ou **à droite de l'icône en rangée** (horizontal). L'icône garde ses actions : clic =
  fenêtre Polypode, clic droit = options, glisser = déplacer la barre, **Alt + clic** = figer ou
  libérer (aussi en barre normale), **Maj + clic droit** = masquer la barre (la croix n'y est pas).
- **Durabilité faible** (option « Barre d'équipe : clignoter si la durabilité est faible »,
  cochée par défaut) : la ligne d'un personnage clignote en rouge quand la pièce d'équipement la
  plus usée passe sous le **seuil** choisi par le curseur « Barre d'équipe : seuil de
  durabilité » (25 % par défaut, de 5 à 95 % par pas de 5). La durabilité est envoyée par le
  Polypode de chaque personnage à chaque changement ; l'infobulle d'un membre non groupé
  l'affiche aussi.
- **Détails** (option « Barre d'équipe : niveau, niveau d'objet et progression », cochée par
  défaut) : à gauche de chaque personnage, son **niveau** (doré), le **% d'avancement** dans ce
  niveau (gris, masqué au niveau maximum) et son **niveau d'objet** équipé (bleu), puis son nom
  court. Ces infos viennent du Polypode de chaque personnage (mises à jour en direct : XP,
  équipement, niveau) ; « ? » tant qu'elles ne sont pas reçues. Décochée : présentation de la
  fenêtre principale (nom-royaume, classe, niveau).
- **Clic droit** : déplie / replie la liste des personnages de l'équipe (même présentation que
  dans la fenêtre : le leader est en tête, surligné en doré et marqué `[leader]`). Au survol d'un
  personnage **groupé avec vous**, l'infobulle complète de WoW s'affiche (la même qu'au survol
  de son cadre de groupe : niveau, classe, spécialisation, guilde, royaume...). **Hors du groupe**,
  une infobulle façon liste d'amis : niveau, race, classe et spécialisation, guilde, zone, niveau
  d'objet et présence (en ligne, ou hors ligne avec l'ancienneté des infos), puis ses équipes. Ces
  infos sont envoyées par le Polypode du personnage à chaque rencontre et quand elles changent
  (zone, niveau, spécialisation, équipement, guilde) ; sans elles (personnage pas encore vu
  cette session), l'infobulle montre ce que la liste sait (niveau, classe, dernière connexion). Au-delà de 8 personnages, la liste défile. Elle s'ouvre
  sous la barre, ou au-dessus si la barre est trop près du bas de l'écran.
- **Glisser** : déplace la barre.
- **Maj + clic** : envoie la position et la taille de la barre (et son pliage) aux autres
  personnages connectés de l'équipe. Chez ceux dont la barre est **masquée**, elle s'affiche au
  même endroit et à la même taille, proportionnellement à la taille de leur écran (fenêtres de
  tailles différentes) ; une barre déjà affichée garde sa place. L'équipe est aussi sélectionnée
  chez ceux qui n'en avaient pas.
- **Poignée du coin** (en bas à droite de la barre, ou de la liste dépliée) : redimensionne la
  barre en largeur et, liste dépliée, la hauteur de la liste (qui défile au-delà).
- **Alt + clic** : **fige** la barre (position et taille : plus de déplacement, poignée masquée,
  cadenas affiché) ou la libère. L'invitation (clic gauche), le pliage (clic droit) et la croix restent actifs. Une barre
  figée ne bouge pas quand on glisse à nouveau une équipe hors de la fenêtre.
- **Croix** : masque la barre ; glisser à nouveau une équipe hors de la fenêtre, ou cliquer sur sa
  poignée, pour la réafficher.

Affichage, pliage, position, taille et verrouillage sont mémorisés **pour chaque personnage** (chaque fenêtre de
multibox a sa propre barre) et retrouvés à la connexion.

---

## Interface manette

Avec l'**interface manette de Blizzard** activée (WoW Forever), Maj + clic, Alt + clic et le
double-clic sont malaisés au curseur de la manette. Dans ce mode **seulement**, le **clic droit**
ouvre un **menu** qui regroupe toutes les actions ; le clic gauche ne change pas, et les
infobulles indiquent « Clic droit : menu des actions » à la place des touches. Ce menu est une
fenêtre de Polypode (un sous-menu s'ouvre à sa place, avec une ligne « Retour ») : le menu de
Blizzard, ouvert par un addon, est bloqué par le jeu dans ce mode. À la souris, tout
reste comme décrit ailleurs dans ce document.

| Clic droit sur | Menu |
|---|---|
| Un personnage (Personnages disponibles) | ajouter à l'équipe sélectionnée, ou l'en retirer, ou créer une équipe à son nom ; ranger dans un compte WoW ; supprimer le personnage |
| Un en-tête de compte | déplier / replier ; renommer le compte |
| Une équipe | sélectionner / désélectionner ; afficher / masquer sa barre flottante ; renommer ; supprimer (avec confirmation) |
| La barre flottante ou son icône | inviter l'équipe ; envoyer la position de la barre ; déplier / replier la liste ; figer / libérer ; réduire à l'icône / barre complète ; options ; masquer la barre |

La barre flottante s'affiche aussi sans glisser, par un clic sur la **poignée** d'une équipe (ou
de votre personnage en mode solo). Une manette utilisée **sans** l'interface manette de Blizzard
(addon de manette, par exemple) garde les clics de la souris : Polypode ne peut pas la reconnaître.

Modules adaptés de la même façon : **Map** (clic droit sur la carte : point TomTom ; clic droit
sur son bouton : options et recentrage), **Suivi** (boutons de défilement horizontal sous la
Grille quand elle déborde), **Data** (clic droit sur son bouton : options et rangement). Les
autres modules n'utilisent pas de touche de modification ; **Photo** (placer les personnages en
les glissant) reste à revoir.

---

## Addons compagnons (séparés)

Huit fonctions sont des addons séparés, qui dépendent de Polypode et se chargent ou non depuis
la liste des AddOns ; sans eux, Polypode fonctionne normalement. Chacun ajoute son bouton à la
barre de titre de la fenêtre principale (à gauche de la croix) et sa commande `/poly`.

- **Polypode Quêtes** (https://github.com/Baktov/polypode-quetes) : bouton **Quêtes** et `/poly quetes`,
  compare les quêtes des personnages **groupés**, partage celles qui manquent, fait abandonner les autres après
  aperçu et confirmation, et ne garde suivies que les quêtes communes (à installer sur chaque personnage).
  Le panneau **Quêtes** de Polypode Suivi reste, et montre aussi les personnages déconnectés.
- **Polypode Photo** (https://github.com/Baktov/Polypode-Photo) : bouton **Photo** et
  `/poly photo`, membres du groupe en pied, côte à côte, sur un fond au choix.
- **Polypode Suivi** (https://github.com/Baktov/polypode-suivi) : bouton **Suivi** et
  `/poly suivi`, tableau triable de l'équipe sélectionnée : grande chambre forte, écus, catalyseur,
  ressources, renommées, runes de pouvoir, activités de la semaine, courrier, et avancement des
  **campagnes** (chapitres, par extension, de Mists of Pandaria à Midnight) ; panneaux des
  activités de l'extension, de toutes les campagnes (qui les a finies, commencées ou pas faites) et
  des **quêtes** en cours de l'équipe (qui les a terminées, en cours ou à prendre, `/poly quetes`) ; sur **WoW Forever**, suivi de
  l'**Héritage** (points gagnés, dépensés par arbre, à dépenser, défis), de la double spécialisation et de la monte, des livres de bibliothèque, du sac de couchage et des accès aux donjons et raids ; fenêtre **Grille** (bouton **Grille** de la barre de titre, `/poly grille`) de tous
  les personnages par compte WoW et équipe, et par race / classe (informations échangées par Polypode,
  à installer sur chaque personnage suivi). Polypode échange les journaux de quêtes entre vos
  clients (à la connexion et à chaque quête acceptée, rendue ou abandonnée) ; l'acceptation, la
  validation et le partage automatiques restent dans Polypode.
- **Polypode Data** (https://github.com/Baktov/polypode-data) : bouton **Data** et `/poly data`,
  tableau triable des données durables de tous vos personnages (niveau, niveau d'objet, or, métiers
  et recettes, hauts faits, temps de jeu, équipement, sacs et banques), avec recherche d'objet et
  de recette, nombre possédé tous comptes dans l'infobulle des objets, temps de jeu par classe ou par race et par compte (comme AccountPlayed) et rangement automatique en banque, dans l'esprit de DataStore / WoWthing (à installer
  sur chaque personnage).
- **Polypode Histoire** (https://github.com/Baktov/polypode-histoire) : bouton **Histoire** et
  `/poly histoire`, journal chronologique commun de tous vos personnages (connexions, équipe
  groupée, gouffres, donjons, clés M+, boss de raid, hauts faits, niveaux, niveau d'objet), par
  année, mois et jour repliables ou en frise chronologique (jour, semaine, mois), échangé entre
  vos clients ; vue **Stats** : statistiques de tous les personnages relevées
  chaque jour, graphique de leur évolution au survol ; vue **Graphiques** : niveau, niveau d'objet et temps joué de
  tous les personnages, d'une équipe ou d'un seul ; vue **Guilde** : chronique, membres, frise et
  graphiques de la guilde ; export des mois anciens vers une
  archive (à installer sur chaque personnage, avec Polypode Histoire Archive).
- **Polypode Profil** (https://github.com/Baktov/polypode-profil) : bouton **Profils** et
  `/poly profil`, positions des fenêtres et options de Polypode et de ses modules, et bibliothèque des chaînes d'export du mode Édition, des talents, de la transmogrification, des titres, des ensembles d'équipement, des macros, des barres d'action, des options de WoW, des raccourcis, des fenêtres de discussion, de la liste des addons et des addons
  (EllesmereUI, ElvUI, Baganator, MySlots, Simple Addon Manager...), ainsi que les réglages de tout addon sans export (écriture directe), avec l'envoi immédiat des réglages de Polypode aux personnages du groupe, communes à tous vos personnages et échangées entre
  vos clients connectés.
- **Polypode Map** (https://github.com/Baktov/polypode-map) : bouton **Map** et `/poly map`,
  petite carte de zone permanente (redimensionnable, zoomable, estompable) qui montre les
  personnages de l'équipe sélectionnée, même hors du groupe (positions échangées entre vos
  clients), avec les quêtes, les expéditions, les points TomTom, HandyNotes et un ping au clic ;
  remplace EnhanceBattlefieldMinimap, sans librairie (à installer sur chaque personnage). Peut aussi
  s'installer **sans Polypode** (1.12.0 : `/pmap`, bouton de la minicarte), sans les personnages de
  l'équipe.
- **Polypode Téléports** (https://github.com/Baktov/polypode-teleport) : bouton **Téléports** et
  `/poly teleport`, téléports de l'équipe sélectionnée (pierre de foyer et ses jouets, sorts de
  classe, téléportations de mage, trous de ver) : prêts ou en recharge pour chaque membre, lieu de
  lien de chacun, clic pour utiliser son meilleur moyen et macro `/click` pour faire partir toute
  l'équipe (à installer sur chaque personnage).

---

## Commandes slash (`/poly` ou `/polypode`)

| Commande | Description |
|---|---|
| `/poly list` | Lister les personnages connus (roster) |
| `/poly addme` | Ajouter/réannoncer le personnage courant |
| `/poly remove <nom-royaume>` | Retirer un personnage du roster |
| `/poly import` | Ouvrir la fenêtre d'import d'une liste de personnages (voir « Importer des personnages ») |
| `/poly ui` | Ouvrir/fermer la fenêtre principale |
| `/poly minimap` | Afficher/masquer l'icône de minimap |
| `/poly options` | Ouvrir le panneau d'options (Options → AddOns → Polypode) |
| `/poly quetes` | Quêtes des personnages groupés : fenêtre de **Polypode Quêtes** ; sans lui, panneau « Quêtes » de **Polypode Suivi** |
| `/poly suivi` | Suivi de l'équipe : coffre, écus, ressources, renommées, runes (addon **Polypode Suivi**, s'il est installé et activé) |
| `/poly data` | Données des personnages : niveau, or, métiers, équipement, sacs, banques, recherche d'objet (addon **Polypode Data**, s'il est installé et activé) |
| `/poly profil` | Profils : chaînes d'export du mode Édition, des talents, de la transmogrification, des titres, des ensembles d'équipement, des options de WoW, des raccourcis, des fenêtres de discussion, de la liste des addons et des addons (addon **Polypode Profil**, s'il est installé et activé) |
| `/poly photo` | Mode photo (addon **Polypode Photo**, s'il est installé et activé) |
| `/poly comptes` (ou `/poly accounts`) | Lister les autres comptes Battle.net autorisés (numérotés) |
| `/poly retirer-compte <n°>` (ou `/poly remove-account <n°>`) | Retirer l'autorisation d'un compte (numéro donné par `/poly comptes`) |
| `/poly langue auto\|fr\|en\|de\|es\|it\|pt` (ou `/poly language`) | Choisir la langue de Polypode et de ses modules (Auto = celle du jeu), appliquée après `/reload` ; sans argument, affiche le choix actuel |
| `/poly annuler-fusion` (ou `/poly undo-merge`) | Annuler la dernière fusion de fiches en double (voir « Fiches en double ») |
| `/poly debug` | Activer/désactiver les messages de debug (mémorisé pour ce personnage, comme la case du panneau d'options) |
| `/poly` (sans argument) | Afficher l'aide |

Le nom d'un personnage dans le roster est au format `Nom-Royaume` (ex. `Arthas-Hyjal`).

---

## Raccourcis clavier

Configurable dans le menu des raccourcis WoW, catégorie **Polypode** (accès direct : **clic droit**
sur le bouton **Options** de la fenêtre principale) :

| Raccourci | Action |
|---|---|
| Ouvrir/Fermer l'interface | Basculer la fenêtre principale |
| Se nommer leader de l'équipe | Le personnage courant devient leader de l'équipe sélectionnée, s'il en est déjà membre (sinon : message d'erreur ; sans effet en mode solo) ; synchronisé avec vos autres Polypode |
| Suivre le leader | Suit (`/follow`) le leader de l'équipe sélectionnée |
| Assister le leader | Assiste (`/assist`) le leader de l'équipe sélectionnée : prend sa cible, puis attaque (`/startattack`) si l'option « Attaquer après l'assistance » est cochée |
| Barbare : suivre un joueur du groupe au hasard | Suit (`/follow`) un autre joueur connecté du groupe tiré au hasard (autre que celui déjà suivi s'il y a le choix) ; un nouveau joueur est tiré après chaque appui |
| Train : suivre un joueur du groupe que personne ne suit | Suit un joueur du groupe qu'aucun autre personnage ne suit encore et qui ne vous suit pas (pas de boucle) : de préférence la queue de la file qui mène au leader de l'équipe sélectionnée, sinon au hasard. Appuyé sur chaque personnage l'un après l'autre, il forme une file derrière le leader |
| Inviter l'équipe | Même action que le bouton « Inviter l'équipe » (réservée au leader) |
| Envoyer le volume à l'équipe | Leader : règle le volume principal des autres membres sur l'option « Volume envoyé » |
| Couper/rétablir le son de l'équipe | Leader : coupe tout le son des autres membres, puis le rétablit à l'appui suivant |

Toutes les actions portent sur **l'équipe sélectionnée pour ce personnage** (mémorisée, cf.
Fenêtre principale). « Suivre » et « Assister » sont des actions protégées par WoW : la touche
est confiée à un bouton sécurisé Blizzard qui exécute la macro, elles fonctionnent donc aussi
en combat. Seul le changement de leader, d'équipe ou de touche pendant un combat n'est pris
en compte qu'à la sortie du combat. Sans leader utilisable (pas d'équipe, pas de leader, ou
vous êtes le leader), la touche affiche un message à l'écran.

« Barbare » et « Train » portent sur **le groupe** (pas l'équipe) et sont aussi des boutons
sécurisés : le joueur à suivre est choisi à l'avance, hors combat (en combat, la touche suit le
dernier choisi). Pour « Train », chaque client Polypode annonce au groupe qui il suit (et quand
il arrête) : seuls les suivis des personnages équipés de Polypode sont connus, et un personnage
qui rejoint le groupe apprend les suivis en cours quand les autres le voient arriver. Sans joueur
possible (seul dans le groupe, ou tous déjà suivis), la touche affiche un message à l'écran.

---

## Barres de données (brokers)

Polypode fournit des sources **LibDataBroker** à placer dans une barre de données : bloc « Broker
Plugin » d'EllesmereUI DataBars, textes d'information d'ElvUI, Titan Panel, ChocolateBar,
Bazooka... Rien n'est embarqué : les sources n'existent que si un de ces addons charge
LibDataBroker (c'est toujours le cas d'une barre qui affiche des brokers).

- **Polypode Team** (« Équipe Polypode ») : nom de l'équipe sélectionnée, personnages connectés /
  membres, puis le **leader** (couronne, couleur de classe). En **mode solo**, le nom de votre
  personnage : même source dans les deux modes, la barre n'est pas à reconfigurer. Infobulle :
  membres (leader en tête), niveau et zone, ou « hors ligne ». **Clic gauche** : inviter l'équipe
  (en solo : fenêtre Polypode) ; **clic droit** : ouvrir / fermer la fenêtre ; **Maj + clic** :
  afficher / masquer la barre flottante.
- **Polypode Modules** (« Modules Polypode ») : nombre de modules ; **clic** : menu pour en ouvrir
  un ; **clic droit** : menu de leurs options.
- **Un raccourci par module** (« Polypode Data », « Polypode Suivi », « Polypode Map »...) avec
  l'icône du module : même clic et même infobulle que son bouton dans la fenêtre. Placez seulement
  ceux que vous voulez.

## Bouton de minimap

Un bouton en forme de **main** est placé autour de la minimap :

- **Clic gauche** : ouvrir/fermer la fenêtre Polypode.
- **Glisser** : déplacer le bouton autour de la minimap (position mémorisée pour le compte).
  Fonctionne avec une minimap ronde ou carrée (ElvUI).
- **Roue qui tourne** sur l'icône, ici et sur celle de la barre flottante : des données s'échangent avec vos
  autres clients (connexion, `/reload`, envoi des réglages). L'infobulle dit combien de messages restent à
  envoyer. La roue disparaît environ deux secondes après la fin.

Avec **EllesmereUI Minimap**, le bouton est rangé automatiquement dans le tiroir de
boutons d'EllesmereUI, qui gère alors sa position.

Pour masquer ou réafficher le bouton : `/poly minimap`, ou la case correspondante dans
le panneau d'options. Le choix est mémorisé pour le compte.

---

## Options

Panneau dans **Options → AddOns → Polypode** (ou `/poly options`, ou le bouton **Options** de la
fenêtre principale) :

| Option | Défaut | Effet |
|---|---|---|
| **Langue / Language** (en tête) | Auto | Langue de Polypode et de ses modules : Auto (celle du jeu), Français, English, Deutsch, Español, Italiano ou Português (Brasil) ; appliquée après `/reload` (voir « Langues »). Pour **tous vos personnages** |
| Thème | Automatique | Automatique (EllesmereUI ou ElvUI s'ils sont chargés sur ce personnage, sinon Polypode), Polypode, Natif WoW, EllesmereUI ou ElvUI (ces deux-là s'ils sont installés) ; appliqué après `/reload` (voir « Apparence »). Pour **tous vos personnages** |
| Style du thème Polypode | Chronique | Chronique, Plat ou Fougère ; appliqué tout de suite à toutes les fenêtres (thème Polypode). Pour **tous vos personnages** |
| Police du thème Polypode | Police du jeu | Police du jeu, Alegreya Sans, Arial Narrow ou Fira Sans Light ; appliquée tout de suite à toutes les fenêtres (thème Polypode, voir « Apparence »). Pour **tous vos personnages** |
| Taille de la police du thème Polypode | 100 % | De 80 à 120 % par pas de 5 : titres, textes et petits textes changent dans la même proportion ; appliquée tout de suite (thème Polypode). Pour **tous vos personnages** |
| Animation des fenêtres | Sortie du bouton | Sortie du bouton, Fondu et glissement, Dépliage ou Aucune ; appliquée tout de suite (voir « Apparence »). Pour **tous vos personnages** |
| Placement des fenêtres | Tiroir | Tiroir, Libre avec aimant, Fenêtre unique ou Libre (voir « Apparence »). Pour **tous vos personnages** |
| Style Plat : couleur par module | Oui | Style Plat : trait du haut des fenêtres et survol des boutons à la couleur du module ; décochée, une seule couleur d'accent. Pour **tous vos personnages** |
| **Mode solo** (en rouge) | Non | Un seul personnage : fenêtre réduite à « Personnages disponibles », barre flottante du personnage joué, Quêtes masqué, Suivi sur tous les personnages (voir « Mode solo »). Même case que **Solo** dans la fenêtre. Réglage **par personnage** |
| Canal dédié | vide | Optionnel : nom du canal de discussion commun à vos comptes, utile sans groupe ni guilde commune (voir Fonctionnement ; l'infobulle du champ le rappelle). Aussi modifiable dans la fenêtre principale. À droite, bouton « Gestion liste token » : liste et révocation des comptes autorisés. Pour tout le compte, synchronisé entre vos clients |
| Afficher l'icône de minimap | Oui | Affiche le bouton Polypode autour de la minimap |
| Mode debug | Non | Affiche dans le chat les messages de diagnostic (synchro, invitations...). Réglage **par personnage** : on peut l'activer sur une seule fenêtre |
| Attaquer après l'assistance | Oui | Le raccourci « Assister le leader » lance aussi l'attaque automatique (`/startattack`) sur la cible prise si elle est hostile ; décoché, il prend seulement la cible. Réglage **par personnage** (ex. décoché sur un soigneur) |
| Accepter automatiquement les quêtes | Oui | Quand le leader de l'équipe accepte une quête, ce personnage l'accepte aussi dès qu'elle lui est proposée (PNJ ouvert ou quête partagée, jusqu'à 30 s après). Sur le leader, active aussi le partage automatique aux membres qui n'ont pas la quête, avec un message à l'écran en cas d'échec. Réglage **par personnage** ; doit être coché sur le leader (qui annonce et partage ses quêtes) et sur les membres |
| Valider automatiquement les quêtes | Oui | Quand le leader rend une quête (« Continuer » puis « Terminer la quête »), ce personnage la rend aussi avec le **même index de récompense**, dès que le PNJ est ouvert (jusqu'à 60 s après). Une récompense au choix qui ne convient pas reste à choisir à la main. Réglage **par personnage**, à cocher sur le leader et les membres |
| Suivre les dialogues de PNJ du leader | Oui | Quand le leader choisit dans le dialogue d'un PNJ une quête (disponible ou à rendre) ou une option de dialogue, ce personnage fait le même choix si son dialogue avec le PNJ est ouvert ; quand le leader ferme DialogueUI, il le ferme aussi. L'acceptation ou la validation automatique enchaîne. Réglage **par personnage**, à cocher sur le leader et les membres |
| Passer automatiquement les cinématiques | Oui | Quand le leader passe une cinématique (moteur, scène) ou une vidéo, ce personnage la passe aussi, dès qu'elle s'affiche (jusqu'à 15 s après). Réglage **par personnage**, à cocher sur le leader et les membres |
| Prendre automatiquement le vol du leader | Oui | Quand le leader prend un vol chez un maître de vol, ce personnage prend le même vol si sa carte de vol est ouverte et qu'il connaît la destination (retrouvée par son nom). Réglage **par personnage**, à cocher sur le leader et les membres |
| Entrer automatiquement en instance (gouffre, portail) | Oui | Quand le leader choisit le palier d'un gouffre, ce personnage choisit le même si sa fenêtre de palier est ouverte ; quand le leader vote la sortie du gouffre, il vote « Oui » aussi (jusqu'à 30 s après) ; quand le leader confirme l'entrée par un portail d'instance, il confirme aussi. Réglage **par personnage**, à cocher sur le leader et les membres |
| Volume envoyé | 50 % | Curseur de 0 à 100 % par pas de 5 %. Sur le leader : volume principal appliqué aux autres membres par le raccourci « Envoyer le volume à l'équipe ». Réglage **par personnage** |
| Suivre le son du leader | Oui | Applique à ce personnage le volume envoyé par le leader et la coupure / le rétablissement du son. Décoché : ce client garde son propre son. Réglage **par personnage** |
| Alerte quand un membre ne suit plus | Oui | Membre : signale au leader la fin de son suivi automatique. Leader : affiche « X ne vous suit plus. » à l'écran avec un son d'alerte (au plus une fois toutes les 3 s par membre). Réglage **par personnage**, à cocher sur le leader et les membres |
| Barre d'équipe : niveau, niveau d'objet et progression | Oui | Dans la liste de la barre flottante d'équipe, affiche à gauche de chaque personnage son niveau, son % d'avancement dans ce niveau (sauf au niveau maximum) et son niveau d'objet équipé. Réglage **par personnage** |
| Barre d'équipe : barre de vie des membres | Oui | Souligne chaque membre groupé de la liste de la barre flottante d'une fine barre de vie ; décochée, seul le libellé d'état reste. Réglage **par personnage** |
| Barre d'équipe : clignoter si la durabilité est faible | Oui | Fait clignoter en rouge, dans la liste de la barre flottante, un personnage dont la pièce la plus usée est sous le seuil ci-dessous. Réglage **par personnage** |
| Barre d'équipe : seuil de durabilité | 25 % | Curseur de 5 à 95 % par pas de 5 : seuil de durabilité sous lequel un personnage clignote. Réglage **par personnage** |
| Barre d'équipe : boutons des modules | Oui | Colonne de petits boutons (trois premières lettres) reprenant ceux des addons compagnons contre la barre flottante : même clic, même infobulle que dans la fenêtre. Réglage **par personnage** |
| Fenêtre : boutons des modules en colonne | Oui | Boutons des modules dans une colonne collée au bord gauche de la fenêtre Polypode (droit si la place manque), comme en fenêtre unique, au lieu de la barre de titre : la fenêtre peut être bien plus étroite (largeurs par défaut 600, et 500 en mode solo, élargies si la barre de titre le demande), le titre passe à gauche, après le voyant de synchro ; les tiroirs et l'aimant se placent contre la colonne. Les choix d'affichage et d'ordre ci-dessous s'appliquent à la colonne. Pour **tous vos personnages** |
| Fenêtre : boutons des modules | Tous affichés | Une ligne par addon compagnon installé : case d'affichage dans la barre de titre de la fenêtre Polypode, côté (**à gauche** du titre, après « Solo », ou **à droite**, vers la croix), flèches ▲ ▼ pour l'ordre (de gauche à droite) ; « Tous » / « Aucun ». Ordre par défaut : Data, Histoire, Suivi (Grille à gauche du titre), Profils, Téléports, Photo, Map. Réglage **par personnage** |
| Barre d'équipe : boutons des modules (liste) | Tous affichés | Une ligne par addon compagnon installé : case d'affichage dans la colonne de la barre d'équipe, flèches ▲ ▼ pour l'ordre (de haut en bas, ou de gauche à droite en horizontal) ; « Tous » / « Aucun ». Ordre par défaut : Data, Histoire, Suivi, Grille, Profils, Téléports, Photo, Map. Réglage **par personnage** |
| Barre d'équipe : côté des boutons | À gauche | Liste : colonne à gauche ou à droite de la barre flottante, ou rangée horizontale au-dessus. Barre réduite : colonne sous l'icône (à gauche, à droite) ou rangée à sa droite (horizontal). Réglage **par personnage** |
| Barre d'équipe : réduite à l'icône | Non | La barre flottante ne garde que l'icône Polypode, dans un cadre de la taille d'un bouton de module ; boutons des modules dessous (ou à droite en horizontal). Réglage **par personnage** |
| Personnages disponibles : regrouper par compte | Oui (nouveaux personnages) | Range les personnages disponibles sous un en-tête repliable par compte WoW (renseigné par le champ ci-dessous ou Alt + clic sur un personnage), puis « Compte non renseigné ». Réglage **par personnage** |
| Compte WoW de ce personnage | vide | Champ de texte : nom du compte WoW sur lequel vous jouez ce personnage (enregistré à Entrée ou en quittant le champ, Échap annule ; vide = aucun compte). Visible dans la liste avec l'option « regrouper par compte ». Même réglage que Alt + clic dans la fenêtre ; partagé avec vos autres Polypode |
| Importer des personnages | — | Bouton : ouvre la fenêtre d'import d'une liste de personnages, comme `/poly import` (voir « Importer des personnages ») |
| Groupage automatique de l'équipe | Oui | Leader : invite automatiquement dans son groupe les membres de son équipe sélectionnée qui se connectent, ou déjà connectés quand il se connecte lui-même. Membre : accepte automatiquement l'invitation de groupe du leader d'une de ses équipes. Réglage **par personnage** |

---

## Apparence

Option **Thème** (Options → AddOns → Polypode, pour tous vos personnages, appliquée après
`/reload`) : l'apparence de la fenêtre Polypode et des fenêtres de ses modules.

| Thème | Rendu |
|---|---|
| **Automatique** (défaut) | EllesmereUI ou ElvUI s'ils sont chargés sur ce personnage (EllesmereUI d'abord), sinon Polypode en style Chronique. |
| **Polypode** | Apparence propre à Polypode, en trois styles au choix (option **Style du thème Polypode**, appliquée tout de suite) : **Chronique** (bronze et or, double filet et losanges aux coins, comme le site Histoire), **Plat** (ardoise mate, trait de couleur en haut de chaque fenêtre ; avec **Style Plat : couleur par module**, une couleur par module : Histoire bronze, Data bleu, Suivi vert, Téléports violet, Map orange…) et **Fougère** (vert mousse et or). Fenêtres, bandeau de titre, cadres intérieurs, boutons, croix, cases à cocher, champs de saisie, barres de défilement et listes déroulantes (bouton plat à chevron, menu ouvert aux couleurs du style) et infobulles de Polypode et de ses modules ; le panneau d'options de WoW garde son apparence. |
| **Natif WoW** | Fond sombre générique, bordure d'infobulle de WoW. |
| **EllesmereUI** (s'il est installé) | Style EllesmereUI (fond, bordure, barre de titre avec titre centré, cadres intérieurs, boutons de fermeture — y compris la croix de la barre flottante d'équipe) selon votre thème. Le skin de Polypode doit aussi être actif dans EllesmereUI → Blizz UI Enhanced → Blizzard Window Skins → Third-Party Addons (module EllesmereUI Blizzard Skin). |
| **ElvUI** (s'il est installé) | Style ElvUI (fond, cadres intérieurs et boutons de fermeture). |

Un thème EllesmereUI ou ElvUI choisi alors que l'addon n'est plus chargé revient au thème Polypode.

Option **Police du thème Polypode** (thème Polypode seulement, appliquée tout de suite) : police des textes des fenêtres de Polypode et de ses modules. **Police du jeu** (défaut) : celle de WoW, comme avant ; **Alegreya Sans** (celle du site Histoire), **Arial Narrow** (fournie par le jeu) ou **Fira Sans Light** : plus fines. Les tailles restent celles du jeu (Alegreya Sans et Arial Narrow un point plus grand, leurs lettres étant plus petites). Alegreya Sans et Fira Sans Light sont livrées dans `Fonts/`, sous licence libre SIL Open Font License 1.1 (fichiers `Fonts/OFL-*.txt`). Option **Taille de la police du thème Polypode** (80 à 120 %, défaut 100 %) : agrandit ou réduit tous les textes dans la même proportion, titres, textes et petits textes, quelle que soit la police choisie. Avec les thèmes EllesmereUI, ElvUI ou natif, les polices ne changent pas : cette option, la taille, le style et la couleur par module sont alors grisés (le thème Automatique prend EllesmereUI ou ElvUI s'ils sont chargés ; choisir le thème Polypode, puis `/reload`).

Option **Animation des fenêtres** (avec tous les thèmes, appliquée tout de suite) : ouverture et fermeture des fenêtres de Polypode et de ses modules. **Sortie du bouton** (défaut) : la fenêtre grandit depuis le bouton cliqué pour l'ouvrir et y retourne à la fermeture (ouverte par un raccourci ou une commande : fondu) ; **Fondu et glissement** : elle apparaît en descendant de quelques pixels ; **Dépliage** : elle se déplie vers le bas ; **Aucune** : immédiat. Moins de 0,2 s à l'ouverture, 0,12 s à la fermeture. La fenêtre Téléports (boutons sécurisés) n'est jamais animée.

Option **Placement des fenêtres** (appliquée à la prochaine ouverture d'un module) : place des fenêtres des modules autour de la fenêtre Polypode. **Tiroir** (défaut) : un module s'ouvre accolé au bord droit de la fenêtre Polypode, haut contre haut, glisse depuis ce bord et suit la fenêtre quand on la déplace ; un seul tiroir ouvert par côté : un deuxième module s'ouvre au bord gauche s'il est libre (ou si la place manque à droite), un troisième remplace celui de son côté ; glissé loin, il se détache jusqu'à sa prochaine ouverture ; la fenêtre Polypode fermée, ses tiroirs se ferment. **Libre, avec aimant** : glissé à moins de 20 pixels d'un bord (droit, gauche, bas) de la fenêtre Polypode, un module s'y accroche (trait doré pendant le glisser), la suit et y revient à chaque ouverture ; éloigné, il se détache. **Fenêtre unique** : un seul module ouvert à la fois, toujours au même endroit (la place du premier ouvert, puis celle où on glisse la fenêtre), avec contre son bord gauche (droit si la place manque) la colonne des boutons de modules de la barre de titre : un clic ouvre ce module à la place du précédent, un trait d'accent marque celui qui est affiché ; indépendante de la fenêtre Polypode. **Libre** : aucune accroche. Fenêtre Polypode fermée à l'ouverture d'un module (tiroir, aimant) : il s'ouvre à sa place habituelle. Modules concernés : Data, Histoire, Suivi et sa Grille, Profils, Téléports (fenêtre jamais déplacée en combat) ; Map et Photo n'ont pas de fenêtre de ce genre.

---

## État du projet

Version `0.54.1` (mode solo) : roster, sync filtrée par token d'équipe (BattleTag) avec réponse
automatique aux annonces, fenêtre redimensionnable à trois listes défilantes (personnages
disponibles / équipes avec création par saisie, sélection, renommage et suppression / personnages de l'équipe, ajout
et retrait de membres au clic, leader par équipe, invitation de toute l'équipe, synchronisation automatique et versionnée des équipes, ajout du joueur ciblé, barre flottante de l'équipe sélectionnée)
skinnée (EllesmereUI/ElvUI), bouton de minimap (masquable), panneau d'options (accessible par un bouton de la fenêtre),
commandes, raccourcis clavier (interface, se nommer leader, suivre, assister, barbare, train, inviter), suivi des dialogues de PNJ (quêtes, options, fermeture de DialogueUI), acceptation, partage et validation automatiques des quêtes du leader, passage automatique des cinématiques, vol automatique chez le maître de vol, entrée et sortie de gouffre et entrée par portail automatiques, volume et coupure du son de l'équipe par le leader, groupage automatique de l'équipe à la connexion, alerte « ne suit plus », mode photo, quêtes du leader manquantes chez les membres et suivi de l'équipe (addons séparés Polypode Photo et Polypode Suivi ; Polypode Quêtes, obsolète, est repris par Suivi), canal dédié commun aux comptes, autorisation d'autres comptes Battle.net. Pistes envisagées pour la suite,
à activer seulement si le besoin se confirme (voir la règle de simplicité dans
`CLAUDE.md`) :

- **Ordre des comptes** (demandé le 2026-10-11 ; en attendant, préfixer les noms par un numéro,
  « 1 baktov », « 2 wow1 »..., le tri étant alphabétique) : choisir l'ordre des comptes WoW dans
  « Personnages disponibles » regroupés par compte. Deux variantes :
  1. **Glisser/déposer** d'un en-tête de compte sur un autre (repère visuel pendant le glisser ;
     cible trouvée au lâcher, pas de modèle Blizzard tout fait pour réordonner une ScrollBox).
  2. **Menu Alt + clic sur l'en-tête** : « Monter », « Descendre » et « Renommer... » (le
     renommage actuel passe dans ce menu).
  Dans les deux cas : ordre commun au compte (`P.db`), versionné et synchronisé entre les clients
  ouverts (nouveau message, comme `ACCT`) ; un compte absent de l'ordre va à la fin, avant
  « Compte non renseigné » ; un renommage (`P.RenameAccount`) garde la place du compte.
- Réannonce à l'entrée en groupe (`GROUP_ROSTER_UPDATE`) pour les personnages sans
  guilde commune connectés avant d'être groupés.
- **Équipes** : usage des équipes (conversion en raid automatique, leader).
- **Entrée en donjon par le Chercheur de groupe** (accepter la proposition « Entrer », confirmer le
  rôle) quand le leader le fait, comme l'option « Entrée en donjon » de Team Manager : non reprise,
  car elle repose sur des fonctions protégées par WoW (`AcceptProposal`, `LFGTeleport`,
  `AcceptRoleCheck`) dont le fonctionnement n'a pas été constaté en jeu.
- Invitation automatique du groupe depuis le roster.
- Skin des textes de la fenêtre (police EllesmereUI via `S.Font`).

---

## Licence

Polypode est un logiciel libre, sous licence **GNU GPL version 3** (fichier
[`LICENSE`](LICENSE)) : vous pouvez le reprendre, le modifier et le redistribuer, à condition de
garder cette licence et de citer l'auteur. Copyright (C) 2026 Baktov.

Les polices livrées dans `Fonts/` (Alegreya Sans, Fira Sans Light) restent sous leur propre licence,
la SIL Open Font License 1.1 (`Fonts/OFL-AlegreyaSans.txt`, `Fonts/OFL-FiraSans.txt`).

## Langues (Languages)

Polypode s'affiche dans la langue du jeu : **français**, **anglais**, **allemand**, **espagnol**,
**italien** ou **portugais du Brésil** (l'espagnol d'Amérique latine prend l'espagnol ; toute autre langue utilise l'anglais en attendant sa
traduction). On peut aussi choisir sa langue, indépendamment de
celle du jeu (ex. jeu en anglais, Polypode en français) : option **Langue / Language** en tête du
panneau d'options, ou `/poly langue fr` (`en`, `de`, `es`, `it`, `pt`, `auto`), puis `/reload`. Le choix vaut pour tous vos
personnages et pour les addons compagnons. Les noms donnés par le jeu (classes, zones...) restent
ceux du client. Les commandes `/poly` gardent leur nom français, avec des alias anglais
(`/poly accounts`, `/poly remove-account`) ; les messages du mode debug restent en français.

*Polypode follows the game language: French, English, German, Spanish, Italian or Brazilian Portuguese (any other client language
falls back to English until it gets its own translation). You can also pick its language regardless of the game's:
**Langue / Language** option at the top of the options panel, or `/poly language en` (`fr`, `de`, `es`, `it`, `pt`, `auto`),
then `/reload`; it applies to all your characters and to the companion addons. `/poly` commands keep their French names, with English
aliases (`/poly accounts`, `/poly remove-account`); debug messages stay in French.*

---

## Version

`2.43.2` : « Personnages disponibles » regroupés par compte : noms des personnages décalés sous leur compte.
`2.43.1` : regroupement par compte dans les modules : décalage des personnages sous leur compte.
`2.43.0` : les tableaux de Polypode Data et de Polypode Suivi peuvent regrouper les personnages par compte WoW (outils partagés avec les modules).
`2.42.0` : roue d'attente sur l'icône Polypode (minimap et barre flottante) pendant les échanges entre vos clients, avec le nombre de messages à envoyer dans l'infobulle. Déclaré pour Retail 12.1.7.
`2.41.0` : synchro : un module peut envoyer en priorité ses messages courts (Polypode Quêtes : les journaux n'attendent plus la fin de la synchro de connexion).
`2.40.2` : infobulles : plus de mots seuls sur leur ligne, les textes longs étaient coupés deux fois.
`2.40.1` : infobulles du thème Polypode : bonne police aussi quand EllesmereUI est chargé (il reposait la sienne à l'ouverture), et son habillage des autres infobulles est laissé intact.
`2.40.0` : thème Polypode : les **infobulles** de Polypode et de ses modules prennent le fond, la bordure, la couleur de titre et la police du style choisi ; celles du jeu et des autres addons ne changent pas.
`2.39.1` : allemand : guillemets » « à la place de „ “, absents des polices du jeu.

`2.39.0` : « Personnages disponibles » : le clic droit demande toujours confirmation, avec ou sans leader dans l'équipe, et aussi sans équipe sélectionnée (création de l'équipe à son nom) ; « Nouvelle équipe » n'ajoute plus le personnage cliqué à l'équipe créée.

`2.38.1` : fenêtre d'ajout à une équipe : troisième bouton « Annuler » ; Échap ne lance plus « Nouvelle équipe ».

`2.38.0` : « Personnages disponibles » : le clic droit pour ajouter un personnage à une équipe qui a déjà un leader demande s'il faut l'y ajouter ou créer une nouvelle équipe (curseur dans « Nom de l'équipe », bouton « Créer » qui clignote en rouge ; le personnage rejoint l'équipe créée).

`2.37.2` : groupage automatique : un membre tout juste ajouté à l'équipe accepte l'invitation du leader même si elle arrive avant l'équipe (il l'attend jusqu'à 10 secondes) ; « Inviter l'équipe » envoie l'équipe avant les invitations.

`2.37.1` : synchro : l'annonce est chuchotée aux personnages de vos comptes même quand le client a un canal dédié, un groupe ou une guilde (avant, un client avec canal et un client sans canal ne se trouvaient pas) ; le canal saisi dans la fenêtre ou les options est enregistré aussi en cliquant ailleurs, plus seulement par Entrée.

`2.37.0` : option **Taille de la police du thème Polypode** (sous la police, 80 à 120 %, défaut 100 %) : tous les textes des fenêtres de Polypode et de ses modules grandissent ou rapetissent dans la même proportion, appliquée tout de suite ; grisée hors thème Polypode.
`2.36.2` : options **Style du thème Polypode**, **Police du thème Polypode** et **Style Plat : couleur par module** grisées (panneau d'options et petite fenêtre du clic droit) quand le thème de la session n'est pas Polypode (thème Automatique avec EllesmereUI ou ElvUI chargé, natif...) : elles y étaient sans effet. Leur description dit pourquoi.
`2.36.1` : **Police du thème Polypode** : le changement de police s'applique vraiment tout de suite aux fenêtres déjà ouvertes (il fallait les fermer et les rouvrir, ou `/reload`).
`2.36.0` : option **Police du thème Polypode** (Options > AddOns > Polypode, sous le style) : police du jeu (défaut), Alegreya Sans, Arial Narrow ou Fira Sans Light, plus fines, appliquée tout de suite à toutes les fenêtres de Polypode et de ses modules, avec le thème Polypode. Les modules passent leurs textes par `P.Font`.

`2.35.1` : WoW Forever, royaume vide : à la connexion, un personnage dont le royaume arrive vide n'est plus retiré de la liste (avec ses données dans les modules) quand on se connecte sur un autre ; il est fusionné dans sa fiche au royaume connu s'il en a une, sinon gardé. Un personnage créé depuis la mise à jour du jeu perdait ainsi ses profils (sauvegarde de Polypode Profil disparue).

`2.35.0` : interface manette de Blizzard (WoW Forever) : les menus du clic droit et les listes de choix de la petite fenêtre d'options sont désormais des fenêtres de Polypode ; le menu de Blizzard, ouvert par un addon, faisait bloquer le jeu à sa fermeture (« Polypode a été bloqué... », revenu à chaque fenêtre jusqu'au /reload, « Ignorer » sans effet). Un sous-menu s'ouvre à la place du menu, avec une ligne « Retour ». À la souris, rien ne change.
`2.34.0` : chaque personnage garde son identifiant WoW (GUID) dans ses réglages par personnage, à la connexion : le **Lanceur Multibox** s'en sert pour présélectionner le bon personnage au lancement d'un client. Rien ne change en jeu.
`2.33.0` : nouveaux défauts : thème **Automatique** (EllesmereUI ou ElvUI s'ils sont chargés sur le personnage, sinon le thème Polypode en style Chronique) et **boutons des modules en colonne** à gauche de la fenêtre (largeurs par défaut 600 / 500) ; repris une fois sur une installation existante (thème Polypode laissé par défaut → Automatique, boutons dans la barre de titre → colonne, largeurs restées à 720 / 620 → 600 / 500).
`2.32.1` : fusion des fiches en double : la fiche du personnage joué n'est jamais fusionnée dans une autre (menu de l'icône) ; les modules reportent leurs données sur la fiche gardée (Data 2.16, Suivi 2.20, Map 1.14, Profil 3.12).
`2.32.0` : WoW Forever : **fusion des fiches en double** d'un même personnage (même prénom et nom de famille) : proposée à la connexion (Oui / Non, Non retenu), icône devant ces fiches dans la liste pour fusionner plus tard (menu, plusieurs doublons possibles), équipes et compte WoW repris par la fiche gardée, `/poly annuler-fusion`.
`2.31.2` : WoW Forever : depuis la mise à jour du jeu du 17/11/2026, le nom du royaume peut arriver vide ; Polypode reprend le royaume connu du personnage au lieu de créer un doublon « Prénom- » (même personnage affiché deux fois), et retire à la connexion les doublons déjà créés (avec leurs données dans les modules).
`2.31.1` : colonne des boutons des modules (fenêtre Polypode et fenêtre unique) descendue de 10 pixels, sous l'ornement du coin de la fenêtre.
`2.31.0` : option **Fenêtre : boutons des modules en colonne** : boutons des modules dans une colonne sur le côté gauche de la fenêtre Polypode, comme en fenêtre unique, pour une fenêtre plus étroite (titre à gauche ; tiroirs et aimant contre la colonne).
`2.30.0` : thème Polypode : **listes déroulantes** habillées (bouton plat à chevron, bordure d'accent au survol, menu ouvert sur fond et bordure du style), dans Polypode et ses modules (Data, Photo, Suivi, petite fenêtre d'options).
`2.29.0` : placement **Fenêtre unique** (un module à la fois, au même endroit, colonne des modules sur le côté) ; tiroir : un deuxième module s'ouvre au bord gauche au lieu de fermer le premier ; redimensionner une fenêtre accrochée la garde accrochée (sans appel du module).
`2.28.0` : **placement des fenêtres** (option **Placement des fenêtres**) : tiroir contre la fenêtre Polypode (défaut, glisse depuis son bord), libre avec aimant (accroche gardée), ou libre ; pour les modules qui le demandent (Histoire d'abord).
`2.27.0` : **animation des fenêtres** (option **Animation des fenêtres**, tous les thèmes) : sortie du bouton cliqué (défaut), fondu et glissement, dépliage ou aucune, à l'ouverture et à la fermeture des fenêtres de Polypode et de ses modules.
`2.26.1` : infobulles plus hautes et moins larges : les longues descriptions sont coupées en lignes d'environ 60 caractères (Polypode et ses modules).
`2.26.0` : **thème Polypode** (option **Thème** : Polypode, Natif WoW, EllesmereUI ou ElvUI, après `/reload`) en trois styles changés à chaud : **Chronique** (bronze et or, par défaut), **Plat** (couleur par module en option) et **Fougère** ; fenêtres, cadres, boutons, croix, cases, champs et barres de défilement de Polypode et de ses modules. Avec EllesmereUI ou ElvUI, choisir leur thème pour retrouver leur skin.
`2.25.0` : **barres de données** : sources LibDataBroker « Polypode Team » (équipe, connectés / membres, leader ; personnage joué en mode solo ; clics : inviter, fenêtre, barre flottante), « Polypode Modules » (menu pour ouvrir un module ou ses options) et un raccourci par module, pour EllesmereUI DataBars, ElvUI, Titan Panel...
`2.24.0` : pour les modules : la petite fenêtre d'options peut porter des boutons d'action (utilisé par Map pour copier une disposition).
`2.23.1` : fenêtre principale : elle peut de nouveau être rendue plus étroite que sa barre de titre à la poignée ; ce choix est gardé à part en mode solo et hors mode solo, jusqu'au double-clic sur la barre de titre.
`2.23.0` : fenêtre principale : deux tailles mémorisées, une en mode solo et une hors mode solo (largeur et hauteur) ; au passage d'un mode à l'autre, la fenêtre reprend la taille de ce mode et s'élargit si besoin pour que toute la barre de titre soit lisible, même après un redimensionnement à la poignée, qui ne descend plus sous cette largeur.
`2.22.0` : barre flottante : au survol, deux petits boutons pour réduire la barre à l'icône (ou la rétablir) et changer la disposition des boutons des modules (à gauche, à droite, horizontal) en un clic ; ces deux réglages passent en tête de la petite fenêtre d'options.
`2.21.0` : hors mode solo, le personnage qui crée une équipe (champ « Nom de l'équipe ») en devient automatiquement membre et leader ; il peut ensuite s'en retirer.
`2.20.0` : barre flottante d'équipe réservée aux membres : hors mode solo, une équipe ne peut être sortie en barre ou affichée que si le personnage connecté en fait partie (sinon message pour l'y ajouter) ; infobulle de la poignée et position partagée (Maj + clic) suivent la même règle.
`2.19.0` : pour les modules : infobulle d'un bouton de module qui peut suivre le mode (interface manette ou souris), et texte commun « Clic droit : menu des actions ». Map, Suivi et Data adaptés à l'interface manette.
`2.18.0` : interface manette de Blizzard : le clic droit sur un personnage, un en-tête de compte, une équipe ou la barre flottante ouvre un menu de toutes ses actions (remplace Maj / Alt + clic et le double-clic), infobulles adaptées ; suppression d'une équipe depuis ce menu confirmée. Sans l'interface manette, rien ne change.
`2.17.0` : barre flottante plus facile à trouver : poignée visible à droite des équipes (et de votre personnage en mode solo), à tirer hors de la fenêtre ou à cliquer pour afficher / masquer la barre sans glisser (manette) ; bulle d'aide sur la poignée tant que la barre n'a jamais servi sur ce personnage.
`2.16.0` : premier lancement sur un personnage : halo et bulle d'aide sur la case « Solo » jusqu'au choix solo / multi ; fenêtre principale élargie à l'ouverture pour que toute sa barre de titre soit lisible (en solo comme en multi), tant que sa largeur n'a pas été choisie à la poignée.
`2.15.6` : licence libre **GNU GPL version 3** (fichier `LICENSE`).
`2.15.5` : raccourci « Se nommer leader de l'équipe » : sans effet en mode solo, et refusé si le personnage n'est pas déjà membre de l'équipe sélectionnée (un appui involontaire l'y ajoutait et lui donnait l'équipe).
`2.15.4` : plus d'avertissements « Bindings.xml : Unrecognized XML: Binding » (fichier des raccourcis retiré de la liste du `.toc` : le jeu le charge tout seul ; raccourcis inchangés).
`2.15.3` : WoW Forever : la synchro entre vos clients passe de nouveau. Le jeu nomme maintenant l'expéditeur « Prénom Nom » ; Polypode y ajoutait un royaume (« Naomi Nagatà-CAMWOWEU4Realm7PvE ») : chuchotements perdus, voyant « Seul » alors que l'autre client répondait, équipes et profils non reçus. Noms comparés et chuchotés en « Prénom Nom ».
`2.15.2` : « Inviter l'équipe » quand tous les autres membres sont déjà groupés : le message le dit et les nomme (au lieu de « Aucun membre de l'équipe à inviter »).
`2.15.1` : interface manette de WoW Forever (bêta) : plus de « Polypode a été bloqué à cause d'une action qui n'est utilisable que par l'IU de Blizzard » ; dans ce mode, Polypode ne ferme plus lui-même les fenêtres du jeu (dialogue de PNJ fermé par le leader, invitation de groupe acceptée, confirmation de cinématique) et laisse les films au joueur ; une action bloquée par le jeu est désormais nommée dans le chat.
`2.15.0` : synchro : « Ajouter la cible » relève le bon royaume (WoW Forever, autre royaume) et un ajout à la main est fusionné avec la vraie entrée du personnage dès qu'il s'annonce (plus de doublon) ; sans groupe, canal dédié ni guilde commune, annonce chuchotée aux personnages de vos comptes (connexion, ouverture de la fenêtre) ; une équipe créée ou modifiée part aussitôt aux membres groupés ; voyant de synchro dans la barre de titre (À jour / Synchro / Seul) ; bouton « ? » à gauche de « En Jeu » (hors mode solo) : règles de la liste des personnages et des sauvegardes à plusieurs comptes.
`2.14.0` : options : boutons des modules réglables un par un, séparément pour la fenêtre Polypode et pour la barre d'équipe : affichage, ordre (flèches ▲ ▼), côté du titre pour la fenêtre (à gauche ou à droite), boutons « Tous » / « Aucun ».

`2.13.0` : synchro entre fenêtres environ 8 fois plus rapide quand il y a beaucoup à échanger (première connexion de deux comptes) : envoi réparti sur 8 canaux de messages au lieu d'un, et annonces, équipes et actions du leader envoyées avant les données des compagnons. Toutes les fenêtres doivent avoir cette version.

`2.12.1` : barre d'équipe (détails) : le % d'XP n'est plus affiché au niveau maximum de l'extension (le test du niveau maximum ne fonctionnait pas).

`2.12.0` : double-clic sur la barre de titre d'une fenêtre : retour à sa taille par défaut (fenêtre principale, et fenêtres des modules par `P.EnableTitleDoubleClick`).
`2.11.1` : langue choisie appliquée dès le chargement de Polypode (SavedVariables lues avant les fichiers : `LoadSavedVariablesFirst`), pour tous les textes de Polypode et de ses modules ; chemins des fichiers de langue compatibles macOS.
`2.11.0` : Polypode en italien et en portugais du Brésil ; mots de souris italiens et portugais en bleu dans les infobulles. *Italian and Brazilian Portuguese translations.*
`2.10.0` : Polypode en allemand et en espagnol (l'espagnol d'Amérique latine aussi), au choix dans « Langue / Language » ; mots de souris allemands et espagnols en bleu dans les infobulles. *German and Spanish translations.*
`2.9.0` : sélecteur de langue propre à Polypode et à ses modules, indépendant de celle du jeu (option « Langue / Language », `/poly langue fr|en|auto`, après `/reload`). *Language selector, independent from the game's.*
`2.8.1` : en anglais, options citant les modules sous leur nom anglais (Tracker, Profiles...).
`2.8.0` : Polypode en anglais (langue du jeu, anglais pour les autres langues), alias anglais des commandes `/poly comptes` et `/poly retirer-compte`, traductions ouvertes aux addons compagnons ; « Maj + clic » après un retour à la ligne d'une infobulle de nouveau entièrement en bleu. *Polypode in English (game language, English for other languages).*
`2.7.0` : clic droit sur le bouton « Options » de la fenêtre principale : raccourcis clavier de WoW, ouverts sur la section Polypode.
`2.6.0` : personnages disponibles : bouton « En Jeu » (à gauche de « Tout replier »), qui n'affiche que les personnages connectés ; actif par défaut en mode solo, inactif sinon, mémorisé pour chaque mode.
`2.5.0` : les addons compagnons peuvent placer un bouton à gauche du titre, après la case « Solo » (bouton « Grille » de Polypode Suivi).
`2.4.0` : Alt + clic sur l'en-tête d'un compte (« Personnages disponibles » regroupés par compte) : renommer le compte pour tous ses personnages, ou le regrouper avec un compte existant.
`2.3.0` : import d'une liste de personnages (`/poly import`, bouton « Importer des personnages » des options) et programme `tools/import_bnet.py` qui la récupère auprès de Blizzard.
`2.2.4` : WoW Forever : les raccourcis Suivre et Assister visent le leader par « Prénom Nom » (« Prénom-Nom » donnait « Unité inconnue »).
`2.2.3` : WoW Forever : les membres du groupe sont reconnus par prénom et nom de famille (barre d'équipe : état et barre de vie ; présence dans « Personnages disponibles » ; raccourcis Barbare et Train ; partage des quêtes ; disposition de la barre).
`2.2.2` : WoW Forever : chuchotements de synchro (équipes, sélection à l'invitation...), macros Suivre / Assister et reconnaissance de l'expéditeur passent par « Prénom-Nom » (sur Forever, ce qui suit le tiret est le nom de famille, pas le royaume).
`2.2.1` : WoW Forever : les invitations de l'équipe (bouton, raccourci, barre, groupage automatique) passent par « Prénom Nom », comme le jeu l'attend ; le groupage automatique reconnaît aussi le leader sous ce nom.
`2.2.0` : confirmation avant de retirer un personnage d'une équipe (clic gauche dans « Personnages disponibles », clic droit dans « Personnages de l'équipe »).
`2.1.3` : annonce au groupe quand il s'agrandit : un personnage groupé après sa connexion (sans canal dédié ni guilde commune) reçoit désormais les équipes.
`2.1.2` : « Personnages disponibles : regrouper par compte » coché par défaut sur les nouveaux personnages (les autres gardent leur réglage).
Du plus récent au plus ancien (d'après l'historique des commits).

`2.1.1` : présentation : remerciements, addons compagnons et mode solo (Monopode).
`2.1.0` : mode solo : le titre de la fenêtre devient « Monopode ».
`2.0.0` : première version publique (release GitHub v2.0.0), avec Polypode Data, Polypode Profil et Polypode Suivi 2.0.0.
`0.60.2` : barre réduite : Maj + clic droit sur l'icône masque la barre flottante (pas de croix dans ce mode).
`0.60.1` : infobulles : « cliquable », « glisser » (et « glissez »...) et « glisser/déposer » aussi en bleu, comme les clics.
`0.60.0` : notions de clic en bleu dans toutes les infobulles (`P.ShowTooltip`, `P.ColorClicks`, aussi pour les modules) ; correctif : infobulles de la barre flottante et de son icône perdues après un déplacement par l'icône (barre réduite).
`0.59.0` : barre flottante réduite à l'icône (option), boutons des modules en rangée horizontale (au-dessus de la barre, ou à droite de l'icône en barre réduite) ; Alt + clic sur l'icône pour figer.
`0.58.1` : mode solo : bouton « Ajouter la cible » masqué, la liste des personnages remonte à sa place.
`0.58.0` : `P.RegisterQuestLogCallback` (journal de quêtes reçu ou modifié) pour le panneau « Quêtes » de Polypode Suivi ; Polypode Quêtes obsolète.
`0.57.0` : petite fenêtre d'options au clic droit sur l'icône de la barre flottante (au lieu du panneau de WoW) ; `P.ToggleOptionsPopup` pour les modules.
`0.56.1` : barre flottante : clic droit sur l'icône Polypode = options de Polypode.
`0.56.0` : listes défilantes : hauteur de ligne réglable (`opts.rowHeight` de `P.CreateScrollList`), pour l'affichage en icônes de Polypode Data.
`0.55.1` : fenêtres de Polypode et des modules toujours au premier plan avec tout leur contenu (plus de textes mélangés entre fenêtres superposées).
`0.55.0` : raccourcis « Barbare » (suivre un joueur du groupe au hasard) et « Train » (suivre un joueur du groupe que personne ne suit), message `FOLLOWING`.
`0.54.2` : mode solo : fenêtre de 700 px par défaut, la case Solo ne touche plus le titre (annulée le jour même : retour à 620 px, version de nouveau 0.54.1).
`0.54.1` : case Solo : libellé écarté de 5 px de la case (skin EllesmereUI).
`0.54.0` : mode solo : fenêtre réduite aux personnages disponibles, barre flottante du personnage joué.
`0.53.3` : P.SkinCheckBox : cases à cocher skinnées EllesmereUI / ElvUI.
`0.53.2` : fenêtre principale en strate HIGH, devant les barres d'action.
`0.53.1` : personnages disponibles : bouton « Tout replier » des comptes.
`0.53.0` : Maj + clic : supprimer un personnage et ses données.
`0.52.1` : barre flottante : pas d'infobulle pendant son déplacement.
`0.52.0` : barre flottante : colonne des boutons des modules.
`0.51.4` : listes : lignes d'infobulle sur deux colonnes.
`0.51.3` : P.SkinDropdown : listes déroulantes habillées par EllesmereUI / ElvUI.
`0.51.2` : P.IsCharacterConnected exposé aux addons compagnons.
`0.51.1` : liste défilante : pas d'infobulle si opts.tooltip ne renvoie rien.
`0.51.0` : points d'extension de synchro pour les addons compagnons.
`0.50.1` : renommer une équipe par double-clic au lieu de Ctrl + clic.
`0.50.0` : date de création des équipes dans leur infobulle.
`0.49.2` : personnages disponibles : clic droit ajoute, clic gauche retire.
`0.49.1` : clic droit sans équipe sélectionnée : équipe créée avec ce personnage pour leader.
`0.49.0` : fenêtre « Quêtes de l'équipe » sortie dans l'addon Polypode Quêtes.
`0.48.3` : regroupement par compte WoW seulement, plus par compte Battle.net.
`0.48.2` : compte WoW : saisie enregistrée aussi en quittant le champ.
`0.48.1` : champ « Compte WoW de ce personnage » dans les options.
`0.48.0` : personnages disponibles regroupés par compte, en option.
`0.47.0` : mode photo sorti dans l'addon séparé Polypode Photo.
`0.46.1` : mode photo : option pour afficher les familiers.
`0.46.0` : mode photo : 168 écrans de chargement en fond, sans déformation.
`0.45.4` : mode photo : illustrations du guide étendues à tout l'écran.
`0.45.3` : mode photo : déplacer chaque personnage par glisser.
`0.45.2` : mode photo : zoom à la molette sur chaque personnage.
`0.45.1` : mode photo : fonds tirés du guide de l'aventurier.
`0.45.0` : mode photo : options par clic droit sur le bouton « Photo ».
`0.44.0` : barre d'équipe : clignotement si la durabilité est sous un seuil.
`0.43.2` : leader toujours en tête des personnages de l'équipe.
`0.43.1` : personnages disponibles : connectés en tête, déconnectés grisés.
`0.43.0` : WoW Forever : affichage « Prénom Nom » des personnages.
`0.42.1` : pas de fausse alerte « ne suit plus » en relançant le suivi.
`0.42.0` : prise en charge de WoW Forever (Interface 16001).
`0.41.1` : icône Polypode à gauche de la barre flottante d'équipe.
`0.41.0` : fenêtre « Quêtes de l'équipe » : quêtes du leader manquantes chez les membres.
`0.40.0` : mode photo : membres du groupe en pied, interface masquée.
`0.39.1` : option pour masquer la barre de vie de la barre flottante d'équipe.
`0.39.0` : état des membres dans la barre flottante d'équipe.
`0.38.0` : alerte « ne suit plus » en option.
`0.37.0` : renommer une équipe par Ctrl + clic gauche.
`0.36.0` : Maj + clic sur la barre flottante : partager sa disposition à l'équipe.
`0.35.0` : barre d'équipe : niveau, % d'XP et niveau d'objet des membres.
`0.34.0` : partage automatique des quêtes du leader aux membres qui ne l'ont pas.
`0.33.2` : marge droite réduite dans la barre flottante d'équipe.
`0.33.1` : clic gauche sur la barre flottante d'équipe : inviter l'équipe.
`0.33.0` : infobulle façon liste d'amis pour les membres non groupés.
`0.32.3` : infobulle WoW complète des personnages groupés dans la barre flottante.
`0.32.2` : leader surligné en doré dans la barre flottante d'équipe.
`0.32.1` : infobulle du canal dédié : canal optionnel, grouper reste le plus simple.
`0.32.0` : barre flottante d'équipe redimensionnable et verrouillable.
`0.31.1` : « Personnages trouvés » devient « Personnages disponibles », tri alphabétique.
`0.31.0` : suppression d'équipe par Maj + clic gauche.
`0.30.1` : croix de la barre flottante d'équipe skinnée EllesmereUI/ElvUI.
`0.30.0` : barre flottante de l'équipe sélectionnée.
`0.29.1` : fenêtre de gestion des comptes autorisés.
`0.29.0` : autorisation d'autres comptes Battle.net vus sur le canal dédié.
`0.28.0` : canal dédié commun aux comptes pour les annonces de connexion.
`0.27.1` : clic droit sur une équipe pour la désélectionner.
`0.27.0` : groupage automatique de l'équipe à la connexion.
`0.26.0` : son de l'équipe piloté par le leader : volume et coupure.
`0.25.0` : gouffres (entrée, sortie) et portails d'instance suivis du leader.
`0.24.0` : vol automatique chez le maître de vol.
`0.23.0` : passage automatique des cinématiques.
`0.22.0` : dialogues de PNJ : options de dialogue et fermeture de DialogueUI.
`0.21.0` : sélection automatique des quêtes dans les dialogues de PNJ.
`0.20.0` : validation automatique des quêtes du leader.
`0.19.0` : acceptation automatique des quêtes du leader.
`0.18.2` : libellés des raccourcis sans le préfixe « Polypode: ».
`0.18.1` : option « Attaquer après l'assistance » (/startattack).
`0.18.0` : raccourcis clavier : se nommer leader, suivre, assister, inviter.
`0.17.2` : sélection d'équipe mémorisée par personnage.
`0.17.1` : option « Mode debug » dans le panneau d'options.
`0.17.0` : bouton « Options » dans la fenêtre principale.
`0.16.1` : retrait du bouton « Actualiser ».
`0.16.0` : bouton « Actualiser » : liste des personnages connectés.
`0.15.0` : bouton « Ajouter la cible » et roster synchronisé.
`0.14.1` : « Inviter l'équipe » réservé au leader de l'équipe.
`0.14.0` : synchro automatique et versionnée des équipes (corrige leur perte).
`0.13.0` : synchronisation de l'équipe vers les Polypode des membres.
`0.12.0` : bouton « Inviter l'équipe » dans le cadre des personnages.
`0.11.1` : suppression du leader global au profit du leader par équipe.
`0.11.0` : leader par équipe au clic gauche.
`0.10.3` : infobulle personnage : nom, rappels de clic, puis équipes.
`0.10.2` : infobulles d'aide au survol des personnages.
`0.10.1` : clic droit sur un membre de l'équipe pour le retirer.
`0.10.0` : membres d'équipe : ajout/retrait au clic sur les personnages trouvés.
`0.9.0` : sélection d'une équipe au clic, cadre « Personnages de l'équipe ».
`0.8.0` : équipes : création par saisie, fenêtre à trois cadres.
`0.7.0` : fenêtre principale redimensionnable.
`0.6.0` : listes défilantes sans limite dans la fenêtre principale.
`0.5.0` : fenêtre à deux cadres : personnages trouvés / équipes gérées.
`0.4.0` : panneau d'options et /poly minimap.
`0.3.0` : bouton de minimap (icône main) ouvrant la fenêtre.
`0.2.0` : sync : token d'équipe BattleTag et réponse aux annonces.

---

## Remerciements

Inspiré des addons multibox TeamManager, M.A.M.A. et DynamicBoxer (MooreaTV) et EMA
(Ebony/Blossom).
