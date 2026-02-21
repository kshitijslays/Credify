import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../widgets/feed/post_card.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final dummyPosts = [
      {
        "username": "Rahul",
        "content": "Drinking hot water cures cancer instantly.",
        "aiScore": 20,
        "real": 10,
        "fake": 80,
        "notSure": 10,
        "time": "2h ago",
      },
      {
        "username": "Ananya",
        "content": "Government announces free laptops for all students.",
        "aiScore": 55,
        "real": 30,
        "fake": 40,
        "notSure": 30,
        "time": "5h ago",
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Credify",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
        ],
      ),

      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: dummyPosts.length,
        itemBuilder: (context, index) {

          final post = dummyPosts[index];

          return PostCard(
            username: post["username"] as String,
            content: post["content"] as String,
            aiScore: post["aiScore"] as int,
            realPercent: post["real"] as int,
            fakePercent: post["fake"] as int,
            notSurePercent: post["notSure"] as int,
            time: post["time"] as String,
          );
        },
      ),
    );
  }
}