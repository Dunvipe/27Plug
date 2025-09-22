import 'package:challenge/widgets/custom_widgets/text_with_tap.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../utilities/helper_classes/main_helper.dart';
import '../../utilities/main_utilities/colors.dart';
import '../../utilities/main_utilities/size.dart';

class TermsAndPolicy extends StatelessWidget {

  final EdgeInsets? padding;
  final double? fontSize;

  const TermsAndPolicy({Key? key,this.padding,this.fontSize}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: padding ?? const EdgeInsets.all(40.0),
        child: Wrap(
          alignment: WrapAlignment.center,
          runSpacing: 0,
          spacing: 0,
          children: [
            TextWithTap(
              "agree_with".tr(),
              color: Colors.white.withOpacity(0.6),
              fontSize: fontSize ?? screenSize.height * 0.015,
            ),
            TextWithTap(
              "policy".tr(),
              color: Colors.white,
              fontSize: fontSize ?? screenSize.height * 0.015,
              onTap: () => MainHelper.goToWebPage(context,
                  pageType: MainHelper.pageTypePrivacy),
            ),
            TextWithTap(
              "and".tr(),
              color: Colors.white.withOpacity(0.6),
              fontSize: fontSize ?? screenSize.height * 0.015,
            ),
            TextWithTap(
                "terms".tr(),
                color: Colors.white,
                fontSize: fontSize ?? screenSize.height * 0.015,
                onTap: () => MainHelper.goToWebPage(context,
                    pageType: MainHelper.pageTypeTerms)
            ),
          ],
        ),
      ),
    );
  }
}
