import 'package:flutter/material.dart';

class CommunityFeedback extends StatelessWidget {
  final int likes;
  final int comments;

  const CommunityFeedback({
    super.key,
    required this.likes,
    required this.comments,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title
        const Text(
          "Community Feedback",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        // Likes and Comments Row
        Row(
          children: [
            Row(
              children: [
                const Icon(Icons.thumb_up, size: 20, color: Colors.blue),
                const SizedBox(width: 4),
                Text(
                  "$likes",
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Row(
              children: [
                const Icon(Icons.comment, size: 20, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  "$comments",
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Comment Input Field
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const TextField(
            maxLines: 5,
            decoration: InputDecoration(

              hintText: "Write a comment...",
              border: InputBorder.none,
             
            ),
          ),

        ),
        SizedBox(height: 12),
        ElevatedButton(onPressed: (){}, child: Text("Post Comment", style: TextStyle(color: Colors.white),),
        
        style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),)
      ],
    );
  }
}
