import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io' show Platform;
import 'package:flutter_application_1/utilsfile/date_utilis.dart' as mydate;


class DescriptionScreen extends StatelessWidget {
  final FirebaseFirestore firestore;
  
  // Constructor with optional dependency injection for testing
   DescriptionScreen({
    FirebaseFirestore? firestore,
    Key? key,
  }) : firestore = firestore ?? FirebaseFirestore.instance,
       super(key: key);
  Future<void> _openMap(BuildContext context, double latitude, double longitude) async {
  final String url = Platform.isAndroid
      ? 'geo:$latitude,$longitude?q=$latitude,$longitude'
      : 'https://maps.apple.com/?q=$latitude,$longitude';

  // Method to launch maps app or browser with given coordinates
  if (await canLaunchUrl(Uri.parse(url))) {
    await launchUrl(Uri.parse(url));
  } else {
    // Fallback to browser URL
    final fallbackUrl = 'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
    if (await canLaunchUrl(Uri.parse(fallbackUrl))) {
      await launchUrl(Uri.parse(fallbackUrl));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not launch maps')),
      );
    }
  }
}

  @override
  Widget build(BuildContext context) {
    // Retrieve the document ID passed as an argument
    final String docId = ModalRoute.of(context)!.settings.arguments as String;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context); // Navigate back
          },
        ),
        title: const Text('Details', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        elevation: 0,
      ),
      body: FutureBuilder<DocumentSnapshot>(

        // Fetch picture document from Firestore
        future: firestore.collection('pictures').doc(docId).get(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Picture not found'));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Display the image or placeholder
                Container(
                  height: 300,
                  width: double.infinity,
                  color: Colors.grey[300],
                  child: data['imageUrl'] != null
                      ? Image.network(data['imageUrl'], fit: BoxFit.cover)
                      : Center(
                          child: Icon(Icons.image, size: 50, color: Colors.grey[600]),
                        ),
                ),
                const SizedBox(height: 20),
                Text(
                  data['title'] ?? 'No title',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                
                // Uploader and Date
                FutureBuilder<DocumentSnapshot>(
                  future: firestore.collection('users').doc(data['uploaderId']).get(),
                  builder: (context, userSnapshot) {
                    if (userSnapshot.connectionState == ConnectionState.waiting) {
                      return Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.grey,
                            child: const Icon(Icons.person, size: 16, color: Colors.white),
                          ),
                          const SizedBox(width: 8),
                          const Text('Loading...'),
                        ],
                      );
                    }
                    
                    if (userSnapshot.hasError || !userSnapshot.hasData || !userSnapshot.data!.exists) {
                      return Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.grey,
                            child: const Icon(Icons.person, size: 16, color: Colors.white),
                          ),
                          const SizedBox(width: 8),
                          const Text('Unknown user'),
                        ],
                      );
                    }
                    
                    final userData = userSnapshot.data!.data() as Map<String, dynamic>;
                    final profileImageUrl = userData['profileImageUrl'];
                    final userName = userData['name'] ?? 'Anonymous';
                    
                    return Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.grey,
                          backgroundImage: profileImageUrl != null 
                              ? NetworkImage(profileImageUrl) 
                              : null,
                          child: profileImageUrl == null 
                              ? const Icon(Icons.person, size: 16, color: Colors.white)
                              : null,
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              mydate.DateUtils.formatDate(data['uploadDate']?.toDate()),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                
                // Views Count
                Text(
                  '${data['views'] ?? 0} views',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 20),
                
                // Description Section
                const Text(
                  'Description:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  data['description'] ?? 'No description provided',
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 20),

                // Location Section
              if (data['latitude'] != null && data['longitude'] != null) ...[
                const Text(
                  'Location:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.location_on, color: Colors.red),
                    SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _openMap(context, data['latitude'], data['longitude']),
                      child: Text(
                        'View on Map',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
              ],
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Unknown date';
    return '${date.day}/${date.month}/${date.year}';
  }
}