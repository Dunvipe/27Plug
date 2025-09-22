import 'package:challenge/models/MessageModel.dart';
import 'package:challenge/utilities/helper_classes/main_helper.dart';
import 'package:challenge/utilities/main_utilities/colors.dart';
import 'package:challenge/widgets/components_widgets/custom_text.dart';
import 'package:flutter/material.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import '../../../models/ReactMessageModel.dart';
import '../../../models/UserModel.dart';
import '../../../utilities/helper_classes/actions_helper.dart';
import '../../../view_models/message_view_model.dart';

class ReactionsUserList extends StatefulWidget {
  final UserModel currentUser;
  final MessageModel messageModel;
  final String messageId;
  final String typeEmoji;

  const ReactionsUserList(
      {super.key, required this.currentUser, required this.messageId, required this.messageModel, required this.typeEmoji});

  @override
  State<ReactionsUserList> createState() => _ReactionsUserListState();
}

class _ReactionsUserListState extends State<ReactionsUserList> {
  List<dynamic> reactionsList = [];

  _getAllReactions() async {
    final QueryBuilder<ParseObject> query =
        QueryBuilder<ReactMessageModel>(ReactMessageModel())
          ..whereEqualTo(ReactMessageModel.keyMessageId, widget.messageId)
          ..whereEqualTo(ReactMessageModel.keyTypeReact, widget.typeEmoji

          )
          ..includeObject([ReactMessageModel.keyAuthor]);

    final ParseResponse response = await query.query();

    if (response.success && response.results != null) {
      setState(() {
        reactionsList = response.results as List<dynamic>;
      });
    }
  }

  @override
  void initState() {
    _getAllReactions();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return reactionsList.isEmpty ? _noReaction() : _allReaction();
  }

  Widget _noReaction() {
    return Center(
      child: MainHelper.appLoading(),
    );
  }

  _isVerifyUserLogin(UserModel correntUser, UserModel user) {
    if (correntUser.objectId == user.objectId) {
      return true;
    } else {
      return false;
    }
  }

  Widget _allReaction() {
    return SingleChildScrollView(
      child: Column(
        children: List.generate(reactionsList.length, (index) {
          ReactMessageModel reactMessageModel = reactionsList[index];
          String nome = reactMessageModel.getAuthor!.getFirstName!;
          String react = reactMessageModel.getTypeReact!;

          return GestureDetector(
            onTap: (){
              setState(() {
                if(_isVerifyUserLogin(
                    widget.currentUser, reactMessageModel.getAuthor!)){

                  MessageViewModel.removeReactions(
                      reactionsId: reactMessageModel.objectId!,
                      messageModel: widget.messageModel);

                  MainHelper.goBackToPreviousPage(context);
                }
              });

            },
            child: ListTile(
              leading: Padding(
                padding: const EdgeInsets.only(right: 5.0),
                child: ActionsHelper.avatarWidget(reactMessageModel.getAuthor!,
                    width: 35, height: 35),
              ),
              title: CustomText(
                nome,
                color: kContentColorDarkTheme,
              ),
              subtitle: _isVerifyUserLogin(
                      widget.currentUser, reactMessageModel.getAuthor!)
                  ? const CustomText('Toque para remover', color: kColorsGrey,)
                  : const CustomText(''),
              trailing: Image.asset(
                "assets/images/$react.png",
                width: 18.0,
                height: 18.0,
              ),
            ),
          );
        }),
      ),
    );
  }
}
