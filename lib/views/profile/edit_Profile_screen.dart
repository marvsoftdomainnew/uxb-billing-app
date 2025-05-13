import 'package:flutter/material.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text('Edit Profile',style: TextStyle(color: Colors.white),),
        leading: const BackButton(color: Colors.white),
        centerTitle: true,
      ),
      body: Center(child: Text('Edit Profile'),),
    );
  }
}
