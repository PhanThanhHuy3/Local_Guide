import 'package:flutter/material.dart';
import '../services/firestore_api_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _api = FirestoreApiService();
  String _userRole = 'Traveler';
  bool _isLoading = false;
  bool _otpMode = false;
  String? _registrationId;

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _countryController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _countryController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final country = _countryController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (firstName.isEmpty ||
        lastName.isEmpty ||
        country.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      _showMessage('Vui lòng nhập đầy đủ thông tin.');
      return;
    }

    if (password.length < 6) {
      _showMessage('Mật khẩu phải có ít nhất 6 ký tự.');
      return;
    }

    if (password != confirmPassword) {
      _showMessage('Mật khẩu xác nhận không khớp.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final requestId = await _api.createRegistrationRequest(
        firstName: firstName,
        lastName: lastName,
        country: country,
        email: email,
        password: password,
        role: _userRole,
      );
      if (!mounted) return;
      setState(() {
        _otpMode = true;
        _registrationId = requestId;
      });
      _showMessage('Đã tạo yêu cầu đăng ký. Vui lòng nhập OTP để xác minh.');
    } catch (e) {
      _showMessage('Đăng ký thất bại: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _verifyOtpAndCompleteSignup() async {
    final requestId = _registrationId;
    final otp = _otpController.text.trim();

    if (requestId == null || requestId.isEmpty) {
      _showMessage('Không tìm thấy yêu cầu đăng ký.');
      return;
    }
    if (otp.length != 6) {
      _showMessage('OTP phải gồm 6 số.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final verified = await _api.verifyRegistrationOtp(
        registrationId: requestId,
        otpCode: otp,
      );
      if (!verified) {
        _showMessage('OTP không đúng.');
        return;
      }

      await _api.approveRegistration(requestId);
      if (!mounted) return;
      _showMessage('Đăng ký thành công. Bạn có thể đăng nhập.');
      Navigator.pop(context);
    } catch (e) {
      _showMessage('Xác minh OTP thất bại: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resendOtp() async {
    final requestId = _registrationId;
    if (requestId == null || requestId.isEmpty) {
      _showMessage('Không tìm thấy yêu cầu đăng ký.');
      return;
    }
    setState(() => _isLoading = true);
    try {
      await _api.resendRegistrationOtp(requestId);
      _showMessage('Đã gửi lại OTP.');
    } catch (e) {
      _showMessage('Gửi lại OTP thất bại: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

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

                  if (!_otpMode) ...[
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
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _firstNameController,
                            label: 'First Name',
                            hint: 'Yoo',
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: _buildTextField(
                            controller: _lastNameController,
                            label: 'Last Name',
                            hint: 'Jin',
                          ),
                        ),
                      ],
                    ),
                    _buildTextField(
                      controller: _countryController,
                      label: 'Country',
                      hint: 'Country',
                    ),
                    _buildTextField(
                      controller: _emailController,
                      label: 'Email',
                      hint: 'Type email',
                    ),
                    _buildTextField(
                      controller: _passwordController,
                      label: 'Password',
                      hint: 'Type password',
                      isPassword: true,
                    ),
                    const Text(
                      'Password has more than 6 letters',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    _buildTextField(
                      controller: _confirmPasswordController,
                      label: 'Confirm Password',
                      hint: '••••••',
                      isPassword: true,
                    ),
                    const SizedBox(height: 20),
                    const Text.rich(
                      TextSpan(
                        text: 'By Signing Up, you agree to our ',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                        children: [
                          TextSpan(
                            text: 'Terms & Conditions',
                            style: TextStyle(color: Color(0xFF00DDAA)),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    const Text(
                      'Xác minh OTP',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Mã OTP đã được tạo cho ${_emailController.text.trim()}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    _buildTextField(
                      controller: _otpController,
                      label: 'OTP Code',
                      hint: '6 digits',
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _isLoading ? null : _resendOtp,
                        child: const Text('Gửi lại OTP'),
                      ),
                    ),
                  ],

                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _isLoading
                          ? null
                          : (_otpMode ? _verifyOtpAndCompleteSignup : _handleSignUp),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00DDAA),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              _otpMode ? 'VERIFY OTP' : 'SIGN UP',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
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
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool isPassword = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextField(
        controller: controller,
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