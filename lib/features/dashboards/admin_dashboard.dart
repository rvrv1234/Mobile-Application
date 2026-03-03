import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'add_place_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  String selectedFilter = 'all'; // all, traveler, hotel, vehicle

  // Function to delete a user from Firestore
  // Note: Deleting from Auth requires Firebase Admin SDK or Cloud Functions,
  // so this removes them from the marketplace list.
  Future<void> _deleteUser(String uid, String name) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete User"),
        content: Text("Are you sure you want to remove $name from the system?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Delete", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm) {
      await FirebaseFirestore.instance.collection('users').doc(uid).delete();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("User removed successfully")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("System Admin"),
        backgroundColor: Colors.redAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          )
        ],
      ),
      body: Column(
        children: [
          // 1. Role Filter Chips
          Padding(
            padding: const EdgeInsets.all(10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['all', 'traveler', 'hotel', 'vehicle'].map((role) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: ChoiceChip(
                      label: Text(role.toUpperCase()),
                      selected: selectedFilter == role,
                      selectedColor: Colors.redAccent,
                      onSelected: (val) => setState(() => selectedFilter = role),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // 2. User List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: selectedFilter == 'all'
                  ? FirebaseFirestore.instance.collection('users').snapshots()
                  : FirebaseFirestore.instance
                      .collection('users')
                      .where('role', isEqualTo: selectedFilter)
                      .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                final users = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    var userData = users[index].data() as Map<String, dynamic>;
                    String uid = users[index].id;
                    String role = userData['role'] ?? 'user';
                    
                    // Display name logic based on role
                    String displayName = userData['hotelName'] ?? 
                                         userData['vehicleType'] ?? 
                                         userData['name'] ?? 
                                         'Unnamed User';

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getRoleColor(role),
                          child: Icon(_getRoleIcon(role), color: Colors.white, size: 20),
                        ),
                        title: Text(displayName),
                        subtitle: Text("${userData['email']}\nRole: $role"),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.message, color: Colors.blue),
                              onPressed: () => _sendNotification(displayName),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteUser(uid, displayName),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context, 
          MaterialPageRoute(builder: (context) => const AddPlaceScreen())
        ),
        label: const Text("Add Place"),
        icon: const Icon(Icons.add_location_alt),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  // UI Helpers
  Color _getRoleColor(String role) {
    if (role == 'hotel') return Colors.orange;
    if (role == 'vehicle') return Colors.blue;
    if (role == 'traveler') return Colors.green;
    return Colors.grey;
  }

  IconData _getRoleIcon(String role) {
    if (role == 'hotel') return Icons.hotel;
    if (role == 'vehicle') return Icons.directions_car;
    if (role == 'traveler') return Icons.person;
    return Icons.help_outline;
  }

  void _sendNotification(String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Simulating notification sent to $name"))
    );
  }
}