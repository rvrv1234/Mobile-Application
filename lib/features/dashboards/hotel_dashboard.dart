import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HotelDashboard extends StatefulWidget {
  const HotelDashboard({super.key});

  @override
  State<HotelDashboard> createState() => _HotelDashboardState();
}

class _HotelDashboardState extends State<HotelDashboard> {
  final user = FirebaseAuth.instance.currentUser;
  bool _isUploading = false;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3, // Overview, Profile/Photos, Pricing
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Hotel Manager"),
          backgroundColor: Colors.orange,
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.dashboard), text: "Status"),
              Tab(icon: Icon(Icons.edit), text: "Details"),
              Tab(icon: Icon(Icons.payments), text: "Pricing"),
            ],
            indicatorColor: Colors.white,
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => FirebaseAuth.instance.signOut(),
            )
          ],
        ),
        body: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            var hotelData = snapshot.data!.data() as Map<String, dynamic>;

            return TabBarView(
              children: [
                _buildOverviewTab(hotelData),
                _buildProfileTab(hotelData),
                _buildPricingTab(hotelData),
              ],
            );
          },
        ),
      ),
    );
  }

  // --- TAB 1: OVERVIEW ---
  Widget _buildOverviewTab(Map<String, dynamic> data) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildStatCard("Total Views", "124", Icons.visibility, Colors.blue),
          _buildStatCard("Active Inquiries", "5", Icons.chat, Colors.green),
          _buildStatCard("Current Rating", "4.8", Icons.star, Colors.orange),
        ],
      ),
    );
  }

  // --- TAB 2: PROFILE & PHOTO MANAGEMENT ---
  Widget _buildProfileTab(Map<String, dynamic> data) {
    final nameController = TextEditingController(text: data['hotelName']);
    final phoneController = TextEditingController(text: data['phone']);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Manage Photos", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _buildImageGrid(data['images'] ?? []),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: () => _updateHotelPhotos(),
            icon: const Icon(Icons.add_a_photo),
            label: Text(_isUploading ? "Uploading..." : "Replace All Photos"),
          ),
          const Divider(height: 40),
          const Text("Update Information", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          TextField(controller: nameController, decoration: const InputDecoration(labelText: "Hotel Name", border: OutlineInputBorder())),
          const SizedBox(height: 15),
          TextField(controller: phoneController, decoration: const InputDecoration(labelText: "Phone Number", border: OutlineInputBorder())),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, minimumSize: const Size.fromHeight(50)),
            onPressed: () {
              FirebaseFirestore.instance.collection('users').doc(user!.uid).update({
                'hotelName': nameController.text,
                'phone': phoneController.text,
              });
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profile Updated!")));
            },
            child: const Text("Save Changes", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  // --- TAB 3: PRICING MANAGEMENT ---
  Widget _buildPricingTab(Map<String, dynamic> data) {
    final priceController = TextEditingController(text: data['price']?.toString() ?? "0");

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Icon(Icons.payments_outlined, size: 80, color: Colors.green),
          const Text("Set Your Starting Price", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Text("(Per Night in LKR)", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),
          TextField(
            controller: priceController,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(prefixText: "Rs. ", border: OutlineInputBorder()),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              FirebaseFirestore.instance.collection('users').doc(user!.uid).update({
                'price': double.tryParse(priceController.text) ?? 0,
              });
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Price Updated!")));
            },
            child: const Text("Update Pricing"),
          )
        ],
      ),
    );
  }

  // --- HELPERS ---

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
        title: Text(title),
        trailing: Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildImageGrid(List<dynamic> images) {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        itemBuilder: (context, index) => Container(
          margin: const EdgeInsets.only(right: 10),
          width: 120,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), image: DecorationImage(image: NetworkImage(images[index]), fit: BoxFit.cover)),
        ),
      ),
    );
  }

  Future<void> _updateHotelPhotos() async {
    final picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage();
    if (images.isEmpty) return;

    setState(() => _isUploading = true);
    List<String> newUrls = [];

    for (var img in images.take(2)) {
      var request = http.MultipartRequest("POST", Uri.parse("https://api.cloudinary.com/v1_1/dvy6h5gw3/image/upload"))
        ..fields['upload_preset'] = "ecdxjtec"
        ..files.add(await http.MultipartFile.fromPath('file', img.path));
      
      var response = await request.send();
      if (response.statusCode == 200) {
        var data = jsonDecode(await response.stream.bytesToString());
        newUrls.add(data['secure_url']);
      }
    }

    await FirebaseFirestore.instance.collection('users').doc(user!.uid).update({'images': newUrls});
    setState(() => _isUploading = false);
  }
}