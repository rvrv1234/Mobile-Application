import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // Ensure this is imported

class PlaceDetailsPage extends StatelessWidget {
  final Map<String, dynamic> placeData;

  const PlaceDetailsPage({super.key, required this.placeData});

  // Function to open Google Maps
  Future<void> _launchMaps(String locationName) async {
    // We encode the name so spaces become %20 for the URL
    final String query = Uri.encodeComponent(locationName);
    final Uri googleMapsUrl = Uri.parse("https://www.google.com/maps/search/?api=1&query=$query");

    try {
      if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      } else {
        // Fallback for browsers or if the app isn't installed
        await launchUrl(googleMapsUrl, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      debugPrint("Could not launch maps: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    List<dynamic> images = placeData['images'] ?? [];
    String placeName = placeData['name'] ?? "Sri Lanka";

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 350.0,
            pinned: true,
            backgroundColor: Colors.blueAccent,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(placeName, style: const TextStyle(shadows: [Shadow(blurRadius: 10, color: Colors.black)])),
              background: images.isNotEmpty
                  ? PageView.builder(
                      itemCount: images.length,
                      itemBuilder: (context, index) {
                        return Image.network(images[index], fit: BoxFit.cover);
                      },
                    )
                  : Container(color: Colors.grey),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.star, color: Colors.amber, size: 20),
                      Text(" 4.9 (Featured Destination)", style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text("Description", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(
                    placeData['description'] ?? "No description available.",
                    style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.black87),
                  ),
                  const SizedBox(height: 40),
                  
                  // UPDATED BUTTON LOGIC
                  ElevatedButton.icon(
                    onPressed: () => _launchMaps(placeName), // Calls the map function
                    icon: const Icon(Icons.map),
                    label: const Text("View on Google Maps"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}