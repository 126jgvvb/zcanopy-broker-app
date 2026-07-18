import 'package:flutter/material.dart';

class ProfilePageEdit extends StatefulWidget {
  const ProfilePageEdit({super.key});

  @override
  State<ProfilePageEdit> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePageEdit> {
  String gender = "Male";
  String accountType = "Customer";
  String country = "United States";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          leading: const BackButton(color: Colors.black),
          title: const Text("Profile", style: TextStyle(color: Colors.white)),
          centerTitle: true,
          backgroundColor: Color.fromARGB(255, 169, 97, 14),
          elevation: 0,
        ),
        body: Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/background.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
       //       color: Colors.white.withOpacity(0.85),
                   decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/background.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Profile image
                    Center(
                      child: Stack(
                        children: [
                          const CircleAvatar(
                            radius: 50,
                            backgroundImage: AssetImage("assets/profile.png"),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color.fromARGB(255, 169, 97, 14),
                              ),
                              child: const Icon(Icons.edit,
                                  color: Colors.white, size: 18),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Full Name
                    _buildTextField("Full Name", "Andrew Ainsley"),
                    const SizedBox(height: 12),

                    // First Name
                    _buildTextField("First Name", "Andrew"),
                    const SizedBox(height: 12),

                    // Date of Birth
                    _buildTextField("Date of Birth", "12/27/1995",
                        icon: Icons.calendar_today),
                    const SizedBox(height: 12),

                    // Account Created Date
                    _buildTextField("Account Created", "01/15/2020",
                        icon: Icons.date_range),
                    const SizedBox(height: 12),

                    // Gender Dropdown
                    _buildDropdown("Gender", ["Male", "Female"], gender, (val) {
                      setState(() => gender = val!);
                    }),
                    const SizedBox(height: 12),

                    // Account Type Dropdown
                    _buildDropdown("Account Type",
                        ["Property Holder", "Customer"], accountType, (val) {
                      setState(() => accountType = val!);
                    }),
                    const SizedBox(height: 12),

                    // Email
                    _buildTextField("Email", "andrew_ainsley@yourdomain.com",
                        icon: Icons.email),
                    const SizedBox(height: 12),

                    // Phone
                    _buildTextField("Phone", "+1 111 467 378 399",
                        icon: Icons.phone),
                    const SizedBox(height: 12),

                    // NIN Number
                    _buildTextField("NIN Number", "CF12345678"),
                    const SizedBox(height: 12),

                    // Country
                    _buildDropdown("Country",
                        ["United States", "Uganda", "Kenya"], country, (val) {
                      setState(() => country = val!);
                    }),
                    const SizedBox(height: 30),

                    // Update button
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color.fromARGB(255, 169, 97, 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "Update",
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )));
  }

  Widget _buildTextField(String label, String hint, {IconData? icon}) {
    return TextFormField(
      decoration: InputDecoration(
        contentPadding: EdgeInsets.all(10),
        labelText: label,
        hintText: hint,
        suffixIcon: icon != null ? Icon(icon) : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey.shade100,
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items, String value,
      ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      items:
          items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        contentPadding: EdgeInsets.all(10),
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey.shade100,
      ),
    );
  }
}
