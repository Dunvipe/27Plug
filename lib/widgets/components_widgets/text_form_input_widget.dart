// ignore_for_file: must_be_immutable

import 'package:challenge/utilities/main_utilities/colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../custom_widgets/text_with_tap.dart';
import 'custom_container.dart';

class TextFormInput extends StatelessWidget {

  final String hintText;
  final TextEditingController inputController;
  final TextInputType inputType;
  final String labelText;
  final bool? obscureText;
  final bool? readyOnly;
  final Function()? onTap;
  final Function(String)? onChanged;
  double? marginLeft;
  double? marginRight;
  final bool controlLabel;
  final double? paddingLeft;
  final double? paddingRight;
  final Color? borderColor;
  final bool? isPassWordField;
  final Function()? toggleObscureText;

  TextFormInput({
    Key? key,
    required this.inputController,
    required this.hintText,
    required this.inputType,
    required this.labelText,
    this.obscureText,
    this.readyOnly,
    this.onTap,
    this.marginLeft,
    this.marginRight,
    this.controlLabel = true,
    this.onChanged,
    this.paddingLeft,
    this.paddingRight,
    this.borderColor,
    this.isPassWordField,
    this.toggleObscureText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;

    return Padding(
      padding: EdgeInsets.only(top: size.height * 0.02,),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Visibility(
            visible: controlLabel,
            child: TextWithTap(hintText,
              fontSize: 14,
              color: kContentColorDarkTheme,
              fontWeight: FontWeight.w500,
              marginLeft: marginLeft ?? 0,
              marginRight: marginRight ?? 0,
              marginBottom: 10,
            ),
          ),
          Stack(
            children: [
              CustomContainer(
                borderRadius: 10,
                borderColor: borderColor ?? kTransparentColor,
                height: 100,
                width: size.width,
                marginLeft: marginLeft ?? 0,
                marginRight: marginRight ?? 0,
                child: Padding(
                  padding: EdgeInsets.only(
                      left: paddingLeft ?? 8,
                      right: paddingRight ?? 8),
                  child: Center(
                    child: TextField(
                      onChanged: onChanged ?? (String){},
                      onTap: onTap ?? (){},
                      autocorrect: false,
                      obscureText: obscureText ?? false,
                      keyboardType: inputType,
                      maxLines: 4,
                      textAlign: TextAlign.start,
                      controller: inputController,
                      readOnly: readyOnly ?? false,
                      style: GoogleFonts.azeretMono(
                        color: kContentColorDarkTheme,
                        fontSize: 15,
                      ),
                      decoration: InputDecoration(
                        hintText: hintText,
                        hintStyle: GoogleFonts.azeretMono(
                          color: kContentColorDarkTheme.withOpacity(0.7),
                          fontSize: 15,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
              ),
              Visibility(
                  visible: isPassWordField ?? false,
                  child: Positioned(
                    right: 10,
                    top: 15,
                    child: GestureDetector(
                      onTap: toggleObscureText,
                      child: Image.asset(
                        obscureText == true
                            ? "assets/images/ic_show_password.png"
                            : "assets/images/ic_hide_password.png",
                        width: size.height * 0.023,
                        height: size.height * 0.023,
                        color: kContentColorDarkTheme,
                      ),
                    ),
                  ),
              ),
            ]
          ),
        ],
      ),
    );
  }
}
