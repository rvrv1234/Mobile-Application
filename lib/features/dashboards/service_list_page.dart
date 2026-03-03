import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Imports for the detail pages
import '../auth/hotel_details_page.dart';
import '../auth/vehicle_details_page.dart';

class ServiceListPage extends StatelessWidget {
  final String role;
  const ServiceListPage({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(role == 'hotel' ? "Available Hotels" : "Available Vehicles"),
        backgroundColor: role == 'hotel' ? Colors.orange : Colors.blue,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .where('role', isEqualTo: role)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No items found."));
          }

          return ListView.builder(
            itemCount: docs.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, index) {
              var data = docs[index].data() as Map<String, dynamic>;
              List<dynamic> imageUrls = data['images'] ?? []; 

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 16),
                child: InkWell(
                  onTap: () {
                    // Conditional Navigation based on role
                    if (role == 'hotel') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => HotelDetailsPage(hotelData: data),
                        ),
                      );
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => VehicleDetailsPage(vehicleData: data),
                        ),
                      );
                    }
                  },
                  child: Column(
                    children: [
                      // Image Display Section
                      if (imageUrls.isNotEmpty)
                        Image.network(
                          imageUrls[0],
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => 
                              const Icon(Icons.broken_image, size: 50),
                        )
                      else
                        Container(
                          height: 200, 
                          color: Colors.grey[200], 
                          child: Icon(
                            role == 'hotel' ? Icons.hotel : Icons.directions_car, 
                            size: 50
                          )
                        ),
                      ListTile(
                        // Use correct labels based on role
                        title: Text(
                          role == 'hotel' 
                              ? (data['hotelName'] ?? 'Unnamed Hotel') 
                              : (data['vehicleType'] ?? 'Unknown Vehicle'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(data['district'] ?? ''),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}