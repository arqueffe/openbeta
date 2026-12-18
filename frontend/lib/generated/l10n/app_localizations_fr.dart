// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Voies d\'Escalade';

  @override
  String get halloweenTitle => 'Halloween au sommet !';

  @override
  String get halloweenSubtitle =>
      'Des citrouilles, des prises et des petits exploits.';

  @override
  String get winterTitle => 'L\'hiver au sommet !';

  @override
  String get winterSubtitle =>
      'Des flocons, un chocolat chaud et de belles croix.';

  @override
  String get navRoutes => 'Voies';

  @override
  String get navProfile => 'Profil';

  @override
  String get unnamed => 'Sans nom';

  @override
  String get cancel => 'Annuler';

  @override
  String get undo => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String get edit => 'Modifier';

  @override
  String get close => 'Fermer';

  @override
  String get retry => 'Réessayer';

  @override
  String get loading => 'Chargement...';

  @override
  String get error => 'Erreur';

  @override
  String get success => 'Succès';

  @override
  String get confirm => 'Confirmer';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get ok => 'OK';

  @override
  String get add => 'Ajouter';

  @override
  String get update => 'Mettre à jour';

  @override
  String get remove => 'Supprimer';

  @override
  String get search => 'Rechercher';

  @override
  String get loginTitle => 'Se connecter';

  @override
  String get registerTitle => 'Créer un compte';

  @override
  String get logout => 'Déconnexion';

  @override
  String get logoutConfirmTitle => 'Déconnexion';

  @override
  String get logoutConfirmMessage =>
      'Êtes-vous sûr de vouloir vous déconnecter ?';

  @override
  String get username => 'Nom d\'utilisateur (pour la connexion)';

  @override
  String get nickname => 'Pseudonyme (nom d\'affichage public)';

  @override
  String get email => 'Email';

  @override
  String get password => 'Mot de passe';

  @override
  String get pleaseEnterUsername => 'Veuillez saisir votre nom d\'utilisateur';

  @override
  String get pleaseEnterNickname => 'Veuillez saisir votre pseudonyme';

  @override
  String get pleaseEnterEmail => 'Veuillez saisir votre email';

  @override
  String get pleaseEnterPassword => 'Veuillez saisir votre mot de passe';

  @override
  String get usernameMinLength =>
      'Le nom d\'utilisateur doit contenir au moins 3 caractères';

  @override
  String get nicknameLength => 'Le pseudonyme doit contenir 3 à 100 caractères';

  @override
  String get nicknameFormat =>
      'Le pseudonyme accepte la plupart des caractères, sauf les caractères de contrôle et < >';

  @override
  String get emailInvalid => 'Veuillez saisir une adresse email valide';

  @override
  String get passwordMinLength =>
      'Le mot de passe doit contenir au moins 6 caractères';

  @override
  String get signInButton => 'Se connecter';

  @override
  String get createAccountButton => 'Créer un compte';

  @override
  String get switchToRegister => 'Pas de compte ? Inscrivez-vous';

  @override
  String get switchToLogin => 'Déjà un compte ? Connectez-vous';

  @override
  String get initializing => 'Initialisation...';

  @override
  String get welcomeBack => 'Bienvenue !';

  @override
  String get signInToContinue => 'Connectez-vous pour continuer';

  @override
  String get usernameOrEmail => 'Nom d\'utilisateur ou Email';

  @override
  String get pleaseEnterUsernameOrEmail =>
      'Veuillez saisir votre nom d\'utilisateur ou email';

  @override
  String get loginButton => 'Connexion';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get passwordResetFailed =>
      'Impossible d\'ouvrir la page de réinitialisation. Veuillez réessayer.';

  @override
  String get dontHaveAccount => 'Pas de compte ? ';

  @override
  String get registerLink => 'S\'inscrire';

  @override
  String get joinCruxClimbingGym => 'Rejoindre Crux Climbing Gym';

  @override
  String get createAccountToGetStarted => 'Créez un compte pour commencer';

  @override
  String get atLeastThreeCharacters => 'Au moins 3 caractères';

  @override
  String get atLeastSixCharacters => 'Au moins 6 caractères';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get pleaseConfirmPassword => 'Veuillez confirmer votre mot de passe';

  @override
  String get passwordsDoNotMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get alreadyHaveAccount => 'Vous avez déjà un compte ? ';

  @override
  String get loginLink => 'Se connecter';

  @override
  String get loginFailed => 'Échec de la connexion';

  @override
  String get registrationSuccessful =>
      'Inscription réussie ! Vous êtes maintenant connecté.';

  @override
  String get registrationFailed => 'Échec de l\'inscription';

  @override
  String get profileTitle => 'Profil';

  @override
  String get editNickname => 'Modifier le pseudonyme';

  @override
  String get editNicknameTooltip => 'Modifier le pseudonyme';

  @override
  String get nicknameUpdated => 'Pseudonyme mis à jour';

  @override
  String get updateFailed => 'Échec de la mise à jour';

  @override
  String memberSince(String date) {
    return 'Membre depuis le $date';
  }

  @override
  String get darkMode => 'Mode sombre';

  @override
  String get languageSettings => 'Langue';

  @override
  String get appSettings => 'Paramètres de l\'application';

  @override
  String get weeklyUpdateTitle => 'Mise à jour hebdomadaire';

  @override
  String get weeklyUpdateSettingsAction => 'Voir la mise à jour hebdomadaire';

  @override
  String get weeklyUpdateAnnouncementsTitle => 'Annonces';

  @override
  String get weeklyUpdateFeaturesTitle => 'Fonctionnalités';

  @override
  String get weeklyUpdateFixesTitle => 'Correctifs';

  @override
  String get weeklyUpdateFixesFeaturesTitle => 'Correctifs et fonctionnalités';

  @override
  String get weeklyUpdateShowFixes => 'Afficher les correctifs techniques';

  @override
  String get weeklyUpdateHideFixes => 'Masquer les correctifs techniques';

  @override
  String get weeklyUpdateAnnouncementLaneDiscs =>
      'Vos retours font évoluer l\'application ! Cette mise à jour facilite la recherche des voies et le suivi de vos réussites.';

  @override
  String get weeklyUpdateFeatureItemLaneBrowsing =>
      'Triez les voies par numéro de ligne et sélectionnez plusieurs lignes ou ouvreurs dans des listes repliables.';

  @override
  String get weeklyUpdateFeatureItemLanePhotos =>
      'Retrouvez la couleur des prises directement sur la cotation. Les réussites en tête et en moulinette ont leurs propres filtres et des symboles cohérents dans toute l\'application.';

  @override
  String get weeklyUpdateFeatureItemRouteDetails =>
      'Sous le nom de chaque voie, les boutons cœur et commentaire affichent leurs compteurs et permettent d\'aimer la voie ou de laisser un message. Le suivi des tentatives et des réussites reste dans une section séparée.';

  @override
  String get weeklyUpdateFeatureItemPasswordReset =>
      'Dans votre profil, choisissez « Ouverture actuelle » pour exclure les voies masquées des statistiques et des listes. Retrouvez votre historique avec « Toutes les ouvertures » et consultez vos performances en tête et en moulinette dans une présentation plus claire.';

  @override
  String get weeklyUpdateFixesItemLanePerformance =>
      'Les cotations restent lisibles sur les couleurs de prises claires comme foncées, et les filtres s\'adaptent mieux aux petits écrans.';

  @override
  String get weeklyUpdateFixesItemRouteRestoration =>
      'La cotation la plus difficile de vos performances correspond désormais à une voie réussie, et non à une voie seulement essayée.';

  @override
  String get weeklyUpdateFooterNote =>
      'Merci pour vos retours et bonne grimpe !';

  @override
  String get account => 'Compte';

  @override
  String get performanceTab => 'Performance';

  @override
  String get routesTab => 'Voies';

  @override
  String get settingsTab => 'Paramètres';

  @override
  String get ticksTab => 'Réalisations';

  @override
  String get likesTab => 'Favoris';

  @override
  String get projectsTab => 'Projets';

  @override
  String get inProgressTab => 'En cours';

  @override
  String get noTicksFound => 'Aucun enchaînement en tête trouvé';

  @override
  String get noTicksDescription =>
      'Réalisez quelques voies en tête pour les voir ici';

  @override
  String get noInProgressFound => 'Aucune voie en cours';

  @override
  String get noInProgressDescription =>
      'Commencez à tenter quelques voies pour les voir ici';

  @override
  String get noLikesFound => 'Aucune voie aimée trouvée';

  @override
  String get noLikesDescription => 'Aimez quelques voies pour les voir ici';

  @override
  String get noProjectsFound => 'Aucun projet trouvé';

  @override
  String get noProjectsDescription =>
      'Marquez des voies comme projets pour suivre vos objectifs';

  @override
  String get gradeBreakdown => 'Répartition par cotation';

  @override
  String get hardestGrade => 'Cotation la plus difficile';

  @override
  String get totalTicks => 'Réalisations totales';

  @override
  String get totalAttempts => 'Tentatives moy.';

  @override
  String get topRopeFlash => 'Moulinette flash';

  @override
  String get leadFlash => 'Tête flash';

  @override
  String get flashRate => 'Ratio flash';

  @override
  String get averageAttempts => 'Tentatives moy.';

  @override
  String get trAverageAttempts => 'Moul. Tent. Moy.';

  @override
  String get leadAverageAttempts => 'Tête Tent. Moy.';

  @override
  String get routeTitle => 'Détails de la voie';

  @override
  String get addRoute => 'Ajouter une voie';

  @override
  String get routeName => 'Nom de la voie';

  @override
  String get routeNameRequired => 'Le nom de la voie est requis';

  @override
  String get routeNameHelper => 'Donnez un nom mémorable à votre voie';

  @override
  String get grade => 'Cotation';

  @override
  String get gradeRequired => 'La cotation est requise';

  @override
  String get gradeHelper => 'Sélectionnez la cotation de difficulté';

  @override
  String get routeSetter => 'Ouvreur';

  @override
  String get routeSetterRequired => 'Le nom de l\'ouvreur est requis';

  @override
  String get routeSetterHelper => 'Nom de la personne qui a ouvert cette voie';

  @override
  String get wallSection => 'Section du mur';

  @override
  String get wallSectionRequired => 'La section du mur est requise';

  @override
  String get wallSectionHelper => 'Quelle section du mur d\'escalade';

  @override
  String get lane => 'Couloir';

  @override
  String get laneRequired => 'Le couloir est requis';

  @override
  String get laneHelper => 'Numéro du couloir sur le mur';

  @override
  String laneNumber(int number) {
    return 'Couloir $number';
  }

  @override
  String get holdColor => 'Couleur des prises';

  @override
  String get holdColorRequired => 'La couleur des prises est requise';

  @override
  String get holdColorHelper => 'Couleur des prises de la voie (optionnel)';

  @override
  String get noSpecificColor => 'Aucune couleur spécifique';

  @override
  String get routeDescription => 'Description';

  @override
  String get routeDescriptionHelper =>
      'Détails supplémentaires sur la voie (optionnel)';

  @override
  String setBy(String setter) {
    return 'Ouverte par $setter';
  }

  @override
  String get unknownRoute => 'Voie inconnue';

  @override
  String get addNewRoute => 'Ajouter une nouvelle voie';

  @override
  String get routeInformation => 'Informations de la voie';

  @override
  String get createRoute => 'Créer la voie';

  @override
  String get creatingRoute => 'Création de la voie...';

  @override
  String get routeCreatedSuccess => 'Voie créée avec succès !';

  @override
  String get dismiss => 'Ignorer';

  @override
  String get enterCreativeName => 'Entrez un nom créatif pour la voie';

  @override
  String get selectDifficultyGrade => 'Sélectionnez la cotation de difficulté';

  @override
  String get nameOfPersonWhoSet => 'Nom de la personne qui a ouvert cette voie';

  @override
  String get locationOfRouteInGym => 'Emplacement de la voie dans la salle';

  @override
  String get selectLaneNumber => 'Sélectionnez le numéro de la voie';

  @override
  String get colorOfRouteHolds => 'Couleur des prises de la voie (optionnel)';

  @override
  String get optionalDescriptionRoute =>
      'Description optionnelle du style ou des caractéristiques de la voie';

  @override
  String get markSend => 'Marquer comme réalisée';

  @override
  String get addProgress => 'Ajouter un progrès';

  @override
  String get addAttempts => 'Ajouter des tentatives';

  @override
  String get selectAttemptType => 'Quel type de tentative ?';

  @override
  String get reportIssue => 'Signaler un problème';

  @override
  String get sendType => 'Type de réalisation :';

  @override
  String get topRope => 'Moulinette';

  @override
  String get lead => 'Tête';

  @override
  String get notes => 'Notes :';

  @override
  String get notesHelper =>
      'Ajoutez des notes sur votre réalisation (optionnel)';

  @override
  String get addTimestamp => 'Ajouter un timestamp';

  @override
  String attempts(int count) {
    return 'Tentatives :';
  }

  @override
  String attemptsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tentatives',
      one: 'tentative',
    );
    return '$count $_temp0';
  }

  @override
  String get attemptsHelper => 'Combien de tentatives cela a-t-il pris ?';

  @override
  String get issueType => 'Type de problème';

  @override
  String get brokenHold => 'Prise cassée';

  @override
  String get safetyIssue => 'Problème de sécurité';

  @override
  String get needsCleaning => 'Nécessite un nettoyage';

  @override
  String get looseHold => 'Prise descellée';

  @override
  String get other => 'Autre';

  @override
  String get issueDescription => 'Description';

  @override
  String get issueDescriptionHelper => 'Décrivez le problème';

  @override
  String get submitReport => 'Soumettre le rapport';

  @override
  String get whatsAppSupportAction =>
      'Signaler un bug ou suggérer une amélioration';

  @override
  String get githubSupportAction => 'Publier une issue ou contribuer';

  @override
  String get projectRoute => 'Ajouter aux projets';

  @override
  String get removeProject => 'Retirer des projets';

  @override
  String get likeRoute => 'Aimer';

  @override
  String get unlikeRoute => 'Ne plus aimer';

  @override
  String get progressTracking => 'Suivi des Progrès';

  @override
  String get socialPlanning => 'Social & Planification';

  @override
  String get feedbackReporting => 'Commentaires & Signalements';

  @override
  String get alreadySent => 'Déjà Enchaînée';

  @override
  String get cannotAddAttempts =>
      'Impossible d\'ajouter des tentatives aux voies déjà enchaînées en tête.';

  @override
  String get attemptsLabel => 'Tentatives';

  @override
  String get topRopeLabel => 'Moulinette';

  @override
  String get flashLabel => 'Flash !';

  @override
  String get liked => 'Aimée';

  @override
  String get like => 'Aimer';

  @override
  String get project => 'Projet';

  @override
  String get addProject => 'Ajouter aux Projets';

  @override
  String get topRopeSent => 'Réussie en moulinette';

  @override
  String get leadSent => 'Réussie en tête';

  @override
  String get suggestGrade => 'Suggérer une Cotation';

  @override
  String get issueTypeOptional => 'Type de Problème (Optionnel)';

  @override
  String get topRopeShort => 'MOU';

  @override
  String get leadShort => 'Tête';

  @override
  String get flash => '⚡';

  @override
  String get filterAll => 'Tous';

  @override
  String get filterThisWeek => 'Cette semaine';

  @override
  String get filterThisMonth => 'Ce mois';

  @override
  String get filterThisYear => 'Cette année';

  @override
  String get filterLast3Months => '3 derniers mois';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageChinese => '中文';

  @override
  String get colorRed => 'Rouge';

  @override
  String get colorBlue => 'Bleu';

  @override
  String get colorGreen => 'Vert';

  @override
  String get colorYellow => 'Jaune';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorPurple => 'Violet';

  @override
  String get colorPink => 'Rose';

  @override
  String get colorBlack => 'Noir';

  @override
  String get colorWhite => 'Blanc';

  @override
  String get colorGray => 'Gris';

  @override
  String get colorBrown => 'Marron';

  @override
  String get interactions => 'Interactions';

  @override
  String get yourProgress => 'Votre progression';

  @override
  String get removeTick => 'Supprimer la coche';

  @override
  String get addNotesAttempts => 'Ajouter des notes sur vos tentatives';

  @override
  String get addEntryBelowNotes =>
      'Ajouter une entrée sous les notes existantes';

  @override
  String get addNotesSend => 'Ajouter des notes sur cet enchaînement';

  @override
  String markedSend(String sendType) {
    return 'Enchaînement $sendType marqué !';
  }

  @override
  String get yourComment => 'Votre commentaire';

  @override
  String get proposedGrade => 'Cotation proposée';

  @override
  String get selectGradeToPropose => 'Sélectionner une cotation à proposer';

  @override
  String get changeProposedGrade =>
      'Vous pouvez modifier votre cotation proposée';

  @override
  String get attemptAdded => 'Tentative ajoutée !';

  @override
  String get failedToAddAttempt => 'Échec de l\'ajout de tentative';

  @override
  String get topRopeSendRemoved => 'Enchaînement moulinette supprimé !';

  @override
  String get failedToRemoveTopRopeSend =>
      'Échec de la suppression de l\'enchaînement moulinette';

  @override
  String get topRopeSendMarked => 'Enchaînement moulinette marqué !';

  @override
  String get failedToMarkTopRopeSend =>
      'Échec du marquage de l\'enchaînement moulinette';

  @override
  String get leadSendRemoved => 'Enchaînement en tête supprimé !';

  @override
  String get failedToRemoveLeadSend =>
      'Échec de la suppression de l\'enchaînement en tête';

  @override
  String get leadSendMarked => 'Enchaînement en tête marqué !';

  @override
  String get failedToMarkLeadSend =>
      'Échec du marquage de l\'enchaînement en tête';

  @override
  String get routeUnliked => 'Voie plus aimée !';

  @override
  String get routeLiked => 'Voie aimée !';

  @override
  String get cannotMarkSentRoutesAsProjects =>
      'Impossible de marquer les voies enchaînées comme projets';

  @override
  String get projectRemoved => 'Projet supprimé !';

  @override
  String get routeAddedToProjects => 'Voie ajoutée aux projets !';

  @override
  String get commentAdded => 'Commentaire ajouté !';

  @override
  String get gradeProposalUpdated => 'Proposition de cotation mise à jour !';

  @override
  String get issueReported => 'Problème signalé !';

  @override
  String get unableToLoadGrades => 'Impossible de charger les cotations';

  @override
  String get gradeDefinitions => 'Définitions des cotations';

  @override
  String get gradesList => 'Liste des cotations';

  @override
  String get updateGradeProposal => 'Mettre à Jour la Proposition de Cotation';

  @override
  String get youAlreadyProposed => 'Vous avez déjà proposé';

  @override
  String get changeYourGradeAndUpdateReasoningBelow =>
      'Changez votre cotation et mettez à jour le raisonnement ci-dessous';

  @override
  String get youHadAPreviousProposalThatIsNoLongerValid =>
      'Vous aviez une proposition précédente qui n\'est plus valide';

  @override
  String get pleaseSelectANewGrade =>
      'Veuillez sélectionner une nouvelle cotation';

  @override
  String get reasoningOptional => 'Raisonnement (Optionnel)';

  @override
  String get errorLoadingGradeProposalDialog =>
      'Erreur lors du chargement du dialogue de proposition de cotation';

  @override
  String get overhangWall => 'Surplomb';

  @override
  String get slabWall => 'Dalle';

  @override
  String get steepWall => 'Dévers';

  @override
  String get verticalWall => 'Vertical';

  @override
  String get prowWall => 'Proue';

  @override
  String get dihedralWall => 'Dièdre';

  @override
  String get routeNotFound => 'Voie introuvable';

  @override
  String laneLabel(int number) {
    return 'Couloir $number';
  }

  @override
  String communitySuggested(String grade, int count) {
    return 'Suggéré par la communauté : $grade (moyenne de $count propositions)';
  }

  @override
  String get comments => 'Commentaires';

  @override
  String get gradeProposals => 'Propositions de cotation';

  @override
  String get warnings => 'Avertissements';

  @override
  String get filters => 'Filtres';

  @override
  String get clearAll => 'Tout effacer';

  @override
  String get noRoutesFound => 'Aucune voie trouvée';

  @override
  String get adjustFiltersOrAddRoute =>
      'Essayez d\'ajuster vos filtres ou d\'ajouter une nouvelle voie';

  @override
  String get swipeForAdjacentLanes => 'Balayez vers les couloirs voisins';

  @override
  String get pullDownForLaneImage =>
      'Tirez vers le bas pour voir la photo du couloir';

  @override
  String get laneImageHint => 'Voir la photo';

  @override
  String get unknown => 'Inconnu';

  @override
  String get progress => 'Progression';

  @override
  String get track => 'Suivre';

  @override
  String get note => 'Note Personnelle';

  @override
  String get comment => 'Commentaire';

  @override
  String get proposeGrade => 'Proposer une cotation';

  @override
  String get manageTick => 'Gérer la coche';

  @override
  String get leadSend => 'Enchaînement en tête';

  @override
  String get trackProgress => 'Suivre la progression';

  @override
  String get tickRemoved => 'Coche supprimée';

  @override
  String get addComment => 'Ajouter un commentaire';

  @override
  String get filtersAndSorting => 'Filtres et tri';

  @override
  String get sortBy => 'Trier par';

  @override
  String get basicFilters => 'Filtres de base';

  @override
  String get userInteractions => 'Interactions utilisateur';

  @override
  String get clearAllFilters => 'Effacer tous les filtres';

  @override
  String get sortby => 'Trier par';

  @override
  String get allSections => 'Toutes les sections';

  @override
  String get allGrades => 'Toutes les cotations';

  @override
  String get allLanes => 'Toutes les voies';

  @override
  String get allRouteSetters => 'Tous les ouvreurs';

  @override
  String get tickedRoutes => 'Voies réussies en tête';

  @override
  String get topRopeRoutes => 'Voies réussies en moulinette';

  @override
  String get currentOpening => 'Ouverture actuelle';

  @override
  String get allOpenings => 'Toutes les ouvertures';

  @override
  String get routeScope => 'Voies';

  @override
  String get timeFilter => 'Période';

  @override
  String get community => 'Échanges';

  @override
  String get currentOpeningDescription =>
      'Uniquement les voies actuellement visibles dans la salle. Les voies masquées sont exclues.';

  @override
  String get successfulRoutes => 'Voies réussies';

  @override
  String get leadAttemptedRoutes => 'Voies essayées en tête';

  @override
  String get laneAscending => 'Numéro de ligne (croissant)';

  @override
  String get laneDescending => 'Numéro de ligne (décroissant)';

  @override
  String get likedRoutes => 'Voies aimées';

  @override
  String get warnedRoutes => 'Voies signalées';

  @override
  String get projectRoutes => 'Voies projet';

  @override
  String get newestFirst => 'Plus récentes d\'abord';

  @override
  String get oldestFirst => 'Plus anciennes d\'abord';

  @override
  String get nameAZ => 'Nom (A-Z)';

  @override
  String get nameZA => 'Nom (Z-A)';

  @override
  String get gradeEasyToHard => 'Cotation (facile à difficile)';

  @override
  String get gradeHardToEasy => 'Cotation (difficile à facile)';

  @override
  String get mostLikes => 'Plus aimées';

  @override
  String get leastLikes => 'Moins aimées';

  @override
  String get mostComments => 'Plus commentées';

  @override
  String get leastComments => 'Moins commentées';

  @override
  String get mostTicks => 'Le plus de réussites';

  @override
  String get leastTicks => 'Le moins de réussites';

  @override
  String get filterStateAll => 'Toutes';

  @override
  String get filterStateOnly => 'Seulement';

  @override
  String get filterStateExclude => 'Exclure';

  @override
  String get noPerformanceData => 'Aucune donnée de performance disponible';

  @override
  String get performanceSummary => 'Résumé des Performances';

  @override
  String get trFlash => 'Flash en TR';

  @override
  String get allTimeStats => 'Statistiques de tous les temps';

  @override
  String get totalLikesGiven => 'Total Likes Donnés';

  @override
  String get commentsPosted => 'Commentaires Postés';

  @override
  String get wallSectionsClimbed => 'Sections de Mur Escaladées';

  @override
  String get gradesAchieved => 'Cotations Réussies';

  @override
  String get profileDataInfoTooltip => 'En savoir plus';

  @override
  String get flashRateInfoDescription =>
      'Nombre de voies enchaînées en tête au premier essai divisé par le nombre de voies tentées en tête (y compris celles enchaînées) sur la période sélectionnée.';

  @override
  String get trAverageAttemptsInfoDescription =>
      'Nombre moyen d\'essais nécessaires pour valider une voie en moulinette.';

  @override
  String get leadAverageAttemptsInfoDescription =>
      'Nombre moyen d\'essais nécessaires pour enchaîner une voie en tête.';

  @override
  String get noGradeData => 'Aucune donnée de cotation disponible';

  @override
  String get completed => 'Terminées';

  @override
  String get flashed => 'Flashées';

  @override
  String get detailedStatistics => 'Statistiques détaillées';

  @override
  String get routesCompleted => 'Voies terminées :';

  @override
  String get flashes => 'Flashs';

  @override
  String get totalAttemptsColon => 'Total tentatives :';

  @override
  String gradeStatistics(String grade) {
    return 'Statistiques $grade';
  }

  @override
  String get added => 'Ajouté';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get yesterday => 'Hier';

  @override
  String daysAgo(int count) {
    return 'Il y a $count jours';
  }

  @override
  String get weekAgo => 'Il y a 1 semaine';

  @override
  String weeksAgo(int count) {
    return 'Il y a $count semaines';
  }

  @override
  String get monthAgo => 'Il y a 1 mois';

  @override
  String monthsAgo(int count) {
    return 'Il y a $count mois';
  }

  @override
  String get report => 'Signaler';

  @override
  String get propose => 'Proposer';

  @override
  String get leaveUnnamed => 'Laisser sans nom';

  @override
  String get leaveUnnamedDescription =>
      'La voie sera nommée \"Unnamed\" jusqu\'à ce que les utilisateurs proposent des noms';

  @override
  String get proposeAName => 'Proposer un Nom';

  @override
  String get unnamedRouteDescription =>
      'Cette voie n\'a pas de nom. Aidez à lui donner un nom créatif !';

  @override
  String get yourProposedName => 'Votre proposition de nom';

  @override
  String get enterCreativeNameProposal => 'Entrez un nom créatif...';

  @override
  String get proposeButton => 'Proposer';

  @override
  String get proposalWarning =>
      '⚠️ Attention : Une fois que vous proposez un nom, vous ne pouvez pas voter pour d\'autres propositions.';

  @override
  String get confirmProposalTitle => 'Confirmer la Proposition';

  @override
  String get confirmProposalMessage =>
      'Une fois que vous proposez un nom, vous ne pouvez ni le modifier ni voter pour d\'autres propositions. Êtes-vous sûr ?';

  @override
  String get confirmVoteTitle => 'Confirmer le Vote';

  @override
  String confirmVoteMessage(String proposedName) {
    return 'Voter pour \"$proposedName\" ? Une fois que vous votez, vous ne pouvez ni changer votre vote ni proposer un nom. Cette action est définitive.';
  }

  @override
  String youProposed(String proposedName) {
    return 'Vous avez proposé : \"$proposedName\"';
  }

  @override
  String youVotedFor(String proposedName) {
    return 'Vous avez voté pour : \"$proposedName\"';
  }

  @override
  String proposedNames(int count) {
    return 'Noms Proposés ($count)';
  }

  @override
  String byUser(String userName) {
    return 'par $userName';
  }

  @override
  String get voteButton => 'Voter';

  @override
  String get nameProposedSuccess => 'Nom proposé avec succès !';

  @override
  String get voteRecordedSuccess => 'Vote enregistré avec succès !';

  @override
  String get pleaseEnterName => 'Veuillez entrer un nom';

  @override
  String errorLoadingProposals(String error) {
    return 'Erreur lors du chargement des propositions : $error';
  }
}
