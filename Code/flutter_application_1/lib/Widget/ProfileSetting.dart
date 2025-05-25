import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class ProfileScreen extends StatefulWidget {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;


  // Constructor with optional dependency injection
   ProfileScreen({
    Key? key,
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : auth = auth ?? FirebaseAuth.instance,
        firestore = firestore ?? FirebaseFirestore.instance,
        super(key: key);
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  
  bool _isEditing = false;
  bool _isLoading = true;
  bool _isUploadingImage = false;
  User? _currentUser;
  DocumentSnapshot? _userData;
  File? _profileImageFile;
  final ImagePicker _picker = ImagePicker();
  String? _profileImageUrl;

  @override
  void initState() {
    super.initState();
    _loadUserData(); // Fetch user info on screen load
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);
    
    try {
      _currentUser = widget.auth.currentUser;
      if (_currentUser != null) {
        _userData = await widget.firestore
            .collection('users')
            .doc(_currentUser!.uid)
            .get();
            
        if (_userData!.exists) {
           // Populate form with existing data
          final data = _userData!.data() as Map<String, dynamic>;
          _nameController.text = data['name'] ?? '';
          _emailController.text = _currentUser!.email ?? '';
          _phoneController.text = data['phone'] ?? '';
          _countryController.text = data['country'] ?? ''; 
          _profileImageUrl = data['profileImageUrl'] ?? _currentUser?.photoURL;
        } else {
          // Create user document with all required fields
          await widget.firestore
              .collection('users')
              .doc(_currentUser!.uid)
              .set({
                'name': _currentUser!.displayName ?? '',
                'email': _currentUser!.email ?? '',
                'phone': '',
                'country': '',
                'profileImageUrl': _currentUser?.photoURL,
                'createdAt': FieldValue.serverTimestamp(),
                'updatedAt': FieldValue.serverTimestamp(),
              });
              
          _userData = await widget.firestore // Reload data
              .collection('users')
              .doc(_currentUser!.uid)
              .get();
        }
      }
    } catch (e) {
      print('Error loading user data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Pick image from gallery
  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() {
          _profileImageFile = File(image.path);
        });
      }
    } catch (e) {
      print("Error picking image: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick image: ${e.toString()}')),
      );
    }
  }

  // Capture image from camera
  Future<void> _takePhoto() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() {
          _profileImageFile = File(image.path);
        });
      }
    } catch (e) {
      print("Error taking photo: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to take photo: ${e.toString()}')),
      );
    }
  }

  // Upload selected profile image to Firebase Storage and update Firestore + Auth
  Future<void> _uploadProfileImage() async {
    if (_profileImageFile == null) return;
    
    setState(() => _isUploadingImage = true);
    
    try {
      // Upload to Firebase Storage
      final fileName = 'profile_${_currentUser!.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = FirebaseStorage.instance.ref().child('profile_images/$fileName');
      final uploadTask = ref.putFile(_profileImageFile!);
      final snapshot = await uploadTask.whenComplete(() {});
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      // Update Firestore with new image URL
      await widget.firestore
          .collection('users')
          .doc(_currentUser!.uid)
          .update({
            'profileImageUrl': downloadUrl,
            'updatedAt': FieldValue.serverTimestamp(),
          });
      
      // Update Firebase Auth photoURL
      await _currentUser!.updatePhotoURL(downloadUrl);
      
      setState(() {
        _profileImageUrl = downloadUrl;
        _profileImageFile = null;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile picture updated successfully')),
      );
    } catch (e) {
      print("Error uploading image: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to upload image: ${e.toString()}')),
      );
    } finally {
      setState(() => _isUploadingImage = false);
    }
  }

  // Save profile updates
  Future<void> _saveProfile() async {
    if (_currentUser == null) return;
    
    setState(() => _isLoading = true);
    
    try {
      // Upload image first if there's a new one
      if (_profileImageFile != null) {
        await _uploadProfileImage();
      }
      
      // Update profile data
      await widget.firestore
          .collection('users')
          .doc(_currentUser!.uid)
          .update({
            'name': _nameController.text,
            'phone': _phoneController.text,
            'country': _countryController.text,
            'updatedAt': FieldValue.serverTimestamp(),
          });
          
      // Update display name in Auth if changed
      if (_nameController.text != _currentUser!.displayName) {
        await _currentUser!.updateDisplayName(_nameController.text);
      }
      
      setState(() => _isEditing = false);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile updated successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating profile: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: Text('Profile', style: TextStyle(color: Colors.white)),
          centerTitle: true,
          elevation: 0,
        ),
        body: Center(child: CircularProgressIndicator()),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text('Profile', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black,
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: _profileImageFile != null
                            ? FileImage(_profileImageFile!) as ImageProvider
                            : _profileImageUrl != null
                                ? NetworkImage(_profileImageUrl!)
                                : AssetImage('assets/profile_picture.jpg') as ImageProvider,
                      ),
                      if (_isEditing)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                            ),
                            child: PopupMenuButton<String>(
                              icon: Icon(Icons.camera_alt, color: Colors.white),
                              onSelected: (value) {
                                if (value == 'gallery') {
                                  _pickImage();
                                } else if (value == 'camera') {
                                  _takePhoto();
                                }
                              },
                              itemBuilder: (BuildContext context) => [
                                PopupMenuItem(
                                  value: 'gallery',
                                  child: Text('Choose from Gallery'),
                                ),
                                PopupMenuItem(
                                  value: 'camera',
                                  child: Text('Take a Photo'),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 16),
                  
                  // Last updated date
                  Text(
                    _nameController.text.isNotEmpty 
                        ? _nameController.text 
                        : 'No name provided',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Last updated: ${_userData?.data().toString().contains('updatedAt') == true
                      ? _userData!['updatedAt']?.toDate()?.toString()?.split(' ')[0] ?? 'Unknown'
                      : 'Never'}',
                    style: TextStyle(
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 20),
                  
                  if (_isUploadingImage)
                    Padding(
                      padding: EdgeInsets.only(bottom: 20),
                      child: CircularProgressIndicator(),
                    ),
                  
                  // Edit/Save button
                  ElevatedButton(
                    onPressed: () {
                      if (_isEditing) {
                        _saveProfile();
                      } else {
                        setState(() => _isEditing = true);
                      }
                    },
                    child: Text(_isEditing ? 'Save' : 'Edit'),
                  ),
                  SizedBox(height: 20),
                  
                  _buildEditableField('Your Name:', _nameController),
                  _buildEditableField('Your Email:', _emailController, enabled: false),
                  _buildEditableField('Phone:', _phoneController),
                  _buildEditableField('Country:', _countryController),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        unselectedItemColor: Colors.white,
        backgroundColor: Colors.black,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person, color: Colors.blue),
            label: 'Profile',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.cloud_upload),
            label: 'Upload',
          ),
        ],
        currentIndex: 1,
        selectedItemColor: Colors.blue,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/home');
          } else if (index == 2) {
            Navigator.pushReplacementNamed(context, '/upload');
          }
        },
      ),
    );
  }

 Widget _buildEditableField(String label, TextEditingController controller, {bool enabled = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: TextField(
              controller: controller,
              enabled: _isEditing && enabled,
              decoration: InputDecoration(
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _countryController.dispose();
    _nameController.dispose();
    super.dispose();
  }
}