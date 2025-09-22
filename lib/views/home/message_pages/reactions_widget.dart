import 'package:flutter/material.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import '../../../models/MessageModel.dart';
import '../../../models/ReactMessageModel.dart';
import '../../../utilities/main_utilities/colors.dart';
import '../../../widgets/components_widgets/custom_text.dart';

class ReactionsWidget extends StatefulWidget {

  final MessageModel chatMessage;
  final bool isMe;

  const ReactionsWidget({
    super.key,
    required this.chatMessage,
    required  this.isMe,
  });

  @override
  State<ReactionsWidget> createState() => _ReactionsWidgetState();
}

class _ReactionsWidgetState extends State<ReactionsWidget> {
  List<dynamic> allReactions = [];

  _getAllReact() async {
    final query = QueryBuilder<ParseObject>(
        ParseObject(ReactMessageModel.keyTableName));

    query.whereEqualTo(ReactMessageModel.keyMessageId,
        widget.chatMessage.objectId);

    ParseResponse apiResponse = await query.query();

    if (apiResponse.success && apiResponse.results != null) {
      late String reAction = "";

      for(int i = 0; i <= apiResponse.results!.length; i++){
        reAction = apiResponse.results![i].getTypeReact;

        if(!allReactions.contains(reAction)){
          setState(() {
            allReactions.add(reAction);
          });
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _getAllReact();
  }

  @override
  Widget build(BuildContext context) {
    return _body();
  }

  Widget _body(){
     if (allReactions.isNotEmpty) {
        return Row(
          children: [
            Row(
              children:List.generate(allReactions.length, (index) {
                return Image.asset(
                  "assets/images/${allReactions[index]}.png",
                  width: 18.0,
                  height: 18.0,
                );
              }
              ),
            ),
            CustomText(
              widget.chatMessage.getMessageReact!.length.toString(),
              color: kContentColorDarkTheme,
            ),
          ],
        );
    } else {
      return const SizedBox();
    }
  }

}
