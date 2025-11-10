import 'package:aaila/config/app_colors.dart';
import 'package:aaila/core/widgets/custom_button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import 'dart:async';

class OtpVerificationScreen extends StatefulWidget {
  final String phoneNumber;

  const OtpVerificationScreen({super.key, required this.phoneNumber});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final TextEditingController _pinController = TextEditingController();
  final FocusNode _pinFocusNode = FocusNode();

  bool _isLoading = false;
  bool _isResending = false;
  int _resendTimer = 30;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
    // Auto focus pin input
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pinFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _pinController.dispose();
    _pinFocusNode.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    _resendTimer = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendTimer > 0) {
        setState(() {
          _resendTimer--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  String get _otpCode {
    return _pinController.text;
  }

  bool get _isOtpComplete {
    return _pinController.text.length == 6;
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
          'Verify Phone',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              32.verticalSpace,

              // Verification Icon
              Container(
                width: 80.w,
                height: 80.w,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  CupertinoIcons.chat_bubble_text,
                  size: 40.sp,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),

              24.verticalSpace,

              // Title
              Text(
                'Enter verification code',
                style:
                    Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.w700,
                    ) ??
                    TextStyle(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                textAlign: TextAlign.center,
              ),

              12.verticalSpace,

              // Phone number display
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w400,
                  ),
                  children: [
                    TextSpan(
                      text: 'We sent a 6-digit code to\n',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    TextSpan(
                      text: widget.phoneNumber,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              40.verticalSpace,

              // OTP Input using Pinput
              Pinput(
                controller: _pinController,
                focusNode: _pinFocusNode,
                length: 6,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.center,
                defaultPinTheme: PinTheme(
                  width: 50.w,
                  height: 56.h,
                  textStyle: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontSize: 24.sp, fontWeight: FontWeight.w600),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(
                        context,
                      ).colorScheme.outline.withOpacity(0.3),
                    ),
                  ),
                ),
                focusedPinTheme: PinTheme(
                  width: 50.w,
                  height: 56.h,
                  textStyle: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontSize: 24.sp, fontWeight: FontWeight.w600),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    ),
                  ),
                ),
                submittedPinTheme: PinTheme(
                  width: 50.w,
                  height: 56.h,
                  textStyle: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontSize: 24.sp, fontWeight: FontWeight.w600),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withOpacity(0.5),
                    ),
                  ),
                ),
                errorPinTheme: PinTheme(
                  width: 50.w,
                  height: 56.h,
                  textStyle: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontSize: 24.sp, fontWeight: FontWeight.w600),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.error,
                      width: 2,
                    ),
                  ),
                ),
                onChanged: (value) {
                  setState(() {});
                },
                onCompleted: (pin) {
                  // Auto verify when all digits are entered
                  _verifyOtp();
                },
              ),

              32.verticalSpace,

              // Resend Code Section
              if (_resendTimer > 0)
                Text(
                  'Resend code in ${_resendTimer}s',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                )
              else
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: _isResending ? null : _resendOtp,
                  child: Text(
                    _isResending ? 'Resending...' : 'Resend code',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

              const Spacer(),

              // Verify Button
              CustomButton(
                label: _isLoading ? "Verifying..." : "Verify",
                height: 50,
                fullWidth: true,
                isDisabled: !_isOtpComplete || _isLoading,
                labelStyle: TextStyle(
                  color: AppColors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
                onPressed: _verifyOtp,
              ),

              16.verticalSpace,

              // Wrong number link
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Wrong number? Change',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              24.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }

  void _resendOtp() async {
    setState(() {
      _isResending = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isResending = false;
    });

    // Restart timer
    _startResendTimer();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Verification code resent to ${widget.phoneNumber}'),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
    }
  }

  void _verifyOtp() async {
    if (!_isOtpComplete) return;

    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    print('Verifying OTP: $_otpCode for ${widget.phoneNumber}');

    setState(() {
      _isLoading = false;
    });

    // Handle verification result
    if (mounted) {
      // On success, navigate to home or dashboard
      // Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Phone number verified successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
