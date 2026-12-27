import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:syriapharmacy/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:syriapharmacy/data/model/response_model.dart';
import 'package:syriapharmacy/features/splash/domain/models/config_model.dart';
import 'package:syriapharmacy/helper/number_checker_helper.dart';
import 'package:syriapharmacy/helper/route_healper.dart';
import 'package:syriapharmacy/localization/language_constrants.dart';
import 'package:syriapharmacy/features/auth/controllers/auth_controller.dart';
import 'package:syriapharmacy/features/splash/controllers/splash_controller.dart';
import 'package:syriapharmacy/main.dart';
import 'package:syriapharmacy/utill/custom_themes.dart';
import 'package:syriapharmacy/utill/dimensions.dart';
import 'package:syriapharmacy/utill/images.dart';
import 'package:syriapharmacy/common/basewidget/custom_app_bar_widget.dart';
import 'package:syriapharmacy/common/basewidget/custom_button_widget.dart';
import 'package:syriapharmacy/common/basewidget/custom_textfield_widget.dart';
import 'package:provider/provider.dart';
import 'package:syriapharmacy/features/auth/enums/from_page.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});
  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  TextEditingController? _userInputController;
  String? _countryCode;

  final GlobalKey<ScaffoldMessengerState> _key = GlobalKey();

  final GlobalKey<FormState> forgetFormKey = GlobalKey<FormState>();

  final ConfigModel config =
  Provider.of<SplashController>(Get.context!, listen: false).configModel!;

  @override
  void initState() {
    _userInputController = TextEditingController();
    final AuthController authProvider =
    Provider.of<AuthController>(context, listen: false);

    authProvider.clearVerificationMessage();
    authProvider.setIsLoading = false;
    authProvider.setIsPhoneVerificationButttonLoading = false;
    authProvider.toggleIsNumberLogin(value: false, isUpdate: false);
    _countryCode = CountryCode.fromCountryCode(
        Provider.of<SplashController>(context, listen: false)
            .configModel!
            .countryCode!)
        .dialCode;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final ConfigModel configModel =
    Provider.of<SplashController>(context, listen: false).configModel!;
    return Scaffold(
      key: _key,
      appBar: CustomAppBar(title: getTranslated('forget_password', context)),
      body: Consumer<AuthController>(builder: (context, authProvider, _) {
        return Consumer<SplashController>(
            builder: (context, splashProvider, _) {
              return Form(
                key: forgetFormKey,
                child: ListView(
                    padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                    children: [
                      Center(
                          child: Padding(
                              padding: const EdgeInsets.all(50),
                              child: Image.asset(Images.logoWithNameImage,
                                  height: 150, width: 150))),
                      Text(getTranslated('forget_password', context)!,
                          textAlign: TextAlign.center,
                          style: textBold.copyWith(
                              fontSize: Dimensions.fontSizeLarge,
                              color: Theme.of(context).textTheme.bodyLarge?.color)),
                      Text(
                          getTranslated(
                              configModel.forgotPasswordVerification == 'email'
                                  ? 'enter_email_for_password_reset'
                                  : 'enter_phone_number_for_password_reset',
                              context)!,
                          textAlign: TextAlign.center,
                          style: textRegular.copyWith(
                            color: Theme.of(context).hintColor,
                            fontSize: Dimensions.fontSizeDefault,
                          )),
                      const SizedBox(height: Dimensions.marginSizeAuthSmall),
                      Builder(builder: (_) {
                        final bool isEmailMethod = config.forgotPasswordVerification == 'email';
                        return CustomTextFieldWidget(
                          countryDialCode: isEmailMethod ? null : _countryCode,
                          showCodePicker: !isEmailMethod,
                          onCountryChanged: (CountryCode value) {
                            _countryCode = value.dialCode;
                          },
                          hintText: '',
                          isShowBorder: true,
                          controller: _userInputController,
                          inputType: isEmailMethod
                              ? TextInputType.emailAddress
                              : TextInputType.number,
                          labelText: getTranslated(isEmailMethod ? 'email' : 'phone', context),
                        );
                      }),
                      // Selector<AuthController, bool>(
                      //   selector: (context, authProvider) =>
                      //   authProvider.isNumberLogin,
                      //   builder: (_, isNumberLogin, ___) {
                      //     return CustomTextFieldWidget(
                      //       countryDialCode: isNumberLogin ? _countryCode : null,
                      //       showCodePicker: isNumberLogin,
                      //       onCountryChanged: (CountryCode value) {
                      //         _countryCode = value.dialCode;
                      //       },
                      //       onChanged: (String text) {
                      //         final numberRegExp = RegExp(r'^[+-]?[0-9]+$');
                      //
                      //         if (text.isEmpty && authProvider.isNumberLogin) {
                      //           authProvider.toggleIsNumberLogin();
                      //         }
                      //         if (text.startsWith(numberRegExp) &&
                      //             !authProvider.isNumberLogin) {
                      //           authProvider.toggleIsNumberLogin();
                      //         }
                      //
                      //         final emailRegExp = RegExp(r'@');
                      //
                      //         if (text.contains(emailRegExp) &&
                      //             authProvider.isNumberLogin) {
                      //           authProvider.toggleIsNumberLogin();
                      //         }
                      //       },
                      //       hintText: '',
                      //       isShowBorder: true,
                      //       controller: _userInputController,
                      //       /*inputType: TextInputType.number,
                      //   labelText: getTranslated('phone', context),*/
                      //       inputType: config.forgotPasswordVerification == 'email'
                      //           ? TextInputType.emailAddress
                      //           : TextInputType.number,
                      //       labelText: getTranslated(
                      //           config.forgotPasswordVerification == 'email' ? 'email' : 'phone',
                      //           context),
                      //     );
                      //   },
                      // ),
                      const SizedBox(height: Dimensions.bannerPadding),
                      CustomButton(
                        isLoading: (authProvider.isLoading ||
                            authProvider.isForgotPasswordLoading ||
                            authProvider.resendButtonLoading),
                        buttonText: getTranslated('send', context),
                        onTap: () async {
                          if (!(forgetFormKey.currentState?.validate() ?? false)) return;
                          print('🔍 Forget Password Debug Info:');
                          print('   emailVerification: ${config.emailVerification}');
                          print('   phoneVerification: ${config.phoneVerification}');
                          print('   customerVerification?.phone: ${config.customerVerification?.phone}');
                          print('   customerVerification?.firebase: ${config.customerVerification?.firebase}');
                          print('   customerVerification?.email: ${config.customerVerification?.email}');
                          print('   forgotPasswordVerification: ${config.forgotPasswordVerification}');

                          // طريقة الاسترجاع من اللوحة: phone أو email
                          final String? method = config.forgotPasswordVerification;
                          final String input = _userInputController!.text.trim();
                          final bool isNumber = NumberCheckerHelper.isNumber(input);

                          // 1) الاسترجاع موقف من اللوحة
                          if (method == null || method == 'off' || method.isEmpty) {
                            showCustomSnackBarWidget(
                                getTranslated('forgot_password_configuration_is_not', context),
                                context, snackBarType: SnackBarType.warning);
                            return;
                          }

                          // 2) الحقل فاضي
                          if (input.isEmpty) {
                            showCustomSnackBarWidget(
                                getTranslated('enter_email_or_phone', context),
                                context, snackBarType: SnackBarType.warning);
                            return;
                          }

                          // 3) الإدخال لازم يطابق الطريقة المختارة باللوحة
                          if (method == 'phone' && !isNumber) {
                            showCustomSnackBarWidget(
                                getTranslated('enter_phone_number', context),
                                context, snackBarType: SnackBarType.warning);
                            return;
                          }
                          if (method == 'email' && isNumber) {
                            showCustomSnackBarWidget(
                                getTranslated('enter_email_address', context),
                                context, snackBarType: SnackBarType.warning);
                            return;
                          }

                          // 4) إرسال الطلب (السيرفر بيبعت الكود، أو Firebase إذا مفعّل)
                          final String userInput = isNumber ? '${_countryCode!}$input' : input;
                          final ResponseModel? response = await authProvider.forgetPassword(
                              config: configModel,
                              phoneOrEmail: userInput,
                              type: isNumber ? 'phone' : 'email');

                          if (!context.mounted || response == null) return;

                          if (response.isSuccess) {
                            if (!authProvider.sendToEmail) {
                              // السيرفر بعت كود: افتح شاشة إدخال الكود
                              RouterHelper.getVerificationRoute(
                                userInput: userInput,
                                fromPage: FromPage.forgetPassword,
                                action: RouteAction.push,
                              );
                            } else {
                              // السيرفر بعت رابط عالإيميل
                              showCustomSnackBarWidget(response.message, context,
                                  snackBarType: SnackBarType.success);
                              if (!context.mounted) return;
                              if (Navigator.canPop(context)) {
                                Navigator.pop(context);
                              }
                            }
                          } else {
                            showCustomSnackBarWidget(response.message, context,
                                snackBarType: SnackBarType.warning);
                          }
                        },
                      ),
                    ]),
              );
            });
      }),
    );
  }
}
