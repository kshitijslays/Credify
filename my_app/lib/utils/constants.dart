class AppConstants {
  // App info
  static const String appName = 'Credify';
  static const String appTagline = 'Verify before you trust';

  // Firebase collections
  static const String usersCollection = 'users';
  static const String postsCollection = 'posts';
  static const String reelsCollection = 'reels';
  static const String commentsCollection = 'comments';
  static const String votesCollection = 'votes';
  static const String notificationsCollection = 'notifications';
  static const String aiResultsCollection = 'aiResults';

  // Storage paths
  static const String profileImagesPath = 'profile_images';
  static const String postImagesPath = 'post_images';
  static const String reelVideosPath = 'reel_videos';
  static const String reelThumbnailsPath = 'reel_thumbnails';

  // Pagination
  static const int postsPerPage = 20;
  static const int commentsPerPage = 30;
  static const int notificationsPerPage = 30;

  // Credibility thresholds
  static const double credibleThreshold = 0.75;
  static const double uncertainThreshold = 0.50;
  static const double suspiciousThreshold = 0.25;

  // Categories
  static const List<String> postCategories = [
    'General',
    'Politics',
    'Science',
    'Health',
    'Technology',
    'Finance',
    'Entertainment',
    'Sports',
  ];
}
