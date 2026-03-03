import 'package:flutter/material.dart';
import 'hotel_signup.dart';
// 1. Updated import to point to the new file
import 'vehicle_reg_new.dart'; 

class ProviderSelection extends StatelessWidget {
  const ProviderSelection({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent, 
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context); 
          },
        ),
      ),
      body: Row( 
        children: [
          // LEFT SIDE: Vehicles
          Expanded(
            child: Container(
              color: Colors.blue.shade50,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.directions_car, size: 100, color: Colors.blue),
                  const Text("Vehicle Owner", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    // 2. Updated Navigation to use the new class name
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) =>  VehicleRegNew()),
                      );
                    },
                    child: const Text("Join as Driver"),
                  )
                ],
              ),
            ),
          ),
          // RIGHT SIDE: Hotels
          Expanded(
            child: Container(
              color: Colors.orange.shade50,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.hotel, size: 100, color: Colors.orange),
                  const Text("Hotel Owner", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context, 
                        MaterialPageRoute(builder: (context) => const HotelSignUp())
                      );
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                    child: const Text("Join as Hotel", style: TextStyle(color: Colors.white)),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}