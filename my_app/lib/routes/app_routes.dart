import 'package:flutter/material.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/auth/auth_wrapper.dart';
import '../screens/navigation/bottom_nav_screen.dart';
import '../screens/feed/feed_screen.dart';
import '../screens/feed/post_detail_screen.dart';
import '../screens/feed/comments_screen.dart';
import '../screens/reels/reels_screen.dart';
import '../screens/reels/reel_player_screen.dart';
import '../screens/create/create_post_screen.dart';
import '../screens/create/create_reel_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/edit_profile_screen.dart';

class AppRoutes {
  static const String auth = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String feed = '/feed';
  static const String postDetail = '/post-detail';
  static const String comments = '/comments';
  static const String reels = '/reels';
  static const String reelPlayer = '/reel-player';
  static const String createPost = '/create-post';
  static const String createReel = '/create-reel';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';

  static Map<String, WidgetBuilder> get routes => {
        auth: (_) => const AuthWrapper(),
        login: (_) => const LoginScreen(),
        signup: (_) => const SignupScreen(),
        home: (_) => const BottomNavScreen(),
        feed: (_) => const FeedScreen(),
        createPost: (_) => const CreatePostScreen(),
        createReel: (_) => const CreateReelScreen(),
        notifications: (_) => const NotificationsScreen(),
        profile: (_) => const ProfileScreen(),
        editProfile: (_) => const EditProfileScreen(),
      };
}
