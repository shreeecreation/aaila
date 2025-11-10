import 'package:aaila/config/app_colors.dart';
import 'package:aaila/core/widgets/custom_button.dart';
import 'package:aaila/features/auth/view/otp_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PhoneLoginScreen extends StatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final FocusNode _phoneFocusNode = FocusNode();
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  bool get _isPhoneValid {
    final phone = _phoneController.text.trim();
    // Nepal mobile numbers are typically 10 digits starting with 98
    return phone.length == 10 && phone.startsWith('98');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: CupertinoNavigationBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        border: null,
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: Icon(
            CupertinoIcons.back,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        middle: Text(
          'Phone Login',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              100.verticalSpace,

              // Title
              Text(
                'Enter your phone number',
                style:
                    Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontSize: 27.sp,
                      fontWeight: FontWeight.w700,
                    ) ??
                    TextStyle(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),

              12.verticalSpace,

              Text(
                'We \'ll send you a verification code to confirm your number',
                style:
                    Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w400,
                    ) ??
                    TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w400,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),

              40.verticalSpace,

              // Phone Input
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _phoneFocusNode.hasFocus
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(
                            context,
                          ).colorScheme.outline.withOpacity(0.3),
                    width: _phoneFocusNode.hasFocus ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    // Nepal Country Code (Fixed)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 16.h,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          right: BorderSide(
                            color: Theme.of(
                              context,
                            ).colorScheme.outline.withOpacity(0.3),
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('🇳🇵', style: TextStyle(fontSize: 20.sp)),
                          8.horizontalSpace,
                          Text(
                            '+977',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    ),

                    // Phone Number Input
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        focusNode: _phoneFocusNode,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        decoration: InputDecoration(
                          hintText: '9812345678',
                          hintStyle: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant.withOpacity(0.6),
                              ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 16.h,
                          ),
                        ),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        onChanged: (value) {
                          setState(() {});
                        },
                      ),
                    ),
                  ],
                ),
              ),

              24.verticalSpace,

              // Helper Text
              Text(
                'Enter your 10-digit mobile number ',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 12.sp,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),

              const Spacer(),

              // Continue Button
              CustomButton(
                label: _isLoading ? "Sending..." : "Continue",
                height: 50,
                fullWidth: true,
                isDisabled: !_isPhoneValid || _isLoading,
                labelStyle: TextStyle(
                  color: AppColors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
                onPressed: _handlePhoneLogin,
                disabledColor: AppColors.darkGrey,
              ),

              24.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }

  void _handlePhoneLogin() async {
    if (!_isPhoneValid) return;

    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    final fullPhoneNumber = '+977${_phoneController.text.trim()}';

    // Navigate to OTP verification screen
    // Navigator.pushNamed(context, '/otp-verification', arguments: fullPhoneNumber);
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (context) =>
            OtpVerificationScreen(phoneNumber: fullPhoneNumber),
      ),
    );
  }
}
