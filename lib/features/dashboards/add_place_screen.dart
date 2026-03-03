import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddPlaceScreen extends StatefulWidget {
  const AddPlaceScreen({super.key});

  @override
  State<AddPlaceScreen> createState() => _AddPlaceScreenState();
}

class _AddPlaceScreenState extends State<AddPlaceScreen> {
  final nameController = TextEditingController();
  final descController = TextEditingController();
  List<XFile> _selectedImages = [];
  bool _isUploading = false;

  // Same Cloudinary upload logic
  Future<void> _pickAndUploadPlace() async {
  if (_selectedImages.length < 3) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select 3 photos")));
    return;
  }

  setState(() => _isUploading = true);
  List<String> imageUrls = [];

  try {
    for (var img in _selectedImages) {
      print("Uploading: ${img.path}"); // Debug log
      
      var request = http.MultipartRequest(
        "POST", 
        Uri.parse("https://api.cloudinary.com/v1_1/dvy6h5gw3/image/upload")
      )
      ..fields['upload_preset'] = "ecdxjtec"
      ..files.add(await http.MultipartFile.fromPath('file', img.path));
      
      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      
      if (response.statusCode == 200) {
        var data = jsonDecode(responseData);
        imageUrls.add(data['secure_url']);
        print("Upload success: ${data['secure_url']}");
      } else {
        print("Cloudinary Error: $responseData"); // This will tell you why it failed
        throw Exception("Cloudinary upload failed with status: ${response.statusCode}");
      }
    }

    // Only add to Firestore if we have images
    if (imageUrls.length == 3) {
      await FirebaseFirestore.instance.collection('places').add({
        'name': nameController.text,
        'description': descController.text,
        'images': imageUrls,
        'createdAt': FieldValue.serverTimestamp(),
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Place Published!")));
        Navigator.pop(context);
      }
    }
  } catch (e) {
    print("Error caught: $e");
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to publish: $e"), backgroundColor: Colors.red),
      );
    }
  } finally {
    if (mounted) setState(() => _isUploading = false);
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add New Tourist Place"), backgroundColor: Colors.redAccent),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: "Place Name", border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(controller: descController, maxLines: 4, decoration: const InputDecoration(labelText: "Description", border: OutlineInputBorder())),
            const SizedBox(height: 20),
            
            ElevatedButton.icon(
              onPressed: () async {
                final picker = ImagePicker();
                final picked = await picker.pickMultiImage();
                if (picked.length >= 3) {
                  setState(() => _selectedImages = picked.take(3).toList());
                }
              },
              icon: const Icon(Icons.photo_library),
              label: Text("Select 3 Photos (${_selectedImages.length} selected)"),
            ),
            
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _isUploading ? null : _pickAndUploadPlace,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, minimumSize: const Size.fromHeight(50)),
              child: _isUploading ? const CircularProgressIndicator(color: Colors.white) : const Text("Publish Place", style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }
}