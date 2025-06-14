import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gre_word_list_app/themecolor.dart';
import 'package:gre_word_list_app/signup_page.dart';
import 'package:gre_word_list_app/main.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _checkExistingSession();
  }

  // Check if user is already logged in
  void _checkExistingSession() async {
    if (AuthService.isLoggedIn()) {
      final user = await AuthService.getCurrentUser();
      if (user != null) {
        // Existing users go directly to main app
        _navigateToHome();
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Themecolor.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Themecolor.primaryColorPurple,
            size: 24.sp,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 28.w),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 50.h),
                
                // Header
                Text(
                  'Welcome Back',
                  style: GoogleFonts.poppins(
                    fontSize: 36.sp,
                    fontWeight: FontWeight.bold,
                    color: Themecolor.primaryColorPurple,
                  ),
                ),
                
                SizedBox(height: 10.h),
                
                Text(
                  'Sign in to continue your GRE preparation',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    color: Themecolor.greyText,
                  ),
                ),
                
                SizedBox(height: 60.h),
                
                // Email Field
                _buildInputField(
                  controller: _emailController,
                  label: 'Email Address',
                  hint: 'Enter your email address',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),
                
                SizedBox(height: 25.h),
                
                // Password Field
                _buildInputField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'Enter your password',
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  isPasswordVisible: _isPasswordVisible,
                  onPasswordToggle: () {
                    setState(() {
                      _isPasswordVisible = !_isPasswordVisible;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    return null;
                  },
                ),
                
                SizedBox(height: 20.h),
                
                // Remember Me & Forgot Password
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 28.w,
                          height: 28.h,
                          child: Checkbox(
                            value: _rememberMe,
                            onChanged: (value) {
                              setState(() {
                                _rememberMe = value ?? false;
                              });
                            },
                            activeColor: Themecolor.primaryColorPurple,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          'Remember me',
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            color: Themecolor.greyText,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () {
                        _showForgotPasswordDialog();
                      },
                      child: Text(
                        'Forgot Password?',
                        style: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          color: Themecolor.primaryColorPurple,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                
                SizedBox(height: 36.h),
                
                // Sign In Button
                SizedBox(
                  width: double.infinity,
                  height: 60.h,
                  child: ElevatedButton(
                    onPressed: !_isLoading ? _handleSignIn : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Themecolor.primaryColorPurple,
                      foregroundColor: Themecolor.white,
                      elevation: 0,
                      disabledBackgroundColor: Themecolor.borderColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    child: _isLoading
                        ? SizedBox(
                            width: 24.w,
                            height: 24.h,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.w,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Themecolor.white,
                              ),
                            ),
                          )
                        : Text(
                            'Sign In',
                            style: GoogleFonts.poppins(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                
                SizedBox(height: 24.h),
                
                // Divider with "OR"
                Row(
                  children: [
                    Expanded(child: Divider(color: Themecolor.borderColor)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Text(
                        'OR',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          color: Themecolor.greyText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(child: Divider(color: Themecolor.borderColor)),
                  ],
                ),
                
                SizedBox(height: 24.h),
                
                // Demo Login Button
                _buildDemoButton(),
                
                SizedBox(height: 40.h),
                
                // Sign Up Link
                Center(
                  child: RichText(
                    text: TextSpan(
                      style: GoogleFonts.poppins(
                        fontSize: 16.sp,
                        color: Themecolor.greyText,
                      ),
                      children: [
                        TextSpan(text: 'Don\'t have an account? '),
                        WidgetSpan(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SignUpPage(),
                                ),
                              );
                            },
                            child: Text(
                              'Sign Up',
                              style: GoogleFonts.poppins(
                                fontSize: 16.sp,
                                color: Themecolor.primaryColorPurple,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                SizedBox(height: 24.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData prefixIcon,
    bool isPassword = false,
    bool isPasswordVisible = false,
    VoidCallback? onPasswordToggle,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: Themecolor.primaryColorPurple,
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: controller,
          obscureText: isPassword && !isPasswordVisible,
          keyboardType: keyboardType,
          validator: validator,
          style: GoogleFonts.poppins(
            fontSize: 16.sp,
            color: Colors.black87,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: Themecolor.greyText,
            ),
            prefixIcon: Icon(
              prefixIcon,
              color: Themecolor.greyText,
              size: 24.sp,
            ),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      isPasswordVisible
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: Themecolor.greyText,
                      size: 24.sp,
                    ),
                    onPressed: onPasswordToggle,
                  )
                : null,
            filled: true,
            fillColor: Color(0xffF8F9FA),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: Themecolor.borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: Themecolor.borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: Themecolor.primaryColorPurple,
                width: 2.w,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: Themecolor.red),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 16.h,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDemoButton() {
    return SizedBox(
      width: double.infinity,
      height: 56.h,
      child: OutlinedButton.icon(
        onPressed: _handleDemoLogin,
        icon: Icon(
          Icons.account_circle,
          size: 24.sp,
          color: Themecolor.orange,
        ),
        label: Text(
          'Try Demo Account',
          style: GoogleFonts.poppins(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: Themecolor.orange,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Themecolor.orange),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      ),
    );
  }

  void _showForgotPasswordDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final emailController = TextEditingController();
        bool isLoading = false;
        
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              title: Text(
                'Reset Password',
                style: GoogleFonts.poppins(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: Themecolor.primaryColorPurple,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Enter your email address to reset your password.',
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      color: Themecolor.greyText,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Email Address',
                      labelStyle: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        color: Themecolor.greyText,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        borderSide: BorderSide(
                          color: Themecolor.primaryColorPurple,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isLoading ? null : () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.poppins(
                      color: Themecolor.greyText,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: isLoading ? null : () async {
                    final email = emailController.text.trim();
                    if (email.isEmpty) {
                      _showMessage('Please enter your email address', isError: true);
                      return;
                    }

                    setDialogState(() {
                      isLoading = true;
                    });

                    final result = await AuthService.resetPassword(email: email);
                    
                    setDialogState(() {
                      isLoading = false;
                    });

                    Navigator.pop(context);
                    
                    if (result.success) {
                      _showMessage(result.message ?? 'Password reset successful');
                    } else {
                      _showMessage(result.error ?? 'Password reset failed', isError: true);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Themecolor.primaryColorPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: isLoading
                      ? SizedBox(
                          width: 20.w,
                          height: 20.h,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.w,
                            valueColor: AlwaysStoppedAnimation<Color>(Themecolor.white),
                          ),
                        )
                      : Text(
                          'Reset',
                          style: GoogleFonts.poppins(
                            color: Themecolor.white,
                          ),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _handleSignIn() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final result = await AuthService.login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

        if (result.success) {
          _showMessage('Login successful! Welcome back.');
          // Existing users go directly to main app (no onboarding)
          _navigateToHome();
        } else {
          _showMessage(result.error ?? 'Login failed', isError: true);
        }
      } catch (e) {
        _showMessage('An unexpected error occurred', isError: true);
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _handleDemoLogin() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Try to login with demo account, create if doesn't exist
      var result = await AuthService.login(
        email: 'demo@grewordmaster.com',
        password: 'demo123',
      );

      if (!result.success) {
        // Create demo account if it doesn't exist
        result = await AuthService.register(
          name: 'Demo User',
          email: 'demo@grewordmaster.com',
          password: 'demo123',
        );
      }

      if (result.success) {
        _showMessage('Demo login successful!');
        // Demo login always goes to main app (existing user behavior)
        _navigateToHome();
      } else {
        _showMessage('Demo login failed', isError: true);
      }
    } catch (e) {
      _showMessage('Demo login failed', isError: true);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _navigateToHome() {
    final db = WordDatabase.instance;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => MainHomePage(db: db),
      ),
      (route) => false,
    );
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Themecolor.red : Themecolor.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
      ),
    );
  }
}