import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tourist_app/shared/constants.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:ui'; // REQUIRED FOR BLUR

class HotelSignUp extends StatefulWidget {
  const HotelSignUp({super.key});

  @override
  State<HotelSignUp> createState() => _HotelSignUpState();
}

class _HotelSignUpState extends State<HotelSignUp> {
  final _formKey = GlobalKey<FormState>();

  String? selectedDistrict; 
  final _hotelNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController(); 
  bool _isLoading = false;
  List<XFile> _selectedImages = []; 
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImages() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages = images.take(2).toList();
      });
    }
  }

  Future<List<String>> _uploadToCloudinary(String uid) async {
    List<String> urls = [];
    const String cloudName = "dvy6h5gw3"; 
    const String uploadPreset = "ecdxjtec"; 

    for (var i = 0; i < _selectedImages.length; i++) {
      final url = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");
      var request = http.MultipartRequest("POST", url)
        ..fields['upload_preset'] = uploadPreset
        ..fields['folder'] = 'hotel_images';

      request.files.add(await http.MultipartFile.fromPath('file', _selectedImages[i].path));

      var response = await request.send();
      if (response.statusCode == 200) {
        var responseData = await response.stream.toBytes();
        var responseString = String.fromCharCodes(responseData);
        var jsonResponse = jsonDecode(responseString);
        urls.add(jsonResponse['secure_url']); 
      } else {
        throw Exception("Cloudinary Upload Failed");
      }
    }
    return urls;
  }

  Future<void> registerHotel() async {
    if (!_formKey.currentState!.validate()) {
      return; 
    }

    if (selectedDistrict == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select a District")));
      return;
    }

    if (_selectedImages.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select 2 photos")));
      return;
    }

    setState(() => _isLoading = true);
    User? user;

    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
              email: _emailController.text.trim(),
              password: _passwordController.text.trim());
      
      user = userCredential.user;
      List<String> imageUrls = await _uploadToCloudinary(user!.uid);

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'hotelName': _hotelNameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'district': selectedDistrict,
        'images': imageUrls,
        'role': 'hotel',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Hotel Registered!"), backgroundColor: Colors.green));
        Navigator.pop(context);
      }
    } catch (e) {
      if (user != null) await user.delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}"), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, // Allows background to show behind AppBar
      appBar: AppBar(
        title: const Text("Hotel Registration", style: TextStyle(color: Colors.white)), 
        backgroundColor: Colors.transparent, // Transparent to show background
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          // --- 1. BLURRED NATURE BACKGROUND ---
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage("https://images.pexels.com/photos/3244513/pexels-photo-3244513.jpeg"), 
                fit: BoxFit.cover,
              ),
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(color: Colors.black.withOpacity(0.4)), // Darken for readability
            ),
          ),

          // --- 2. FORM CONTENT ---
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 120, 20, 20), // Top padding for AppBar space
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const Icon(Icons.hotel, size: 80, color: Colors.orangeAccent),
                  const SizedBox(height: 20),
                  
                  TextFormField(
                    controller: _hotelNameController, 
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: "Hotel Name", 
                      labelStyle: const TextStyle(color: Colors.white70),
                      enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
                      focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.orangeAccent)),
                    ),
                    validator: (val) => val!.isEmpty ? "Enter your hotel name" : null,
                  ),
                  const SizedBox(height: 15),
                  
                  DropdownButtonFormField<String>(
                    dropdownColor: Colors.grey[900],
                    style: const TextStyle(color: Colors.white),
                    value: selectedDistrict,
                    hint: const Text("Select District", style: TextStyle(color: Colors.white70)),
                    decoration: const InputDecoration(
                      labelText: "Location", 
                      labelStyle: TextStyle(color: Colors.white70),
                      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
                      prefixIcon: Icon(Icons.location_on, color: Colors.orangeAccent),
                    ),
                    items: sriLankanDistricts.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                    onChanged: (val) => setState(() => selectedDistrict = val),
                  ),
                  const SizedBox(height: 15),
                  
                  TextFormField(
                    controller: _phoneController, 
                    keyboardType: TextInputType.phone, 
                    maxLength: 10,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: "Phone", 
                      labelStyle: TextStyle(color: Colors.white70),
                      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
                      prefixIcon: Icon(Icons.phone, color: Colors.orangeAccent), 
                      counterText: "",
                    ),
                    validator: (val) {
                      if (val!.length != 10) return "Must be exactly 10 digits";
                      if (!RegExp(r'^[0-9]+$').hasMatch(val)) return "Numbers only please";
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),
                  
                  TextFormField(
                    controller: _emailController, 
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: "Email", 
                      labelStyle: TextStyle(color: Colors.white70),
                      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
                    ),
                    validator: (val) {
                      if (val!.isEmpty) return "Enter your email";
                      if (!val.contains('@') || !val.contains('.')) return "Enter a valid email address";
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),
                  
                  TextFormField(
                    controller: _passwordController, 
                    obscureText: true, 
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: "Password", 
                      labelStyle: TextStyle(color: Colors.white70),
                      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
                    ),
                    validator: (val) => val!.length < 6 ? "Minimum 6 characters required" : null,
                  ),
                  const SizedBox(height: 20),
                  
                  ElevatedButton.icon(
                    onPressed: _pickImages,
                    icon: const Icon(Icons.add_a_photo),
                    label: Text(_selectedImages.isEmpty ? "Select 2 Hotel Photos" : "${_selectedImages.length} Photos Selected"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.2), 
                      foregroundColor: Colors.white, 
                      minimumSize: const Size.fromHeight(50),
                    ),
                  ),
                  const SizedBox(height: 30),
                  
                  _isLoading 
                    ? const CircularProgressIndicator(color: Colors.orangeAccent)
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orangeAccent, 
                          minimumSize: const Size.fromHeight(50),
                        ),
                        onPressed: registerHotel,
                        child: const Text("Register Hotel", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}