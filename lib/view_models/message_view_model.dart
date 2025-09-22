import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import '../models/MessageModel.dart';
import '../models/ReactMessageModel.dart';
import '../models/UserModel.dart';

class MessageViewModel{

  static Future<void> updateMessageReactions ({
    required String typeReact,
    required MessageModel messageModel,
    required String oldTypeReact,
}) async {

    if(!messageModel.getMessageReact!.contains(typeReact)){

      messageModel.setMessageEmojis = typeReact;


      final ParseResponse responseSave = await  messageModel.save();

      if(responseSave.success){
        keepOrRemoveReactions(typeReact: oldTypeReact, messageModel: messageModel);
      }

    }

  }


  static void keepOrRemoveReactions({
    required String typeReact,
    required MessageModel messageModel,
  }) async {

    final QueryBuilder<ParseObject> query = QueryBuilder<ReactMessageModel>(ReactMessageModel())
      ..whereEqualTo(ReactMessageModel.keyMessageId, messageModel.objectId)
      ..whereEqualTo(ReactMessageModel.keyTypeReact, typeReact);

    final ParseResponse response = await query.query();

    if (response.success && response.results == null){

      final QueryBuilder<MessageModel> queryMessage =
        QueryBuilder<MessageModel>(MessageModel())
        ..whereEqualTo(MessageModel.keyObjectId, messageModel.objectId);

      final ParseResponse responseMessage = await queryMessage.query();

      if (responseMessage.success && responseMessage.results != null){

        MessageModel message = responseMessage.results!.first as MessageModel;

        message.removeMessageEmojis = typeReact;
        message.save();

      }
    }
  }
  static void createMessageReact(String typeReact, MessageModel chatMessage, UserModel user) async {
    chatMessage.setMessageReact = user.objectId!;
    chatMessage.setMessageEmojis = typeReact;
    chatMessage.save();

    final QueryBuilder<ReactMessageModel> query =
    QueryBuilder<ReactMessageModel>(ReactMessageModel())
      ..whereEqualTo(
          ReactMessageModel.keyMessageId, chatMessage.objectId)..whereEqualTo(
        ReactMessageModel.keyAuthorId, user.objectId);
    final ParseResponse responseMessage = await query.query();

    if (responseMessage.success && responseMessage.results != null) {
     ReactMessageModel reactION =
      responseMessage.results!.first as ReactMessageModel;
      String oldEmoji = reactION.getTypeReact!;
      if (oldEmoji  != typeReact) {
        reactION.setTypeReact = typeReact;
        reactION.save();
        updateMessageReactions(typeReact: typeReact,
            messageModel: chatMessage,
            oldTypeReact: oldEmoji);
      }
    }else {
      ReactMessageModel reactMessage = ReactMessageModel();
      reactMessage.setAuthorId = user.objectId!;
      reactMessage.setAuthor = user;
      reactMessage.setMessageId = chatMessage.getObjectId!;
      reactMessage.setTypeReact = typeReact;
      reactMessage.save();
    }
  }
  static void removeReactions({
    required String reactionsId,
    required MessageModel messageModel
  }) async {

    final QueryBuilder<ParseObject> query = QueryBuilder<ReactMessageModel>(ReactMessageModel())
      ..whereEqualTo(ReactMessageModel.keyObjectId, reactionsId);

    final ParseResponse response = await query.query();

    if (response.success && response.results != null){

      ReactMessageModel reactMessageModel = response.results!.first as ReactMessageModel;

      String reaction = reactMessageModel.getTypeReact!;
      String reactionIdUser = reactMessageModel.getAuthorId!;
      ParseResponse responseReaction = await reactMessageModel.delete();

      if(responseReaction.success){
        messageModel.removeMessageReact = reactionIdUser;
        ParseResponse responseUser =  await  messageModel.save();
        if(responseUser.success){
          keepOrRemoveReactions(typeReact: reaction, messageModel: messageModel);
        }

      }



    }
  }

  static Future<bool> deleteMessage(MessageModel chatMessage) async {
   ParseResponse parseResponse =await  chatMessage.delete();

   return  parseResponse.success;
  }


}


