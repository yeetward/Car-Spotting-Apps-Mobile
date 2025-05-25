import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreen extends StatelessWidget {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  // Constructor with optional dependency injection for testing
  HomeScreen({
    FirebaseFirestore? firestore, 
    FirebaseAuth? auth,
    Key? key,
  }) : 
    firestore = firestore ?? FirebaseFirestore.instance,
    auth = auth ?? FirebaseAuth.instance,
    super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('CarSpotting', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        elevation: 0,
        actions: [
          // Logout button

          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              auth.signOut(); // Sign out current user
              Navigator.pushReplacementNamed(context, '/auth'); // Redirect to auth screen
            },
          ),
        ],
      ),

      // StreamBuilder to listen for live updates from Firestore
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore.collection('pictures').orderBy('uploadDate', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No pictures available'));
          }

          // Build list of picture cards
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(thickness: 1, color: Colors.black), 

                // Welcome header
                const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  '🚗 Welcome to CarSpotting!',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black, // Adds a distinctive brand color
                    letterSpacing: 1.2,
                  ),
                ),
              ),

              // Trending label
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Text(
                  '🔥 Trending Now',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.deepOrange, // Highlights the section
                  ),
                ),
              ),
              
              // Map Firestore documents to widgets
                ...snapshot.data!.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return _buildPictureItem(
                    context, 
                    data['title'] ?? 'No title',
                    data['uploaderId'] ?? '', 
                    '${data['views'] ?? 0} views',
                    _formatDate(data['uploadDate']?.toDate()),
                    data['imageUrl'],
                    doc.id,
                  );
                }).toList(),
              ],
            ),
          );
        },
      ),

      // Bottom navigation bar
      bottomNavigationBar: BottomNavigationBar(
        unselectedItemColor: Colors.white,
        backgroundColor: Colors.black,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.cloud_upload),
            label: 'Upload',
          ),
        ],
        currentIndex: 0,
        selectedItemColor: Colors.blue,
        onTap: (index) {
          if (index == 1) {
            Navigator.pushNamed(context, '/profile');
          } else if (index == 2) {
            Navigator.pushNamed(context, '/upload');
          }
        },
      ),
    );
  }

  // Utility function to format DateTime objects
  String _formatDate(DateTime? date) {
    if (date == null) return 'Unknown date';
    return '${date.day}/${date.month}/${date.year}';
  }
  
  // Widget builder for each picture card
  Widget _buildPictureItem(BuildContext context, String title, String uploaderId, 
    String views, String date, String? imageUrl, String docId) {
  return Card(
    margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    elevation: 2,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final user = auth.currentUser;

        // Handle view tracking
        if (user != null) {
          final doc = await firestore.collection('pictures').doc(docId).get();
          final data = doc.data() as Map<String, dynamic>;
          final viewers = List<String>.from(data['viewers'] ?? []);
          
           // Update view count if user hasn’t viewed before
          if (!viewers.contains(user.uid)) {
            await firestore.collection('pictures').doc(docId).update({
              'views': FieldValue.increment(1),
              'viewers': FieldValue.arrayUnion([user.uid]),
            });
          }
        }
        
        // Navigate to picture description
        Navigator.pushNamed(
          context, 
          '/description',
          arguments: docId,
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        
        // Image section
        children: [
          ClipRRect(

            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            child: Container(
              height: 220,
              color: Colors.grey[200],
              child: imageUrl != null 
                  ? Image.network(
                      imageUrl, 
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded / 
                                  loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        );
                      },
                    )
                  : Center(
                      child: Icon(
                        Icons.car_rental,
                        size: 60,
                        color: Colors.grey[400],
                      ),
                    ),
            ),
          ),

           // Text section below image
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 8),

                 // FutureBuilder for uploader info
                FutureBuilder<DocumentSnapshot>(
                  future: firestore.collection('users').doc(uploaderId).get(),
                  builder: (context, userSnapshot) {
                     // Loading state
                    if (userSnapshot.connectionState == ConnectionState.waiting) {
                      return Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.grey[300],
                            child: Icon(Icons.person, color: Colors.white, size: 16),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Loading...',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                          Spacer(),
                          Text(
                            '$views · $date',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      );
                    }
                    
                    // Error or no user data
                    if (userSnapshot.hasError || !userSnapshot.hasData || !userSnapshot.data!.exists) {
                      return Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.grey[300],
                            child: Icon(Icons.person, color: Colors.white, size: 16),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Anonymous',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                          Spacer(),
                          Text(
                            '$views · $date',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      );
                    }
                    
                    // Show uploader info with image if available
                    final userData = userSnapshot.data!.data() as Map<String, dynamic>;
                    final profileImageUrl = userData['profileImageUrl'];
                    final userName = userData['name'] ?? 'Anonymous';
                    
                    return Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.grey[300],
                          backgroundImage: profileImageUrl != null 
                              ? NetworkImage(profileImageUrl) 
                              : null,
                          child: profileImageUrl == null 
                              ? Icon(Icons.person, color: Colors.white, size: 16)
                              : null,
                        ),
                        SizedBox(width: 8),
                        Text(
                          userName,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                        Spacer(),
                        Icon(Icons.remove_red_eye, size: 16, color: Colors.grey),
                        SizedBox(width: 4),
                        Text(
                          views.split(' ')[0],
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          date,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
}




