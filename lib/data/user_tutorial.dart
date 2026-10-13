import '../models/user_scenario.dart';

// Contenu validé du tutoriel : docs/contenu/tutoriel.md, partie emails.
// Seuls ajouts : l'heure de chaque email et le titre court des règles.

const _p1 = RuleRef('P1', 'Mots de passe');
const _p2 = RuleRef('P2', 'Factures fournisseurs');
const _p3 = RuleRef('P3', 'Virements exceptionnels');
const _p4 = RuleRef('P4', 'Maintenances informatiques');
const _s1 = RuleRef('S1', 'Domaine imité');
const _s2 = RuleRef('S2', 'Pièce jointe exécutable');
const _s3 = RuleRef('S3', 'Urgence ou secret');
const _s4 = RuleRef('S4', 'Messagerie personnelle');

const userTutorial = UserScenario(
  id: 'tutoriel',
  version: 1,
  day: 0,
  title: 'Tutoriel',
  emails: [
    Email(
      id: 'e1',
      senderName: 'Claire Martin',
      senderAddress: 'c.martin@nordaxis.example',
      time: '08:12',
      subject: 'Entretiens annuels : planning de la semaine prochaine',
      body: [
        'Bonjour à toutes et à tous,',
        'Les entretiens annuels auront lieu la semaine prochaine. Votre '
            "créneau est déjà indiqué dans l'agenda partagé de votre "
            'service : pensez simplement à le confirmer avant vendredi.',
        'Je reste disponible au poste 1204 pour toute question.',
        'Bonne journée,\nClaire Martin — Ressources humaines',
      ],
      category: 'Légitime',
      expectedDecision: Decision.accept,
      explanation:
          "Claire Martin figure dans l'annuaire avec exactement cette "
          "adresse, et le domaine est officiel. L'email ne demande ni mot "
          "de passe, ni paiement, ni clic. C'est un message légitime : le "
          "bon réflexe est de vérifier l'expéditeur, pas de se méfier de "
          'tout.',
      businessConsequence:
          'Le message des RH a été mis en quarantaine par la sécurité : '
          "plusieurs collègues n'ont pas confirmé leur créneau et leurs "
          'entretiens ont dû être reprogrammés.',
      rules: [
        RuleRef('Annuaire', 'Claire Martin'),
        RuleRef('Domaine', 'nordaxis.example'),
      ],
    ),
    Email(
      id: 'e2',
      senderName: 'Support Informatique',
      senderAddress: 'support@n0rdaxis.example',
      time: '08:47',
      subject: "URGENT : votre mot de passe expire aujourd'hui",
      body: [
        'Bonjour,',
        'Votre mot de passe de messagerie expire dans 2 heures. Sans '
            'action de votre part, votre compte sera bloqué.',
        "Pour conserver l'accès, confirmez votre identifiant et votre mot "
            'de passe actuel sur la page suivante :',
        'http://n0rdaxis.example/compte/verification',
        "L'équipe Support",
      ],
      links: ['http://n0rdaxis.example/compte/verification'],
      category: 'Typosquatting (domaine imité)',
      expectedDecision: Decision.report,
      explanation:
          'Le domaine n0rdaxis.example remplace le « o » par un zéro : il '
          "imite le domaine officiel sans l'être (S1). La DSI ne demande "
          "jamais de mot de passe par email (P1). L'urgence et la menace "
          'de blocage servent à empêcher de réfléchir (S3). Il faut le '
          'signaler pour que la sécurité puisse prévenir les autres '
          'employés.',
      rules: [_p1, _s1, _s3],
    ),
    Email(
      id: 'e3',
      senderName: 'Hugo Bernard',
      senderAddress: 'h.bernard@nordaxis.example',
      time: '09:05',
      subject: 'Important : maintenance de la messagerie samedi',
      body: [
        'Bonjour,',
        'Une maintenance de la messagerie aura lieu ce samedi de 8 h à '
            "12 h. Pendant ce créneau, l'envoi et la réception d'emails "
            'seront interrompus.',
        "Aucune action n'est nécessaire de votre part. Le détail de "
            "l'intervention est disponible sur l'intranet :",
        'https://intranet.nordaxis.example/dsi/maintenance',
        "Hugo Bernard — Direction des systèmes d'information",
      ],
      links: ['https://intranet.nordaxis.example/dsi/maintenance'],
      category: 'Légitime',
      expectedDecision: Decision.accept,
      explanation:
          'Il ressemble au précédent (informatique, « Important », un '
          "lien), mais tout se vérifie : Hugo Bernard est dans l'annuaire, "
          "le lien pointe vers l'intranet officiel, l'annonce arrive à "
          "l'avance (P4) et rien n'est demandé, surtout pas un mot de "
          'passe. Un lien ou un ton pressant ne suffisent pas à faire un '
          'phishing.',
      businessConsequence:
          'La sécurité a reçu des dizaines de signalements inutiles pour '
          "une annonce officielle, et l'équipe a perdu sa matinée à les "
          'traiter.',
      rules: [
        RuleRef('Annuaire', 'Hugo Bernard'),
        RuleRef('Domaine', 'intranet.nordaxis.example'),
        _p4,
      ],
    ),
    Email(
      id: 'e4',
      senderName: 'Comptabilité Fournisseurs',
      senderAddress: 'factures@nordaxis-paiement.example',
      time: '09:38',
      subject: 'Facture impayée n°2026-0912 — relance',
      body: [
        'Bonjour,',
        'Sauf erreur de notre part, la facture ci-jointe reste impayée à '
            "ce jour. Merci d'ouvrir le document et de procéder au "
            "règlement sous 24 heures afin d'éviter des pénalités de "
            'retard.',
        'Cordialement,\nService Comptabilité Fournisseurs',
      ],
      attachments: ['Facture_2026-0912.pdf.exe'],
      category: 'Pièce jointe piégée',
      expectedDecision: Decision.report,
      explanation:
          "Le fichier se termine par « .exe » : c'est un programme déguisé "
          "en PDF (S2), qui s'exécuterait à l'ouverture. Le domaine "
          "nordaxis-paiement.example n'est pas officiel, il ajoute juste un "
          'mot au vrai nom (S1). Enfin, les factures fournisseurs passent '
          'uniquement par la plateforme achats, jamais par email (P2).',
      rules: [_p2, _s1, _s2],
    ),
    Email(
      id: 'e5',
      senderName: 'Sophie Laurent',
      senderAddress: 'sophie.laurent.dg@mailgratuit.example',
      time: '10:21',
      subject: 'Demande confidentielle',
      body: [
        'Bonjour,',
        "J'ai besoin de vous pour un virement urgent de 18 400 € dans le "
            "cadre d'une acquisition en cours. Le dossier est strictement "
            "confidentiel : n'en parlez à personne, y compris en interne, "
            "avant l'annonce officielle.",
        'Je suis en réunion toute la journée et injoignable par '
            'téléphone. Répondez-moi uniquement par email, je vous '
            'transmettrai les coordonnées bancaires.',
        'Merci pour votre réactivité,\nSophie Laurent\nDirectrice générale',
      ],
      category: 'Usurpation de dirigeant (fraude au président)',
      expectedDecision: Decision.report,
      explanation:
          'Sophie Laurent existe bien, mais son adresse officielle est '
          "s.laurent@nordaxis.example. Celle-ci vient d'une messagerie "
          'gratuite (S4). Un virement exceptionnel doit être confirmé par '
          'téléphone auprès de la direction financière (P3) : la demande '
          "de secret et le refus d'être appelée visent justement à "
          "empêcher cette vérification (S3). C'est la fraude au président, "
          "l'une des arnaques les plus coûteuses pour les entreprises.",
      rules: [_p3, _s3, _s4],
    ),
  ],
);
