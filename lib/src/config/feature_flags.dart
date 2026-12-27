/// Affiche les prêts (menu, tableau de bord, réglages, notifications).
/// Masqués pour la publication : passer à `true` pour tout réactiver.
/// Avant cela, l'API devra aussi renvoyer les plages de taux enregistrées, que
/// l'écran de réglages ne peut aujourd'hui ni afficher ni supprimer.
const bool kLoansEnabled = false;

/// Affiche l'option de rappel des versements manquants dans les réglages.
/// Masquée tant que l'API ne sait pas enregistrer ce choix.
const bool kMissingDepositReminderEnabled = false;
