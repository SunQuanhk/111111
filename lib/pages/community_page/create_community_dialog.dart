import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io' show File;
import 'community.dart';

class CreateCommunityDialog extends StatefulWidget {
  final Function(Community) onCreated;

  const CreateCommunityDialog({
    super.key,
    required this.onCreated,
  });

  @override
  State<CreateCommunityDialog> createState() => _CreateCommunityDialogState();
}

class _CreateCommunityDialogState extends State<CreateCommunityDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  File? _selectedImage;
  bool _isLoading = false;
  double _uploadProgress = 0.0;

  Future<void> _pickImage() async {
    final pickedFile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 600,
      imageQuality: 85,
    );
    if (!mounted) return;
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<String?> _uploadHeadImage(String communityId) async {
    if (_selectedImage == null) return null;
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = FirebaseStorage.instance
        .ref()
        .child('communityHeads/$communityId/$fileName');

    final uploadTask = ref.putFile(_selectedImage!);

    final sub = uploadTask.snapshotEvents.listen((snapshot) {
      if (!mounted) return;
      setState(() {
        _uploadProgress = (snapshot.totalBytes > 0)
            ? snapshot.bytesTransferred / snapshot.totalBytes
            : 0.0;
      });
    });

    try {
      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } finally {
      await sub.cancel();
    }
  }

  Future<void> _createCommunity() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a community name')),
      );
      return;
    }
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a head image')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final communityRef = await FirebaseFirestore.instance
          .collection('communities')
          .add({
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'authorId': user.uid,
        'headImageUrl': '',
        'members': 1,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isActive': true,
      });

      final imageUrl = await _uploadHeadImage(communityRef.id);
      if (imageUrl != null) {
        await communityRef.update({'headImageUrl': imageUrl});
      }

      await communityRef.collection('roles').doc(user.uid).set({
        'role': 'owner',
        'addedAt': FieldValue.serverTimestamp(),
      });

      final communityDoc = await communityRef.get();
      final community = Community.fromFirestore(
        communityDoc as DocumentSnapshot<Map<String, dynamic>>,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Community created successfully!')),
      );
      Navigator.of(context).pop();
      widget.onCreated(community);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(Icons.group_add,
                      size: 32, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 12),
                  Text("Create Community",
                      style: Theme.of(context).textTheme.headlineSmall),
                ],
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: "Community Name",
                  hintText: "Enter community name",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                maxLength: 50,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: "Description",
                  hintText: "Optional description",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 3,
                maxLength: 200,
              ),
              const SizedBox(height: 16),
              Text("Head Image",
                  style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 8),
              InkWell(
                onTap: _isLoading ? null : _pickImage,
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: Theme.of(context).colorScheme.outline, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _selectedImage != null
                      ? Image.file(_selectedImage!, fit: BoxFit.cover)
                      : const Center(child: Text("Tap to select image (Required)")),
                ),
              ),
              if (_uploadProgress > 0 && _uploadProgress < 1) ...[
                LinearProgressIndicator(value: _uploadProgress),
                Text('${(_uploadProgress * 100).toStringAsFixed(0)}% uploaded'),
              ],
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed:
                        _isLoading ? null : () => Navigator.of(context).pop(),
                    child: const Text("Cancel"),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _createCommunity,
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text("Create"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
