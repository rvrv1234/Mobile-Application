import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HotelDetailsPage extends StatelessWidget {
  final Map<String, dynamic> hotelData;

  const HotelDetailsPage({super.key, required this.hotelData});

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    List<dynamic> images = hotelData['images'] ?? [];
    // Access the new price field we added
    String price = hotelData['price']?.toString() ?? "N/A";

    return Scaffold(
      appBar: AppBar(
        title: Text(hotelData['hotelName'] ?? 'Hotel Details'),
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Image Gallery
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
                          hotelData['hotelName'] ?? 'Unknown Hotel',
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          "Rs. $price",
                          style: const TextStyle(
                            fontSize: 20, 
                            fontWeight: FontWeight.bold, 
                            color: Colors.orange,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text("per night", style: TextStyle(color: Colors.grey[600])),
                  
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.red),
                      Text(" ${hotelData['district']}", style: const TextStyle(fontSize: 18)),
                    ],
                  ),
                  const Divider(height: 40),
                  
                  // 3. Contact Section
                  const Text("Contact Details", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.phone, color: Colors.green),
                      title: Text(hotelData['phone'] ?? 'No Phone Provided'),
                      subtitle: const Text("Click to call the hotel"),
                      onTap: () => _makePhoneCall(hotelData['phone'] ?? ""),
                    ),
                  ),
                  
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.email, color: Colors.blue),
                      title: Text(hotelData['email'] ?? 'No Email Provided'),
                    ),
                  ),
                  const SizedBox(height: 100), // Space for the bottom bar
                ],
              ),
            ),
          ],
        ),
      ),
      // 4. Floating Booking Bar
      bottomSheet: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2)],
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Starting from", style: TextStyle(color: Colors.grey)),
                Text("Rs. $price", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ],
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () => _makePhoneCall(hotelData['phone'] ?? ""),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
              child: const Text("Book Now", style: TextStyle(color: Colors.white, fontSize: 18)),
            )
          ],
        ),
      ),
    );
  }
}