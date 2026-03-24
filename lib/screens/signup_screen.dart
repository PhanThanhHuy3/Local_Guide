import 'package:flutter/material.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  // Biến để lưu trạng thái chọn Traveler hoặc Guide
  String _userRole = 'Traveler'; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header màu xanh với Logo
            Container(
              height: 200,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFF00DDAA),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(80),
                  bottomRight: Radius.circular(80),
                ),
              ),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.face, size: 50, color: Color(0xFF00DDAA)),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Sign Up', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),

                  // Lựa chọn vai trò (Traveler / Guide)
                  Row(
                    children: [
                      Radio(
                        value: 'Traveler',
                        groupValue: _userRole,
                        activeColor: const Color(0xFF00DDAA),
                        onChanged: (value) => setState(() => _userRole = value!),
                      ),
                      const Text('Traveler'),
                      const SizedBox(width: 20),
                      Radio(
                        value: 'Guide',
                        groupValue: _userRole,
                        activeColor: const Color(0xFF00DDAA),
                        onChanged: (value) => setState(() => _userRole = value!),
                      ),
                      const Text('Guide'),
                    ],
                  ),

                  const SizedBox(height: 20),
                  // Ô nhập First Name và Last Name trên cùng một hàng
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(label: 'First Name', hint: 'Yoo'),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: _buildTextField(label: 'Last Name', hint: 'Jin'),
                      ),
                    ],
                  ),

                  _buildTextField(label: 'Country', hint: 'Country'),
                  _buildTextField(label: 'Email', hint: 'Type email'),
                  _buildTextField(label: 'Password', hint: 'Type password', isPassword: true),
                  const Text('Password has more than 6 letters', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  _buildTextField(label: 'Confirm Password', hint: '••••••', isPassword: true),

                  const SizedBox(height: 20),
                  const Text.rich(
                    TextSpan(
                      text: 'By Signing Up, you agree to our ',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                      children: [
                        TextSpan(text: 'Terms & Conditions', style: TextStyle(color: Color(0xFF00DDAA))),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                  // Nút SIGN UP
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00DDAA),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: const Text('SIGN UP', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),

                  const SizedBox(height: 20),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Already have an account?"),
                        TextButton(
                          onPressed: () => Navigator.pop(context), // Quay lại màn hình Login
                          child: const Text('Sign In', style: TextStyle(color: Color(0xFF00DDAA), fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Hàm helper để tạo các ô nhập liệu nhanh hơn
  Widget _buildTextField({required String label, required String hint, bool isPassword = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextField(
        obscureText: isPassword,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          border: const UnderlineInputBorder(),
        ),
      ),
    );
  }
}