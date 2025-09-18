import 'package:flutter/material.dart';
import 'package:meeting_assistant/utils/app_colors.dart';

class AppTextStyles {
  static const poppinsFamily = "Poppins";

  static TextStyle boldHeadline = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    fontFamily: poppinsFamily,
    color: AppColors.blackColor,
    height: 1);

  static const TextStyle semiBoldHeadline = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w500,
    fontFamily: poppinsFamily,
  );

  static const TextStyle semiBoldHeadline500 = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    fontFamily: poppinsFamily,
  );

  static const TextStyle normalHeadline = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    fontFamily: poppinsFamily,
  );

  static const TextStyle smallHeadline = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    fontFamily: poppinsFamily,
  );

  static String getFontFamilyPoppins() {
    return poppinsFamily;
  }

  static const TextStyle boldLine = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.bold,
    fontFamily: poppinsFamily,
  );

  static const TextStyle greySmallText = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.bold,
    fontFamily: poppinsFamily,
  );

  static const TextStyle greySmallTextViewAll = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.bold,
    fontFamily: poppinsFamily,
  );
  static const TextStyle mediumText = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    fontFamily: poppinsFamily,
  );
}
