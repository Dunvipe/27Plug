// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../utilities/main_utilities/colors.dart';
import 'DateTextFormatter.dart';
import 'custom_container.dart';
import 'custom_text.dart';

class FormDateInput extends StatelessWidget {

  final String hintText;
  final TextEditingController inputController;
  final TextInputType inputType;
  final String labelText;
  final double? marginLeft;
  final double? marginRight;
  final bool controlLabel;
  final Color? borderColor;
  final Function(String)? onChanged;

  const FormDateInput({
    Key? key,
    required this.inputController,
    required this.hintText,
    required this.inputType,
    required this.labelText,
    this.borderColor,
    required this.controlLabel,
    this.marginLeft,
    this.marginRight,
    this.onChanged,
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
            child: CustomText(
              hintText,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          CustomContainer(
            borderRadius: 10,
            borderColor: borderColor ?? kTransparentColor,
            height: 50,
            width: size.width,
            marginLeft: marginLeft ?? 0,
            marginRight: marginRight ?? 0,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0,right: 8.0),
              child: Center(
                child: TextField(
                  autocorrect: false,
                  obscureText: false,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp("[0-9/]")),
                    LengthLimitingTextInputFormatter(10),
                    DateFormatter(),
                  ],
                  keyboardType: inputType,
                  minLines: 1,
                  textInputAction: TextInputAction.done,
                  textAlign: TextAlign.start,
                  controller: inputController,
                  onChanged: onChanged ?? (String){},
                  style: const TextStyle(
                    color: kContentColorDarkTheme,
                  ),
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: GoogleFonts.azeretMono(
                        color: kContentColorDarkTheme.withOpacity(0.7),
                        fontSize: 15),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
