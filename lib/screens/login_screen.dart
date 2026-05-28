import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'signup_screen.dart';
import 'forgot_password_screen.dart';
import 'explore_screen.dart';
import '../services/firestore_api_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // 1. Tạo các controller để lấy giá trị từ TextField
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _api = FirestoreApiService();

  bool _isButtonEnabled = false;
  bool _isLoading = false;
  bool _rememberMe = false;

  static const _rememberMeKey = 'remember_me';
  static const _savedEmailKey = 'saved_email';
  static const _savedPasswordKey = 'saved_password';
  static const _currentUserIdKey = 'current_user_id';
  static const _currentUserEmailKey = 'current_user_email';

  @override
  void initState() {
    super.initState();
    // 2. Lắng nghe sự thay đổi của các ô nhập liệu
    _emailController.addListener(_updateButtonState);
    _passwordController.addListener(_updateButtonState);
    _loadSavedCredentials();
  }

  void _updateButtonState() {
    // 3. Nút bấm chỉ bật khi cả 2 ô đều không trống
    setState(() {
      _isButtonEnabled = _emailController.text.isNotEmpty && 
                         _passwordController.text.isNotEmpty;
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final remember = prefs.getBool(_rememberMeKey) ?? false;

    if (!mounted) return;
    if (!remember) return;

    _emailController.text = prefs.getString(_savedEmailKey) ?? '';
    _passwordController.text = prefs.getString(_savedPasswordKey) ?? '';
    setState(() {
      _rememberMe = true;
    });
  }

  Future<void> _saveOrClearCredentials({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_rememberMeKey, _rememberMe);

    if (_rememberMe) {
      await prefs.setString(_savedEmailKey, email);
      await prefs.setString(_savedPasswordKey, password);
      return;
    }

    await prefs.remove(_savedEmailKey);
    await prefs.remove(_savedPasswordKey);
  }

  Future<void> _handleSignIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Vui lòng nhập email và mật khẩu.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = await _api.loginUser(email: email, password: password);
      if (user == null) {
        _showMessage('Sai email hoặc mật khẩu.');
        return;
      }

      await _saveOrClearCredentials(email: email, password: password);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentUserIdKey, user['id']?.toString() ?? '');
      await prefs.setString(_currentUserEmailKey, user['email']?.toString() ?? '');

      if (!mounted) return;
      _showMessage('Xin chào ${user['fullName'] ?? user['email']}');
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const ExploreScreen(),
        ),
        (route) => false,
      );
    } catch (e) {
      _showMessage('Đăng nhập thất bại: $e');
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
            Container(
              height: 250,
              decoration: const BoxDecoration(
                color: Color(0xFF00DDAA),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(80),
                  bottomRight: Radius.circular(80),
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 50,
                    right: 20,
                    child: Icon(
                      Icons.airplanemode_active,
                      color: Colors.white.withOpacity(0.2),
                      size: 100,
                    ),
                  ),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.face,
                        size: 60,
                        color: Color(0xFF00DDAA),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sign In',
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Welcome back, Yoo Jin',
                    style: TextStyle(color: Color(0xFF00DDAA), fontSize: 18),
                  ),
                  const SizedBox(height: 40),
                  
                  // 4. Gán controller cho Email
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: UnderlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // 5. Gán controller cho Password
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      border: UnderlineInputBorder(),
                    ),
                  ),
                  Row(
                    children: [
                      Checkbox(
                        value: _rememberMe,
                        activeColor: const Color(0xFF00DDAA),
                        onChanged: (value) {
                          setState(() {
                            _rememberMe = value ?? false;
                          });
                        },
                      ),
                      const Text('Nhớ tài khoản và mật khẩu'),
                    ],
                  ),
                  
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ForgotPasswordScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        'Forgot Password',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      // 6. Nếu _isButtonEnabled là false, onPressed nhận giá trị null (nút sẽ bị disable)
                      onPressed: (_isButtonEnabled && !_isLoading)
                          ? _handleSignIn
                          : null,
                      style: ElevatedButton.styleFrom(
                        // 7. Màu nút sẽ tự động mờ đi khi bị disable
                        backgroundColor: const Color(0xFF00DDAA),
                        disabledBackgroundColor: const Color(0xFF00DDAA).withOpacity(0.3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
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
                          : const Text(
                              'SIGN IN',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Center(
                    child: Text(
                      'or sign in with',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _socialButton(Icons.facebook, Colors.blue),
                      const SizedBox(width: 15),
                      _socialButton(Icons.chat, Colors.yellow[700]!),
                      const SizedBox(width: 15),
                      _socialButton(Icons.phone_android, Colors.green),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Don't have an account?"),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SignupScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            'Sign Up',
                            style: TextStyle(
                              color: Color(0xFF00DDAA),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _socialButton(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Icon(icon, color: color, size: 30),
    );
  }
}