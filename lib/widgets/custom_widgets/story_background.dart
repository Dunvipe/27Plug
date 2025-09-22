import 'package:challenge/utilities/main_utilities/colors.dart';
import 'package:challenge/utilities/main_utilities/size.dart';
import 'package:challenge/widgets/components_widgets/custom_container.dart';
import 'package:challenge/widgets/custom_widgets/text_with_tap.dart';
import 'package:flutter/material.dart';

import '../../models/StoriesAuthorsModel.dart';
import '../../utilities/helper_classes/main_helper.dart';

class StoryBackground extends StatelessWidget {

  final StoriesAuthorsModel storyAuthor;

  const StoryBackground({required this.storyAuthor,super.key});

  bool _isTypeImage(){
    return storyAuthor.getLastStory!.getImage != null;
  }

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      height: screenSize.height * 0.17,
      width: screenSize.height * 0.11,
      borderRadius: 10,
      borderWidth: 0,
      color: !_isTypeImage()
        ? MainHelper.stringToColor(storyAuthor.getLastStory!.getTextBgColors!)
        : kTransparentColor,
      child: Stack(
        children: [
          _isTypeImage() ? _imageStory() : _textStory(),
          _overlay(),
        ],
      ) ,
    );
  }

  Widget _imageStory(){
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        storyAuthor.getLastStory!.getImage!.url!,
        height: screenSize.height * 0.17,
        width: screenSize.height * 0.11,
        fit: BoxFit.fill,
      ),
    );
  }

  Widget _textStory(){
    return Center(
      child: TextWithTap(
        storyAuthor.getLastStory!.getText!,
        color: MainHelper.stringToColor(
            storyAuthor.getLastStory!.getTextColors!),
        marginLeft: 10,
        marginRight: 10,
        textAlign: TextAlign.center,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),

    );
  }

  Widget _overlay(){
    return CustomContainer(
      height: screenSize.height * 0.17,
      width: screenSize.height * 0.11,
      color: Colors.black.withOpacity(0.2),
    );
  }

}
