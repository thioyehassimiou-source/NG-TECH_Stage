class AppStrings {
  final String lang;
  const AppStrings(this.lang);

  bool get isEn => lang == 'en';

  String get appTitle => "L'Odyssée";
  String get tagline => isEn
      ? '« Not every step backward is a loss »'
      : '« Tous les pas en arrière ne sont pas une perte »';

  String get play => isEn ? 'PLAY' : 'JOUER';
  String get rules => isEn ? 'RULES' : 'RÈGLES';
  String get settings => isEn ? 'Settings' : 'Paramètres';

  // Rules
  String get rulesTitle => isEn ? 'Rules' : 'Règles';
  String get rulesSubtitle => isEn
      ? 'Discover how to navigate L\'Odyssée.\nA simple journey, full of surprises.'
      : 'Découvrez comment naviguer dans L\'Odyssée.\nUn voyage simple, mais plein de surprises.';
  String get step1Title => isEn ? 'Step 1: Roll the dice' : 'Étape 1 : Lancez le dé';
  String get step1Desc => isEn
      ? 'On your turn, tap the dice to advance as many spaces as the result. Luck guides your first steps.'
      : 'À votre tour, touchez le dé central pour avancer d\'autant de cases que le résultat. La chance guide vos premiers pas.';
  String get step2Title => isEn ? 'Step 2: Move your pawn' : 'Étape 2 : Déplacez votre pion';
  String get step2Desc => isEn
      ? 'Your pawn moves automatically along the spiral path. Keep an eye on possible shortcuts!'
      : 'Votre pion avance automatiquement le long du chemin principal. Gardez un œil sur les raccourcis possibles !';
  String get specialCellsTitle => isEn ? 'Special Spaces' : 'Cases Spéciales';
  String get specialCellsDesc => isEn
      ? 'The board is dotted with spaces that can change the course of the game.'
      : 'Le plateau est parsemé de cases qui peuvent changer le cours de la partie.';
  String get bonusLabel => isEn ? 'Bonus:\nMove faster.' : 'Bonus :\nAvancez plus vite.';
  String get malusLabel => isEn ? 'Malus:\nStep back carefully!' : 'Malus :\nReculez, prudence !';
  String get eventsInfo => isEn
      ? 'Events: Extra turn (🎲), Shield (🛡️), Shortcut (⚡) & Portal (🌀).'
      : 'Événements : Rejouer (🎲), Bouclier (🛡️), Raccourci (⚡) & Portail (🌀).';
  String get goalTitle => isEn ? 'Goal: FINISH' : 'Objectif : FINISH';
  String get goalDesc => isEn
      ? 'The first player to reach the exact center space wins L\'Odyssée. A triumphant arrival awaits you!'
      : 'Le premier joueur à atteindre la case centrale exacte remporte L\'Odyssée. Une arrivée triomphale vous attend !';

  // Settings
  String get audioSection => 'AUDIO';
  String get bgMusic => isEn ? 'Background music' : 'Musique de fond';
  String get sfx => isEn ? 'Sound effects' : 'Effets sonores';
  String get gameBoardSection => isEn ? 'GAME & BOARD' : 'JEU & PLATEAU';
  String get animSpeed => isEn ? 'Animation speed' : 'Vitesse des animations';
  String get slow => isEn ? 'Slow' : 'Lent';
  String get normal => 'Normal';
  String get fast => isEn ? 'Fast' : 'Rapide';
  String get boardSize => isEn ? 'Board size' : 'Nombre de cases du plateau';
  String casesCount(int n) => isEn ? '$n Spaces' : '$n Cases';
  String get exactFinish => isEn ? 'Exact finish required' : 'Arrivée exacte obligatoire';
  String get showNumbers => isEn ? 'Show space numbers' : 'Afficher les numéros des cases';
  String get profileAccountSection => isEn ? 'PERSONALIZATION & PROFILE' : 'PERSONNALISATION & COMPTE';
  String get playerProfile => isEn ? 'Player profile' : 'Profil du joueur';
  String get language => isEn ? 'Language' : 'Langue';
  String get supportSection => isEn ? 'SUPPORT & INFO' : 'SUPPORT & INFOS';
  String get gameRules => isEn ? 'Game rules' : 'Règles du jeu';
  String get about => isEn ? 'About' : 'À propos';
  String get credits => isEn ? 'Credits' : 'Crédits';
  String get versionLabel => "L'Odyssée Version 1.3.0";

  // Profile
  String get editProfile => isEn ? 'Edit Profile' : 'Profil du joueur';
  String get playerName => isEn ? 'Player name' : 'Nom du joueur';
  String get chooseColor => isEn ? 'Pawn color' : 'Couleur du pion';
  String get chooseAvatar => isEn ? 'Avatar' : 'Avatar';
  String get save => isEn ? 'Save' : 'Enregistrer';

  // Setup
  String get setupTitle => isEn ? 'Game Setup' : 'Configuration de la Partie';
  String get modeVsVirtual => isEn ? 'vs Virtual' : 'vs Virtuel';
  String get modePassPlay => isEn ? 'Pass & Play' : 'Passer & Jouer';
  String get modeCustom => isEn ? 'Custom' : 'Sur Mesure';
  String get participantsCount => isEn ? 'NUMBER OF PARTICIPANTS' : 'NOMBRE DE PARTICIPANTS';
  String get startGame => isEn ? 'START GAME' : 'COMMENCER LA PARTIE';
  String playerDefault(int i) => isEn ? 'Player $i' : 'Joueur $i';
  String get autoSuffix => '(Auto)';
  String get customOptions => isEn ? 'Custom Rules' : 'Options Sur Mesure';
  String get enableEvents => isEn ? 'Special events (🎲 🛡️ ⚡ 🌀)' : 'Événements spéciaux (🎲 🛡️ ⚡ 🌀)';
  String get enableShortcuts => isEn ? 'Spiral shortcuts' : 'Raccourcis sur la spirale';
  String get specialDensity => isEn ? 'Special spaces density' : 'Densité des cases spéciales';
  String get low => isEn ? 'Low' : 'Faible';
  String get medium => isEn ? 'Medium' : 'Moyenne';
  String get high => isEn ? 'High' : 'Élevée';
  String get tapToToggleBot => isEn ? 'Tap icon to toggle Human / Bot' : 'Touchez l\'icône pour Humain / Bot';

  // Board / Game
  String get gameTitle => isEn ? 'GAME' : 'PARTIE';
  String get currentTurn => isEn ? 'CURRENT TURN' : 'TOUR ACTUEL';
  String caseLabel(int pos) => isEn ? 'Space $pos' : 'Case $pos';
  String get rollDice => isEn ? 'ROLL DICE' : 'LANCER LE DÉ';
  String get rolling => isEn ? 'ROLLING...' : 'LANCER EN COURS...';
  String get moving => isEn ? 'MOVING...' : 'DÉPLACEMENT...';
  String gameStarts(String name) => isEn
      ? 'The game begins! $name\'s turn.'
      : 'La partie commence ! Au tour de $name.';
  String rolledMsg(String name, int val) => isEn
      ? '$name rolled a $val!'
      : '$name a fait $val !';
  String bonusMsg(String name, int val) => isEn
      ? 'Bonus! $name advances +$val spaces!'
      : 'Bonus ! $name avance de +$val cases !';
  String malusMsg(String name, int val) => isEn
      ? 'Malus! $name steps back $val spaces!'
      : 'Malus ! $name recule de $val cases !';
  String shieldBlockedMsg(String name) => isEn
      ? 'Shield! $name blocked the malus!'
      : 'Bouclier ! $name bloque le malus !';
  String extraTurnMsg(String name) => isEn
      ? 'Lucky! $name gets an extra turn!'
      : 'Chance ! $name rejoue un tour !';
  String shieldGainMsg(String name) => isEn
      ? '$name picked up a Shield (🛡️)!'
      : '$name obtient un Bouclier (🛡️) !';
  String shortcutMsg(String name, int target) => isEn
      ? 'Shortcut! $name jumps to space $target!'
      : 'Raccourci ! $name saute à la case $target !';
  String portalMsg(String name, int target) => isEn
      ? 'Portal! $name teleports to space $target!'
      : 'Portail ! $name est téléporté à la case $target !';
  String bounceMsg(String name, int pos) => isEn
      ? 'Exact finish required! $name bounces back to space $pos.'
      : 'Arrivée exacte ! $name rebondit sur la case $pos.';
  String nextTurnMsg(String name) => isEn ? '$name\'s turn.' : 'Au tour de $name.';

  // Victory
  String get victoryTitle => isEn ? 'VICTORY!' : 'VICTOIRE !';
  String winsTheGame(String name) => isEn
      ? '$name conquers L\'Odyssée!'
      : '$name remporte L\'Odyssée !';
  String get podium => isEn ? 'Final Standings' : 'Classement Final';
  String get statsTitle => isEn ? 'Match Statistics' : 'Statistiques de la Partie';
  String get rolls => isEn ? 'Rolls' : 'Lancers';
  String get bonuses => isEn ? 'Bonuses' : 'Bonus';
  String get maluses => isEn ? 'Maluses' : 'Malus';
  String get backSteps => isEn ? 'Steps back' : 'Pas en arrière';
  String get playAgain => isEn ? 'PLAY AGAIN' : 'REJOUER';
  String get backHome => isEn ? 'HOME' : 'ACCUEIL';

  // About & Credits
  String get creatorName => 'Hassimiou Thioye';
  String get creatorRole =>
      isEn ? 'Creator & Flutter Developer' : 'Créateur & Développeur Flutter';
  String get aboutDesc => isEn
      ? 'L\'Odyssée is a modern spiral board game inspired by classic race-to-the-center games. Designed for quick, strategic sessions solo against AI or locally with friends.'
      : 'L\'Odyssée est un jeu de plateau en spirale moderne inspiré des grands classiques. Conçu pour des parties rapides et stratégiques en solo contre l\'IA ou en local entre amis.';
  String get creditsDesc => isEn
      ? 'Concept, Game Design & Flutter Development\nHassimiou Thioye — L\'Odyssée Edition'
      : 'Concept, Game Design & Développement Flutter\nHassimiou Thioye — Édition L\'Odyssée';

  // Quick presets & in-game HUD
  String get quickPresets => isEn ? 'QUICK PRESETS' : 'MODES RAPIDES';
  String get preset1v1Bot => isEn ? '1 vs Bot' : '1 vs Bot';
  String get preset1v3Bots => isEn ? '1 vs 3 Bots' : '1 vs 3 Bots';
  String get preset2Humans => isEn ? '2 Humans' : '2 Humains';
  String get preset4Humans => isEn ? '4 Humans' : '4 Humains';
  String get actionHistory => isEn ? 'Action History' : 'Historique des actions';
  String get noActionsYet => isEn ? 'No actions yet.' : 'Aucune action pour le moment.';
  String caseShort(int pos) => 'Case $pos';

  // Odyssey Powers
  String get powerTurboLabel => '⚡ +2';
  String get powerBrakeLabel => '🐢 -1';
  String get powerShieldLabel => isEn ? '🛡️ Shield' : '🛡️ Bouclier';
  String get powerTurboArmed =>
      isEn ? '⚡ Turbo armed: +2 on next roll!' : '⚡ Turbo activé : +2 au prochain lancer !';
  String get powerBrakeArmed =>
      isEn ? '🐢 Brake armed: -1 on next roll!' : '🐢 Frein activé : -1 au prochain lancer !';
  String get powerShieldUsed =>
      isEn ? '🛡️ Shield activated for next malus!' : '🛡️ Bouclier activé contre le prochain malus !';

  // Ludo-inspired rules
  String rollSixExtraMsg(String name) => isEn
      ? '🎲 Rolled 6! $name gets a bonus roll!'
      : '🎲 6 ! $name rejoue un tour !';
  String threeSixesMsg(String name) => isEn
      ? '⚠️ Three 6s in a row! $name\'s turn is skipped.'
      : '⚠️ 3 six d\'affilée ! $name passe son tour.';
  String captureMsg(String attacker, String victim, int back) => isEn
      ? '💥 Captured! $attacker bumps $victim back $back spaces!'
      : '💥 Capture ! $attacker renvoie $victim de $back cases !';
  String captureBlockedMsg(String victim) => isEn
      ? '🛡️ $victim blocked the capture!'
      : '🛡️ $victim bloque la capture !';
}
