import 'package:flutter/material.dart';

import '../helper_classes/main_helper.dart';
import 'colors.dart';

class LoadingDialog extends Dialog {
  const LoadingDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Center(
        child: SizedBox(
          width: 70.0,
          height: 70.0,
          child: Container(
            decoration: ShapeDecoration(
              color: MainHelper.isDarkMode(context) ? kContentColorLightTheme : kContentColorDarkTheme,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(
                  Radius.circular(8.0),
                ),
              ),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                CircularProgressIndicator.adaptive(
                  // color: MainHelper.isDarkMode(context) ? kContentColorDarkTheme : kPrimaryColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}