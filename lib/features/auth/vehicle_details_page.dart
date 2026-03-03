import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class VehicleDetailsPage extends StatelessWidget {
  final Map<String, dynamic> vehicleData;

  const VehicleDetailsPage({super.key, required this.vehicleData});

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    List<dynamic> images = vehicleData['images'] ?? [];
    // Access the price field set in the Vehicle Dashboard
    String price = vehicleData['price']?.toString() ?? "N/A";

    return Scaffold(
      appBar: AppBar(
        title: Text(vehicleData['vehicleType'] ?? 'Vehicle Details'),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Image Gallery (Swipeable)
            if (images.isNotEmpty)
              SizedBox(
                height: 300,
                child: PageView.builder(
                  itemCount: images.length,
                  itemBuilder: (context, index) {
                    return Image.network(
                      images[index],
                      fit: BoxFit.cover,
                      width: double.infinity,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.broken_image, size: 100),
                    );
                  },
                ),
              ),
            
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 2. Name and Price Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          vehicleData['vehicleType'] ?? 'Unknown Vehicle',
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          "Rs. $price",
                          style: const TextStyle(
                            fontSize: 20, 
                            fontWeight: FontWeight.bold, 
                            color: Colors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text("standard daily rate", style: TextStyle(color: Colors.grey[600])),
                  
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.red),
                      Text(" Operating in: ${vehicleData['district']}", style: const TextStyle(fontSize: 18)),
                    ],
                  ),
                  const Divider(height: 40),
                  
                  // 3. Contact Section
                  const Text("Driver Contact", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.phone, color: Colors.green),
                      title: Text(vehicleData['phone'] ?? 'No Phone Provided'),
                      subtitle: const Text("Click to call the driver"),
                      onTap: () => _makePhoneCall(vehicleData['phone'] ?? ""),
                    ),
                  ),
                  
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.email, color: Colors.blue),
                      title: Text(vehicleData['email'] ?? 'No Email Provided'),
                    ),
                  ),
                  const SizedBox(height: 100), // Space for bottom bar
                ],
              ),
            ),
          ],
        ),
      ),
      // 4. Sticky Bottom Booking Bar
      bottomSheet: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2)],
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Price per day", style: TextStyle(color: Colors.grey)),
                Text("Rs. $price", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ],
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () => _makePhoneCall(vehicleData['phone'] ?? ""),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
              child: const Text("Book Ride", style: TextStyle(color: Colors.white, fontSize: 18)),
            )
          ],
        ),
      ),
    );
  }
}