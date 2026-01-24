import 'package:aaila/config/app_colors.dart';
import 'package:aaila/core/widgets/custom_button.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';

import '../controller/auth_controller.dart';
import 'phone_login_screen.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CupertinoPageScaffold(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_outline, color: AppColors.white, size: 100),
                20.verticalSpace,
                Text(
                  'Log in to existing account',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                20.verticalSpace,
                CustomButton(
                  labelStyle: TextStyle(
                    color: AppColors.white,
                    fontSize: 16.sp,
                  ),
                  label: "Login",
                  height: 40,
                  onPressed: () {
                    showCupertinoModalBottomSheet(
                      enableDrag: true,
                      expand: false,
                      context: context,
                      backgroundColor: Colors.transparent,
                      builder: (context) => LoginBottomSheet(),
                    );
                  },
                  isDisabled: false,
                  fullWidth: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LoginBottomSheet extends ConsumerWidget {
  const LoginBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Scaffold(
          body: Padding(
            padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 24.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                24.verticalSpace,

                // Title
                Text(
                  'Welcome back',
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                8.verticalSpace,

                Text(
                  'Choose your preferred login method',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),

                32.verticalSpace,

                // Phone Login Button
                CustomButton(
                  label: "Continue with Phone",
                  height: 50,
                  fullWidth: true,
                  isDisabled: false,
                  labelStyle: TextStyle(
                    color: AppColors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    // Navigate to phone login screen
                    _handlePhoneLogin(context);
                  },
                ),

                16.verticalSpace,

                // Divider with "OR"
                Row(
                  children: [
                    Expanded(
                      child: Divider(color: Colors.grey[300], thickness: 1),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Text(
                        'OR',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[500],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(color: Colors.grey[300], thickness: 1),
                    ),
                  ],
                ),

                16.verticalSpace,

                // Google Login Button
                Container(
                  width: double.infinity,
                  height: 50.h,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      _handleGoogleLogin(context, ref);
                      Navigator.pop(context);
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Google Icon (you can replace with actual Google logo)
                        Container(
                          width: 20.w,
                          height: 20.h,
                          decoration: const BoxDecoration(
                            image: DecorationImage(
                              image: NetworkImage(
                                'https://developers.google.com/identity/images/g-logo.png',
                              ),
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        12.horizontalSpace,
                        Text(
                          'Continue with Google',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                24.verticalSpace,

                // Terms and Privacy
                Text(
                  'By continuing, you agree to our Terms of Service\nand Privacy Policy',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey[500],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handlePhoneLogin(BuildContext context) {
    Navigator.push(
      context,
      CupertinoPageRoute(builder: (context) => const PhoneLoginScreen()),
    );
  }

  void _handleGoogleLogin(BuildContext context, WidgetRef ref) async {
    final userCred = await ref.read(authServiceProvider).signInWithGoogle();
      //  ref.read(authServiceProvider).saveUserToFirestore(FirebaseAuth.instance.currentUser!);

    if (userCred != null) {
       await ref.read(authServiceProvider).saveUserToFirestore(FirebaseAuth.instance.currentUser!);

      // Navigator.pop(context)
    } else {
      print("❌ Google login failed");
       await ref.read(authServiceProvider).saveUserToFirestore(FirebaseAuth.instance.currentUser!);
      
    }
  }
}
