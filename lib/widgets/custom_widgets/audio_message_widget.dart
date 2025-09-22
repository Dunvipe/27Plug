import 'package:challenge/models/MessageModel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../../utilities/helper_classes/actions_helper.dart';
import '../../utilities/main_utilities/colors.dart';
import '../../utilities/main_utilities/size.dart';
import 'container_with_corner.dart';

class AudioMessage extends StatefulWidget {
  final bool isMe;
  final MessageModel chatMessage;
  final AudioPlayer audioPlayer;
  final Function() onResetAudioPlayer;

  const AudioMessage({
    super.key,
    required this.isMe,
    required this.chatMessage,
    required this.audioPlayer,
    required this.onResetAudioPlayer,
  });

  @override
  State<AudioMessage> createState() => _AudioMessageState();
}

class _AudioMessageState extends State<AudioMessage> {
  final Size size = screenSize;

  double _totalDuration = 0;
  double _currentPosition = 0;

  bool _isPlaying = false;
  bool _isPaused = false;

  late AudioPlayer audioPlayer;

  _initializeAudioPlayer() {
    audioPlayer = AudioPlayer();
  }

  _resetAudioPlayer() {
    widget.onResetAudioPlayer() as Function();
  }

  _playAudio() async {



    try {
      await widget.audioPlayer
          .setUrl(widget.chatMessage.getAudioFile!.url ?? "");

      _totalDuration = widget.audioPlayer.duration?.inSeconds.toDouble() ?? 0;
    await  widget.audioPlayer.play();

      widget.audioPlayer.positionStream.listen((position) {
        setState(() {
          _currentPosition = position.inSeconds.toDouble();
        });

        if (_currentPosition == _totalDuration) {
          setState(() {
            _isPlaying = false;
            _isPaused = false;
            _currentPosition = 0;
          });
        }
      });
      

      setState(() {
        _isPlaying = true;
      });

      _resetAudioPlayer();
    } catch (e) {
      if (kDebugMode) {
        print("Falha ao reproduzir a gravação, erro: $e");
      }
    }
  }

  _pauseAudio() async {
    try {
      await widget.audioPlayer.pause();

      setState(() {
        _isPlaying = false;
        _isPaused = true;
      });
    } catch (e) {
      if (kDebugMode) {
        print("Falha ao parar a reprodução da gravação, erro: $e");
      }
    }
  }

  _resumeAudio() async {
    try {
      await widget.audioPlayer.play();

      widget.audioPlayer.positionStream.listen((position) {
        setState(() {
          _currentPosition = position.inSeconds.toDouble();
        });

        if (_currentPosition == _totalDuration) {
          setState(() {
            _isPlaying = false;
            _isPaused = false;
            _currentPosition = 0;
          });
        }
      });

      setState(() {
        _isPlaying = true;
        _isPaused = false;
      });
    } catch (e) {
      if (kDebugMode) {
        print("Falha ao parar a reprodução da gravação, erro: $e");
      }
    }
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();

    widget.audioPlayer.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _audioMessage();
  }

  Widget _audioMessage() {
    return Row(
      mainAxisAlignment:
          widget.isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        Visibility(
          visible: !widget.isMe,
          child: _otherUserPofilePicture(),
        ),
        ContainerCorner(
          color: widget.isMe ? kPrimaryColor : Colors.white,
          borderRadius: 30,
          width: size.width * 0.6,
          marginRight: 6,
          marginLeft: 6,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(width: 10),
              GestureDetector(
                onTap: !_isPlaying
                    ? !_isPaused
                        ? () => _playAudio()
                        : () => _resumeAudio()
                    : () => _pauseAudio(),
                child: Icon(
                  !_isPlaying ? Icons.play_arrow : Icons.pause,
                  color: widget.isMe ? kContentColorDarkTheme : kPrimaryColor,
                  size: 30,
                ),
              ),
              Expanded(
                child: Slider(
                  value: _currentPosition,
                  max: _totalDuration,
                  activeColor:
                      widget.isMe ? kContentColorDarkTheme : kPrimaryColor,
                  thumbColor:
                      widget.isMe ? kContentColorDarkTheme : kPrimaryColor,
                  onChanged: (value) {
                    setState(() {
                      _currentPosition = value;
                    });

                    widget.audioPlayer.seek(Duration(seconds: value.toInt()));
                  },
                ),
              ),
            ],
          ),
        ),
        Visibility(
          visible: widget.isMe,
          child: _userPofilePicture(),
        ),
      ],
    );
  }

  Widget _otherUserPofilePicture() {
    return Padding(
      padding: const EdgeInsets.only(right: 5.0),
      child: ActionsHelper.avatarWidget(widget.chatMessage.getAuthor!,
          width: 35, height: 35),
    );
  }

  Widget _userPofilePicture() {
    return Padding(
      padding: const EdgeInsets.only(right: 5.0),
      child: ActionsHelper.avatarWidget(widget.chatMessage.getAuthor!,
          width: 35, height: 35),
    );
  }
}
