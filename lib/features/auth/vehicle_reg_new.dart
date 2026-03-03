import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tourist_app/shared/constants.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class VehicleRegNew extends StatefulWidget {
  const VehicleRegNew({super.key});

  @override
  State<VehicleRegNew> createState() => _VehicleRegNewState();
}

class _VehicleRegNewState extends State<VehicleRegNew> {
  // 1. THE MASTER VALIDATION KEY
  final _formKey = GlobalKey<FormState>();

  String? selectedDistrict; 
  final _vehicleTypeController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController(); 
  bool _isLoading = false;
  List<XFile> _selectedImages = []; 
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImages() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() { _selectedImages = images.take(2).toList(); });
    }
  }

  Future<List<String>> _uploadToCloudinary() async {
    List<String> urls = [];
    const String cloudName = "dvy6h5gw3"; 
    const String uploadPreset = "ecdxjtec"; 
    for (var i = 0; i < _selectedImages.length; i++) {
      final url = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");
      var request = http.MultipartRequest("POST", url)
        ..fields['upload_preset'] = uploadPreset
        ..fields['folder'] = 'vehicle_images';
      request.files.add(await http.MultipartFile.fromPath('file', _selectedImages[i].path));
      var response = await request.send();
      if (response.statusCode == 200 || response.statusCode == 201) {
        var responseData = await response.stream.bytesToString();
        var jsonResponse = jsonDecode(responseData);
        urls.add(jsonResponse['secure_url']); 
      }
    }
    return urls;
  }

  Future<void> registerVehicle() async {
    // 2. TRIGGER THE VALIDATORS
    if (!_formKey.currentState!.validate()) {
      return; // Stop if any text field logic fails
    }

    if (selectedDistrict == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select a District")));
      return;
    }

    if (_selectedImages.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select 2 vehicle photos")));
      return;
    }

    setState(() => _isLoading = true);
    try {
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(), password: _passwordController.text.trim());
      
      List<String> imageUrls = await _uploadToCloudinary();
      
      await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
        'uid': userCredential.user!.uid,
        'vehicleType': _vehicleTypeController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'district': selectedDistrict,
        'images': imageUrls,
        'role': 'vehicle',
        'createdAt': FieldValue.serverTimestamp(),
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Vehicle Registered!"), backgroundColor: Colors.green));
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Vehicle Registration"), backgroundColor: Colors.blue),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form( // 3. WRAP EVERYTHING IN A FORM WIDGET
          key: _formKey,
          child: Column(
            children: [
              const Icon(Icons.directions_car, size: 80, color: Colors.blue),
              const SizedBox(height: 20),
              
              TextFormField(
                controller: _vehicleTypeController, 
                decoration: const InputDecoration(labelText: "Vehicle Type (e.g. Toyota Aqua)", border: OutlineInputBorder()),
                validator: (val) => val!.isEmpty ? "Enter vehicle type" : null,
              ),
              const SizedBox(height: 15),
              
              DropdownButtonFormField<String>(
                value: selectedDistrict, 
                hint: const Text("Select District"),
                decoration: const InputDecoration(labelText: "Location", border: OutlineInputBorder(), prefixIcon: Icon(Icons.location_on)),
                items: sriLankanDistricts.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                onChanged: (val) => setState(() => selectedDistrict = val),
                validator: (val) => val == null ? "Select a district" : null,
              ),
              const SizedBox(height: 15),
              
              // PHONE VALIDATION
              TextFormField(
                controller: _phoneController, 
                keyboardType: TextInputType.phone, 
                maxLength: 10,
                decoration: const InputDecoration(labelText: "Phone", border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone), counterText: ""),
                validator: (val) {
                  if (val!.length != 10) return "Phone must be exactly 10 digits";
                  if (!RegExp(r'^[0-9]+$').hasMatch(val)) return "Numbers only";
                  return null;
                },
              ),
              const SizedBox(height: 15),
              
              // EMAIL VALIDATION
              TextFormField(
                controller: _emailController, 
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder()),
                validator: (val) {
                  if (val!.isEmpty) return "Enter email";
                  if (!val.contains('@') || !val.contains('.')) return "Enter a valid email address";
                  return null;
                },
              ),
              const SizedBox(height: 15),
              
              // PASSWORD VALIDATION
              TextFormField(
                controller: _passwordController, 
                obscureText: true, 
                decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder()),
                validator: (val) => val!.length < 6 ? "Minimum 6 characters required" : null,
              ),
              const SizedBox(height: 20),
              
              ElevatedButton.icon(
                onPressed: _pickImages, 
                icon: const Icon(Icons.add_a_photo),
                label: Text(_selectedImages.isEmpty ? "Select 2 Vehicle Photos" : "${_selectedImages.length} Photos Selected"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[200], foregroundColor: Colors.black, minimumSize: const Size.fromHeight(50)),
              ),
              const SizedBox(height: 30),
              
              _isLoading ? const CircularProgressIndicator(color: Colors.blue) : ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, minimumSize: const Size.fromHeight(50)),
                onPressed: registerVehicle, 
                child: const Text("Register Vehicle", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}