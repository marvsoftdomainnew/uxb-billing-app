import 'package:billing_app/constants/app_colors.dart';
import 'package:billing_app/roots/routes.dart';
import 'package:billing_app/widgets/custom_appBar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../constants/api_constants.dart';
import '../../viewmodels/get_profile_controllar.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final GetProfileControllar _profileControllar = Get.put(GetProfileControllar());

  @override
  void initState() {
    super.initState();
    _profileControllar.getProfileData();
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (_profileControllar.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = _profileControllar.userProfile.value;
        if (data == null) {
          return const Center(child: Text("Failed to load profile."));
        }

        return Column(
          children: [
            Stack(
              children: [
                Container(
                  height: 240,
                  child: Stack(
                  children: [
                    // Cover Image
                    Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        image: _profileControllar.userProfile.value?.image != null
                            ? DecorationImage(
                          image: CachedNetworkImageProvider(
                            "${ApiConstants.ImageBaseUrl}/${_profileControllar.userProfile.value!.image}",
                          ),
                          fit: BoxFit.cover,
                        )
                            : null,
                        color: AppColors.lighterGrey,
                      ),
                      child: _profileControllar.userProfile.value?.image == null
                          ? const Center(child: Icon(Icons.image, size: 80, color: Colors.white))
                          : null,
                    ),
                  ],
                ),),
                // Back button
                Positioned(
                  top: 50,
                  left: 16,
                  child: CircleAvatar(
                    backgroundColor: AppColors.black.withOpacity(0.5),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
                // Edit button
                Positioned(
                  top: 50,
                  right: 16,
                  child: CircleAvatar(
                    backgroundColor: AppColors.black.withOpacity(0.5),
                    child: IconButton(
                      icon: const Icon(Icons.edit, color: Colors.white),
                      onPressed: () {
                        final profile = _profileControllar.userProfile.value;
                        if (profile != null) {
                          Get.to(() => EditProfileScreen(profileData: profile))
                              ?.then((_) {
                            _profileControllar.getProfileData();
                          });
                        }
                      },
                    )
                  ),
                ),
                // Logo - overlapping
                Positioned(
                  bottom: 0, // changed from -40 to 0
                  left: 0,
                  right: 0,
                  child: Center(
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: 46,
                        backgroundColor: AppColors.lighterGrey,
                        backgroundImage: _profileControllar.userProfile.value?.logo != null
                            ? CachedNetworkImageProvider(
                            "${ApiConstants.ImageBaseUrl}/${_profileControllar.userProfile.value!.logo}")
                            : null,
                        child: _profileControllar.userProfile.value?.logo == null
                            ? const Icon(Icons.person, size: 40, color: Colors.white)
                            : null,
                      ),
                    ),
                  ),
                ),

              ],
            ),

            const SizedBox(height: 30),

            Expanded(
              child: SingleChildScrollView(
                child:
                Column(
                  children: [
                    _buildInfoRowPair(
                      icon1: Icons.business,
                      label1: 'Business Name',
                      value1: data.businessName,
                      icon2: Icons.person,
                      label2: 'Name',
                      value2: data.name,
                    ),
                    _buildInfoRowPair(
                      icon1: Icons.phone,
                      label1: 'Phone',
                      value1: data.mobile,
                      icon2: Icons.email,
                      label2: 'Email',
                      value2: data.email,
                    ),
                    _buildInfoRowPair(
                      icon1: Icons.location_city,
                      label1: 'City',
                      value1: data.city,
                      icon2: Icons.pin_drop,
                      label2: 'Pincode',
                      value2: data.pincode,
                    ),
                    _buildInfoRow(
                      icon: Icons.badge,
                      label: 'GST',
                      value: data.gst,
                    ),
                    _buildInfoRow(
                      icon: Icons.home,
                      label: 'Address',
                      value: data.address,
                    ),
                  ],
                ),

              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildInfoRowPair({
    required IconData icon1,
    required String label1,
    required String value1,
    required IconData icon2,
    required String label2,
    required String value2,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // First Column
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.lightPrimary.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon1, color: AppColors.primary, size: 16),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label1, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                      const SizedBox(height: 4),
                      Text(value1, style: const TextStyle(fontSize: 16, color: Colors.black)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12), // spacing between columns

          // Second Column
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.lightPrimary.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon2, color: AppColors.primary, size: 16),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label2, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                      const SizedBox(height: 4),
                      Text(value2, style: const TextStyle(fontSize: 16, color: Colors.black)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildInfoRow({required IconData icon, required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0,horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.lightPrimary.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 16),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(fontSize: 18, color: Colors.black),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

}
