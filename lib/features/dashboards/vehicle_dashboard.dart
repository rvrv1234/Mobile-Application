import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class VehicleDashboard extends StatefulWidget {
  const VehicleDashboard({super.key});

  @override
  State<VehicleDashboard> createState() => _VehicleDashboardState();
}

class _VehicleDashboardState extends State<VehicleDashboard> {
  final user = FirebaseAuth.instance.currentUser;
  bool _isUploading = false;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Driver Dashboard"),
          backgroundColor: Colors.blue, // Theme color for vehicles
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.speed), text: "Status"),
              Tab(icon: Icon(Icons.directions_car), text: "Vehicle"),
              Tab(icon: Icon(Icons.sell), text: "Rates"),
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
            var vehicleData = snapshot.data!.data() as Map<String, dynamic>;

            return TabBarView(
              children: [
                _buildStatusTab(vehicleData),
                _buildVehicleTab(vehicleData),
                _buildRatesTab(vehicleData),
              ],
            );
          },
        ),
      ),
    );
  }

  // --- TAB 1: STATUS & PERFORMANCE ---
  Widget _buildStatusTab(Map<String, dynamic> data) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildStatCard("Total Trips", "42", Icons.map, Colors.blue),
          _buildStatCard("Wallet Balance", "Rs. 12,500", Icons.account_balance_wallet, Colors.green),
          _buildStatCard("Driver Rating", "4.9", Icons.stars, Colors.amber),
        ],
      ),
    );
  }

  // --- TAB 2: VEHICLE & PHOTO MANAGEMENT ---
  Widget _buildVehicleTab(Map<String, dynamic> data) {
    final typeController = TextEditingController(text: data['vehicleType']);
    final phoneController = TextEditingController(text: data['phone']);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Vehicle Photos", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _buildImageGrid(data['images'] ?? []),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: () => _updateVehiclePhotos(),
            icon: const Icon(Icons.add_a_photo),
            label: Text(_isUploading ? "Uploading..." : "Replace Photos"),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
          ),
          const Divider(height: 40),
          const Text("Edit Vehicle Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          TextField(controller: typeController, decoration: const InputDecoration(labelText: "Vehicle Type", border: OutlineInputBorder())),
          const SizedBox(height: 15),
          TextField(controller: phoneController, decoration: const InputDecoration(labelText: "Driver Contact", border: OutlineInputBorder())),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, minimumSize: const Size.fromHeight(50)),
            onPressed: () {
              FirebaseFirestore.instance.collection('users').doc(user!.uid).update({
                'vehicleType': typeController.text,
                'phone': phoneController.text,
              });
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Vehicle Details Updated!")));
            },
            child: const Text("Save Changes", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  // --- TAB 3: RATES MANAGEMENT ---
  Widget _buildRatesTab(Map<String, dynamic> data) {
    final rateController = TextEditingController(text: data['price']?.toString() ?? "0");

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Icon(Icons.monetization_on_outlined, size: 80, color: Colors.blue),
          const Text("Set Rental Price", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Text("(Standard Daily Rate in LKR)", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),
          TextField(
            controller: rateController,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(prefixText: "Rs. ", border: OutlineInputBorder()),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            onPressed: () {
              FirebaseFirestore.instance.collection('users').doc(user!.uid).update({
                'price': double.tryParse(rateController.text) ?? 0,
              });
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Rate Updated!")));
            },
            child: const Text("Update Rate", style: TextStyle(color: Colors.white)),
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
        trailing: Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
          width: 150,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            image: DecorationImage(image: NetworkImage(images[index]), fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }

  Future<void> _updateVehiclePhotos() async {
    final picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage();
    if (images.isEmpty) return;

    setState(() => _isUploading = true);
    List<String> newUrls = [];

    for (var img in images.take(2)) {
      var request = http.MultipartRequest("POST", Uri.parse("https://api.cloudinary.com/v1_1/dvy6h5gw3/image/upload"))
        ..fields['upload_preset'] = "ecdxjtec"
        ..fields['folder'] = 'vehicle_images'
        ..files.add(await http.MultipartFile.fromPath('file', img.path));
      
      var response = await request.send();
      if (response.statusCode == 200) {
        var respData = jsonDecode(await response.stream.bytesToString());
        newUrls.add(respData['secure_url']);
      }
    }

    if (newUrls.isNotEmpty) {
      await FirebaseFirestore.instance.collection('users').doc(user!.uid).update({'images': newUrls});
    }
    setState(() => _isUploading = false);
  }
}