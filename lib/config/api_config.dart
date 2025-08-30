class ApiConfig {
  static const String baseUrl = 'https://api.quran.com/api/v4';
  
  // Recitation ID pour Mahmoud Khalil Al-Hussary
  static const int hussaryRecitationId = 7; // ID officiel sur Quran.com
  
  // Endpoints publics (pas besoin d'authentification)
  static const String chaptersEndpoint = '/chapters';
  static const String recitationsEndpoint = '/resources/recitations';
  static const String chapterRecitationsEndpoint = '/chapter_recitations';
  static const String versesEndpoint = '/verses/by_chapter';
  
  // Tanzil text source
  static const String tanzilBaseUrl = 'https://tanzil.net/trans/';
  static const String tanzilTextType = 'uthmani';
  
  // URLs audio alternatives (endpoints publics)
  static const String everyAyahBaseUrl = 'https://download.quranicaudio.com/quran/mahmood_khaleel_al-husaree';
  static const String hussaryAudioPath = '';
}
