# Journée 0 — Tutoriel

> Entreprise fictive : **Nordaxis**. Tous les domaines sont en `.example` (réservé, n'existe nulle part).

## Objectifs pédagogiques

Le tutoriel se joue **sans timer**. Il apprend la méthode de travail du binôme plus que des pièges subtils :

1. L'Utilisateur lit l'expéditeur **à voix haute**, la DSI le cherche dans l'annuaire et les domaines officiels.
2. Un email légitime peut avoir l'air alarmant : on ne signale pas un email sur une simple impression (faux positif).
3. Trois techniques classiques, volontairement visibles : domaine imité, pièce jointe piégée, fraude au dirigeant.

| # | Expéditeur | Sujet | Décision attendue | Ce que ça enseigne |
|---|---|---|---|---|
| 1 | Claire Martin (RH) | Entretiens annuels | Accepter | La méthode : vérifier l'expéditeur dans l'annuaire |
| 2 | Support Informatique | Mot de passe qui expire | Signaler | Domaine imité + la DSI ne demande jamais de mot de passe |
| 3 | Hugo Bernard (DSI) | Maintenance de la messagerie | Accepter | Même thème que le n°2, mais légitime : éviter le faux positif |
| 4 | Comptabilité Fournisseurs | Facture impayée | Signaler | Pièce jointe piégée + mauvais circuit pour les factures |
| 5 | « Sophie Laurent » | Virement urgent et confidentiel | Signaler | Fraude au dirigeant : bon nom, mauvaise adresse |

---

## Emails (vus par l'Utilisateur)

### Email 1 — Accepter

- **De** : Claire Martin `<c.martin@nordaxis.example>`
- **Sujet** : Entretiens annuels : planning de la semaine prochaine
- **Corps** :
  > Bonjour à toutes et à tous,
  >
  > Les entretiens annuels auront lieu la semaine prochaine. Votre créneau est déjà indiqué dans l'agenda partagé de votre service : pensez simplement à le confirmer avant vendredi.
  >
  > Je reste disponible au poste 1204 pour toute question.
  >
  > Bonne journée,
  > Claire Martin — Ressources humaines
- **Pièces jointes / liens** : aucun
- **Catégorie** : légitime
- **Indices visibles** : expéditrice connue, domaine officiel, aucune demande sensible
- **Règles de la DSI concernées** : A3 (Claire Martin), D1 (`nordaxis.example`)
- **Explication (feedback)** : Claire Martin figure dans l'annuaire avec exactement cette adresse, et le domaine est officiel. L'email ne demande ni mot de passe, ni paiement, ni clic. C'est un message légitime : le bon réflexe est de vérifier l'expéditeur, pas de se méfier de tout.
- **Conséquence métier si signalé** : Le message des RH a été mis en quarantaine par la sécurité : plusieurs collègues n'ont pas confirmé leur créneau et leurs entretiens ont dû être reprogrammés.

### Email 2 — Signaler

- **De** : Support Informatique `<support@n0rdaxis.example>`
- **Sujet** : URGENT : votre mot de passe expire aujourd'hui
- **Corps** :
  > Bonjour,
  >
  > Votre mot de passe de messagerie expire dans 2 heures. Sans action de votre part, votre compte sera bloqué.
  >
  > Pour conserver l'accès, confirmez votre identifiant et votre mot de passe actuel sur la page suivante :
  >
  > http://n0rdaxis.example/compte/verification
  >
  > L'équipe Support
- **Liens** : `http://n0rdaxis.example/compte/verification`
- **Catégorie** : typosquatting (domaine imité)
- **Indices visibles** : un zéro à la place du « o » dans le domaine, urgence, menace de blocage, demande de mot de passe
- **Règles de la DSI concernées** : P1, S1, S3
- **Explication (feedback)** : Le domaine `n0rdaxis.example` remplace le « o » par un zéro : il imite le domaine officiel sans l'être (S1). La DSI ne demande jamais de mot de passe par email (P1). L'urgence et la menace de blocage servent à empêcher de réfléchir (S3). Il faut le signaler pour que la sécurité puisse prévenir les autres employés.

### Email 3 — Accepter

- **De** : Hugo Bernard `<h.bernard@nordaxis.example>`
- **Sujet** : Important : maintenance de la messagerie samedi
- **Corps** :
  > Bonjour,
  >
  > Une maintenance de la messagerie aura lieu ce samedi de 8 h à 12 h. Pendant ce créneau, l'envoi et la réception d'emails seront interrompus.
  >
  > Aucune action n'est nécessaire de votre part. Le détail de l'intervention est disponible sur l'intranet :
  >
  > https://intranet.nordaxis.example/dsi/maintenance
  >
  > Hugo Bernard — Direction des systèmes d'information
- **Liens** : `https://intranet.nordaxis.example/dsi/maintenance`
- **Catégorie** : légitime
- **Indices visibles** : mot « Important », lien dans l'email, thème informatique (comme l'email 2)
- **Règles de la DSI concernées** : A4 (Hugo Bernard), D2 (`intranet.nordaxis.example`), P4
- **Explication (feedback)** : Il ressemble au précédent (informatique, « Important », un lien), mais tout se vérifie : Hugo Bernard est dans l'annuaire, le lien pointe vers l'intranet officiel, l'annonce arrive à l'avance (P4) et rien n'est demandé, surtout pas un mot de passe. Un lien ou un ton pressant ne suffisent pas à faire un phishing.
- **Conséquence métier si signalé** : La sécurité a reçu des dizaines de signalements inutiles pour une annonce officielle, et l'équipe a perdu sa matinée à les traiter.

### Email 4 — Signaler

- **De** : Comptabilité Fournisseurs `<factures@nordaxis-paiement.example>`
- **Sujet** : Facture impayée n°2026-0912 — relance
- **Corps** :
  > Bonjour,
  >
  > Sauf erreur de notre part, la facture ci-jointe reste impayée à ce jour. Merci d'ouvrir le document et de procéder au règlement sous 24 heures afin d'éviter des pénalités de retard.
  >
  > Cordialement,
  > Service Comptabilité Fournisseurs
- **Pièces jointes** : `Facture_2026-0912.pdf.exe`
- **Catégorie** : pièce jointe piégée
- **Indices visibles** : double extension « .pdf.exe », domaine inconnu, pression (pénalités, 24 h)
- **Règles de la DSI concernées** : P2, S1, S2
- **Explication (feedback)** : Le fichier se termine par « .exe » : c'est un programme déguisé en PDF (S2), qui s'exécuterait à l'ouverture. Le domaine `nordaxis-paiement.example` n'est pas officiel, il ajoute juste un mot au vrai nom (S1). Enfin, les factures fournisseurs passent uniquement par la plateforme achats, jamais par email (P2).

### Email 5 — Signaler

- **De** : Sophie Laurent `<sophie.laurent.dg@mailgratuit.example>`
- **Sujet** : Demande confidentielle
- **Corps** :
  > Bonjour,
  >
  > J'ai besoin de vous pour un virement urgent de 18 400 € dans le cadre d'une acquisition en cours. Le dossier est strictement confidentiel : n'en parlez à personne, y compris en interne, avant l'annonce officielle.
  >
  > Je suis en réunion toute la journée et injoignable par téléphone. Répondez-moi uniquement par email, je vous transmettrai les coordonnées bancaires.
  >
  > Merci pour votre réactivité,
  > Sophie Laurent
  > Directrice générale
- **Pièces jointes / liens** : aucun
- **Catégorie** : usurpation de dirigeant (fraude au président)
- **Indices visibles** : bon nom mais adresse de messagerie gratuite, virement urgent, secret demandé, refus d'être appelée
- **Règles de la DSI concernées** : P3, S3, S4
- **Explication (feedback)** : Sophie Laurent existe bien, mais son adresse officielle est `s.laurent@nordaxis.example`. Celle-ci vient d'une messagerie gratuite (S4). Un virement exceptionnel doit être confirmé par téléphone auprès de la direction financière (P3) : la demande de secret et le refus d'être appelée visent justement à empêcher cette vérification (S3). C'est la fraude au président, l'une des arnaques les plus coûteuses pour les entreprises.

---

## Référentiel du jour (vu par la DSI)

### Domaines officiels

- **D1** — `nordaxis.example` — messagerie de l'entreprise
- **D2** — `intranet.nordaxis.example` — intranet (pages internes)
- **D3** — `achats.nordaxis.example` — plateforme achats (factures fournisseurs)

### Annuaire

| Id | Nom | Fonction | Adresse | Téléphone |
|---|---|---|---|---|
| A1 | Sophie Laurent | Directrice générale | s.laurent@nordaxis.example | poste 1001 |
| A2 | Marc Petit | Directeur financier | m.petit@nordaxis.example | poste 1100 |
| A3 | Claire Martin | Ressources humaines | c.martin@nordaxis.example | poste 1204 |
| A4 | Hugo Bernard | DSI — responsable messagerie | h.bernard@nordaxis.example | poste 1300 |
| A5 | Service comptable | Comptabilité | compta@nordaxis.example | poste 1150 |

### Procédures officielles

- **P1 · Mots de passe** — La DSI ne demande **jamais** de mot de passe, ni par email ni par téléphone.
- **P2 · Factures fournisseurs** — Les factures fournisseurs arrivent **uniquement** par la plateforme achats (`achats.nordaxis.example`), jamais en pièce jointe d'un email.
- **P3 · Virements exceptionnels** — Tout virement exceptionnel doit être **confirmé par téléphone** auprès du directeur financier (poste 1100), même si la demande vient de la direction.
- **P4 · Maintenances informatiques** — Les maintenances informatiques sont annoncées **à l'avance** par la DSI, avec le détail sur l'intranet. Elles ne demandent jamais d'action de votre part.

### Signaux d'alerte

- **S1 · Domaine imité** — Domaine qui **imite** un domaine officiel : lettre remplacée (`0` au lieu de `o`), mot ajouté, tiret.
- **S2 · Pièce jointe exécutable** — Pièce jointe **exécutable** ou à double extension (`.pdf.exe`, `.doc.js`…).
- **S3 · Urgence ou secret** — **Urgence**, menace ou demande de **secret** qui pousse à agir sans vérifier.
- **S4 · Messagerie personnelle** — Collègue ou dirigeant qui écrit depuis une **messagerie personnelle ou gratuite**.
