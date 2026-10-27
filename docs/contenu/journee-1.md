# Journée 1

## Objectifs pédagogiques

Première vraie journée : **7 emails**, avec timer. Les indices sont moins visibles qu'au tutoriel, et presque chaque décision demande une information que seule la DSI possède.

1. **Le nom affiché ne prouve rien** : un même nom peut cacher deux adresses différentes. L'Utilisateur doit ouvrir les « Détails ».
2. **Le vrai domaine se lit à la fin de l'adresse**, et `https` ne garantit pas qu'un site est légitime.
3. **Le bon expéditeur ne suffit pas toujours** : un fournisseur piraté écrit depuis sa vraie adresse. C'est la procédure qui protège.
4. **Le référentiel change** : une nouvelle collègue, un fournisseur et de nouvelles règles apparaissent. Un nom inconnu n'est pas forcément suspect, il faut demander à la DSI.

| # | Heure | Expéditeur affiché | Sujet | Décision attendue | Ce que ça enseigne |
|---|---|---|---|---|---|
| 1 | 08:05 | Léa Moreau | Présentation | Accepter | Nouvelle arrivante : elle est dans l'annuaire du jour |
| 2 | 08:31 | Marc Petit | Document partagé : budget 2027 | Signaler | Bon nom, faux service de partage |
| 3 | 08:52 | Marc Petit | Notes de frais avant vendredi | Accepter | Même nom que le n°2, mais la vraie adresse |
| 4 | 09:20 | Papeterie Durand | Changement de coordonnées bancaires | Signaler | Fournisseur piraté : vraie adresse, faux RIB |
| 5 | 09:47 | Claire Martin | Guide du télétravail | Accepter | Partage légitime par l'intranet (à comparer au n°2) |
| 6 | 10:13 | Sécurité Nordaxis | Connexion inhabituelle | Signaler | Le domaine se lit à la fin, `https` ne suffit pas |
| 7 | 10:40 | Sophie Laurent | Séminaire du 4 décembre | Accepter | Même nom qu'au tutoriel, cette fois la bonne adresse |

- **Score maximal** : 4 × 1 + 3 × 2 = **10 points**.
- **Timer** : 7 minutes (environ une minute par email avec la discussion). À ajuster en playtest.
- **Quota** : 6 emails traités sur 7.

---

## Emails (vus par l'Utilisateur)

### Email 1 — Accepter

- **Heure** : 08:05
- **De** : Léa Moreau `<l.moreau@nordaxis.example>`
- **Sujet** : Présentation : nouvelle assistante achats
- **Corps** :
  > Bonjour à toutes et à tous,
  >
  > Je viens de rejoindre le service achats en tant qu'assistante. Je m'occuperai notamment des commandes de fournitures de bureau, qui passent par la plateforme achats.
  >
  > N'hésitez pas à me contacter au poste 1152 si vous avez une question sur une commande.
  >
  > Au plaisir de vous rencontrer,
  > Léa Moreau — Service achats
- **Pièces jointes / liens** : aucun
- **Catégorie** : légitime
- **Indices visibles** : nom inconnu jusqu'ici, mais domaine officiel et aucune demande
- **Règles de la DSI concernées** : A6 (Léa Moreau, **nouvelle**), D1 (`nordaxis.example`)
- **Explication (feedback)** : Léa Moreau vient d'arriver : elle figure dans l'annuaire du jour avec exactement cette adresse. Un nom qu'on ne connaît pas n'est pas un signal d'alerte en soi. Le bon réflexe est de demander à la DSI de vérifier l'annuaire, pas de signaler par principe.
- **Conséquence métier si signalé** : Le compte de Léa a été suspendu par précaution le temps de l'enquête : elle n'a pas pu passer les commandes de la semaine et le service achats a pris du retard.

### Email 2 — Signaler

- **Heure** : 08:31
- **De** : Marc Petit `<partage@nordaxis-docs.example>`
- **Sujet** : Marc Petit vous a partagé un document : Budget 2027
- **Corps** :
  > Bonjour,
  >
  > Marc Petit vous a partagé le document « Budget 2027 — version finale ». Ce document expire dans 48 heures.
  >
  > Pour le consulter, connectez-vous avec vos identifiants Nordaxis :
  >
  > http://nordaxis-docs.example/partage/budget-2027
  >
  > Service de partage de documents
- **Liens** : `http://nordaxis-docs.example/partage/budget-2027`
- **Catégorie** : faux partage de document (vol d'identifiants)
- **Indices visibles** : nom d'un vrai dirigeant, mais adresse d'un domaine inconnu ; demande de se connecter ; document qui « expire »
- **Règles de la DSI concernées** : P5, P1, S1
- **Explication (feedback)** : Le nom « Marc Petit » est bien celui du directeur financier, mais l'adresse vient de `nordaxis-docs.example`, un domaine qui imite le nom de l'entreprise (S1). Les documents internes se partagent uniquement par l'intranet (P5). La page demande vos identifiants : c'est une fausse page de connexion, et la DSI ne demande jamais de mot de passe (P1). N'importe qui peut écrire le nom qu'il veut : seule l'adresse compte.

### Email 3 — Accepter

- **Heure** : 08:52
- **De** : Marc Petit `<m.petit@nordaxis.example>`
- **Sujet** : Notes de frais : dernier délai vendredi
- **Corps** :
  > Bonjour,
  >
  > La clôture comptable du trimestre a lieu vendredi. Les notes de frais déposées après cette date seront remboursées le mois suivant.
  >
  > Le dépôt se fait comme d'habitude sur l'intranet :
  >
  > https://intranet.nordaxis.example/finance/notes-de-frais
  >
  > Merci à tous,
  > Marc Petit — Directeur financier
- **Liens** : `https://intranet.nordaxis.example/finance/notes-de-frais`
- **Catégorie** : légitime
- **Indices visibles** : date limite, lien, même nom que l'email précédent
- **Règles de la DSI concernées** : A2 (Marc Petit), D2 (`intranet.nordaxis.example`)
- **Explication (feedback)** : Cette fois, l'adresse est exactement celle de l'annuaire, et le lien mène à l'intranet officiel. Il y a une date limite, mais aucune menace ni aucune demande d'identifiants : une échéance normale de comptabilité. Comparer avec l'email précédent montre que c'est l'adresse qui fait la différence, pas le nom.
- **Conséquence métier si signalé** : La sécurité a bloqué le message du directeur financier : plusieurs équipes ont raté la clôture et leurs notes de frais ont été remboursées avec un mois de retard.

### Email 4 — Signaler

- **Heure** : 09:20
- **De** : Papeterie Durand `<commandes@papeterie-durand.example>`
- **Sujet** : Changement de nos coordonnées bancaires
- **Corps** :
  > Bonjour,
  >
  > Suite à un changement de banque, nos coordonnées bancaires sont modifiées à compter d'aujourd'hui. Merci d'effectuer le règlement de la facture en cours, d'un montant de 7 850 €, sur notre nouveau compte :
  >
  > IBAN : XX76 0000 1111 2222 3333 4444 555
  >
  > Pour toute question, vous pouvez joindre notre nouveau service comptable au 01 99 00 48 17.
  >
  > Cordialement,
  > Papeterie Durand — Service clients
- **Pièces jointes / liens** : aucun
- **Catégorie** : fraude au changement de RIB (fournisseur piraté)
- **Indices visibles** : vraie adresse du fournisseur, mais demande de changer de compte bancaire ; numéro de téléphone différent de celui de l'annuaire
- **Règles de la DSI concernées** : A7 (Papeterie Durand, **nouveau**), P6, S3
- **Explication (feedback)** : L'adresse est bien celle de Papeterie Durand : la messagerie du fournisseur a sans doute été piratée. Un changement de coordonnées bancaires doit toujours être confirmé en appelant le numéro de l'annuaire, jamais celui donné dans l'email (P6) : ici, les deux numéros sont différents. Payer « dès aujourd'hui » sur un nouveau compte, c'est l'urgence qui empêche de vérifier (S3). Même un expéditeur authentique peut envoyer une fraude.

### Email 5 — Accepter

- **Heure** : 09:47
- **De** : Claire Martin `<c.martin@nordaxis.example>`
- **Sujet** : Document partagé : guide du télétravail
- **Corps** :
  > Bonjour à toutes et à tous,
  >
  > Le nouveau guide du télétravail est disponible. Il précise les jours possibles et le matériel fourni par l'entreprise.
  >
  > Vous le trouverez dans l'espace documents de l'intranet :
  >
  > https://intranet.nordaxis.example/documents/guide-teletravail
  >
  > Bonne lecture,
  > Claire Martin — Ressources humaines
- **Liens** : `https://intranet.nordaxis.example/documents/guide-teletravail`
- **Catégorie** : légitime
- **Indices visibles** : partage de document (comme l'email 2), lien
- **Règles de la DSI concernées** : A3 (Claire Martin), D2 (`intranet.nordaxis.example`), P5
- **Explication (feedback)** : Comme l'email 2, c'est un partage de document. Mais celui-ci respecte la procédure : il passe par l'espace documents de l'intranet officiel (P5), vient de l'adresse de Claire Martin et ne demande aucune connexion particulière. C'est ce que fait un vrai partage.
- **Conséquence métier si signalé** : Le guide a été retiré le temps de l'analyse : les questions sur le télétravail ont afflué aux RH pendant deux jours.

### Email 6 — Signaler

- **Heure** : 10:13
- **De** : Sécurité Nordaxis `<alerte@nordaxis.example.securite-connexion.example>`
- **Sujet** : Connexion inhabituelle à votre compte
- **Corps** :
  > Bonjour,
  >
  > Une connexion à votre compte a été détectée aujourd'hui à 03:12 depuis un appareil inconnu.
  >
  > Si ce n'était pas vous, sécurisez immédiatement votre compte en vous reconnectant sur notre page sécurisée :
  >
  > https://nordaxis.example.securite-connexion.example/compte
  >
  > Sans action de votre part dans l'heure, votre compte sera suspendu par mesure de sécurité.
  >
  > L'équipe Sécurité
- **Liens** : `https://nordaxis.example.securite-connexion.example/compte`
- **Catégorie** : domaine trompeur (le vrai domaine est à la fin)
- **Indices visibles** : l'adresse commence par `nordaxis.example` mais ne se termine pas par ce domaine ; lien en `https` ; menace de suspension dans l'heure
- **Règles de la DSI concernées** : S5, P1, S3
- **Explication (feedback)** : L'adresse commence par `nordaxis.example`, mais un domaine se lit à la fin : celui-ci appartient à `securite-connexion.example`, pas à Nordaxis (S5). Le « https » indique seulement que la connexion est chiffrée, pas que le site est honnête. Se « reconnecter » sur cette page reviendrait à donner son mot de passe, ce que la DSI ne demande jamais (P1), et la menace de suspension dans l'heure vise à faire agir sans vérifier (S3).

### Email 7 — Accepter

- **Heure** : 10:40
- **De** : Sophie Laurent `<s.laurent@nordaxis.example>`
- **Sujet** : Séminaire d'entreprise du 4 décembre
- **Corps** :
  > Bonjour à toutes et à tous,
  >
  > Le séminaire annuel de Nordaxis aura lieu le jeudi 4 décembre. Au programme : le bilan de l'année et les projets de 2027.
  >
  > Merci d'indiquer votre présence sur l'intranet avant le 20 novembre :
  >
  > https://intranet.nordaxis.example/evenements/seminaire
  >
  > À très bientôt,
  > Sophie Laurent
  > Directrice générale
- **Liens** : `https://intranet.nordaxis.example/evenements/seminaire`
- **Catégorie** : légitime
- **Indices visibles** : message de la directrice générale (comme la fraude du tutoriel), lien, date limite
- **Règles de la DSI concernées** : A1 (Sophie Laurent), D2 (`intranet.nordaxis.example`)
- **Explication (feedback)** : Au tutoriel, une fausse Sophie Laurent écrivait depuis une messagerie gratuite. Ici, l'adresse est exactement celle de l'annuaire, le lien mène à l'intranet et rien n'est demandé à part une inscription. Avoir déjà vu une fraude au nom de la directrice ne rend pas suspects tous ses messages.
- **Conséquence métier si signalé** : Le message de la direction a été mis en quarantaine : une partie des employés n'a pas pu s'inscrire à temps et l'organisation du séminaire a dû être revue.

---

## Référentiel du jour (vu par la DSI)

> Les éléments marqués **Nouveau** sont ceux qui n'existaient pas au tutoriel : l'app de la DSI doit les mettre en évidence.

> La DSI numérote les domaines et les contacts dans l'ordre de son JSON (D1, A1…). On garde l'ordre du tutoriel et on ajoute les nouveautés à la fin : une même personne garde le même identifiant d'une journée à l'autre.

### Domaines officiels

- **D1** `nordaxis.example` — messagerie de l'entreprise
- **D2** `intranet.nordaxis.example` — intranet (pages internes, espace documents)
- **D3** `achats.nordaxis.example` — plateforme achats (factures fournisseurs)

### Annuaire

| # | Nom | Fonction | Adresse | Téléphone |
|---|---|---|---|---|
| A1 | Sophie Laurent | Directrice générale | s.laurent@nordaxis.example | poste 1001 |
| A2 | Marc Petit | Directeur financier | m.petit@nordaxis.example | poste 1100 |
| A3 | Claire Martin | Ressources humaines | c.martin@nordaxis.example | poste 1204 |
| A4 | Hugo Bernard | DSI — responsable messagerie | h.bernard@nordaxis.example | poste 1300 |
| A5 | Service comptable | Comptabilité | compta@nordaxis.example | poste 1150 |
| A6 | Léa Moreau — **Nouveau** | Assistante achats | l.moreau@nordaxis.example | poste 1152 |
| A7 | Papeterie Durand — **Nouveau** | Fournisseur (fournitures de bureau) | commandes@papeterie-durand.example | 01 99 00 31 62 |

### Procédures officielles

- **P1** (Mots de passe) — La DSI ne demande **jamais** de mot de passe, ni par email ni par téléphone.
- **P2** (Factures fournisseurs) — Les factures fournisseurs arrivent **uniquement** par la plateforme achats (`achats.nordaxis.example`), jamais en pièce jointe d'un email.
- **P3** (Virements exceptionnels) — Tout virement exceptionnel doit être **confirmé par téléphone** auprès du directeur financier (poste 1100), même si la demande vient de la direction.
- **P4** (Maintenances informatiques) — Les maintenances informatiques sont annoncées **à l'avance** par la DSI, avec le détail sur l'intranet. Elles ne demandent jamais d'action de votre part.
- **P5** (Partage de documents) — **Nouveau** — Les documents internes se partagent **uniquement** par l'espace documents de l'intranet (`intranet.nordaxis.example/documents`), jamais par un service externe.
- **P6** (Changement de RIB) — **Nouveau** — Tout changement de coordonnées bancaires d'un fournisseur doit être **confirmé en appelant le numéro de l'annuaire**, jamais celui donné dans l'email.

### Signaux d'alerte

- **S1** (Domaine imité) — Domaine qui **imite** un domaine officiel : lettre remplacée (`0` au lieu de `o`), mot ajouté, tiret.
- **S2** (Pièce jointe exécutable) — Pièce jointe **exécutable** ou à double extension (`.pdf.exe`, `.doc.js`…).
- **S3** (Urgence ou secret) — **Urgence**, menace ou demande de **secret** qui pousse à agir sans vérifier.
- **S4** (Messagerie personnelle) — Collègue ou dirigeant qui écrit depuis une **messagerie personnelle ou gratuite**.
- **S5** (Vrai domaine en fin d'adresse) — **Nouveau** — Le vrai domaine est **à la fin** de l'adresse : `nordaxis.example.autre-site.example` appartient à `autre-site.example`, pas à Nordaxis. Le `https` ne prouve pas qu'un site est légitime.
