// ignore_for_file: must_be_immutable
import 'dart:async';

import 'package:challenge/models/AdModel.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import '../../../utilities/helper_classes/main_helper.dart';
import '../../../widgets/custom_widgets/container_with_corner.dart';

class VideoAdPlayer extends StatefulWidget {

  AdModel ad;
  VoidCallback? onVideoEnd;
  VoidCallback? onVideoStart;

  VideoAdPlayer({
    Key? key,
    required this.ad,
    this.onVideoEnd,
    this.onVideoStart
  }) : super(key: key);

  @override
  State<VideoAdPlayer> createState() => _VideoAdPlayerState();
}

class _VideoAdPlayerState extends State<VideoAdPlayer> {
  get size => MediaQuery.of(context).size;

  late VideoPlayerController _controller;
  int _currentVideoPosition = 0;
  int _videoDuration = 0;

  late Timer _timer;

  _setVideoPosition() {
    _currentVideoPosition = _controller.value.position.inMilliseconds.round();
    _updateVideoPosition();
  }

  _updateVideoPosition() {
    _timer = Timer.periodic(const Duration(microseconds: 1), (timer) {
      setState(() {
        _currentVideoPosition =
            _controller.value.position.inMilliseconds.round();
      });

      if(widget.onVideoEnd != null
          && _videoDuration == _currentVideoPosition){
        widget.onVideoEnd!() as Function()?;
      }

    });
  }

  _initVideoPlayer(String url) {
    _controller = VideoPlayerController.network(url)
      ..setLooping(false)
      ..initialize().then((_) {
        setState(() {
          _controller.play();
        });

        _videoDuration = _controller.value.duration.inMilliseconds.round();
        _setVideoPosition();

        widget.onVideoStart!() as Function();
      }
    );
  }

  double _getVideoPercentage() {
    int videoLength = _videoDuration;
    int currentPosition = _currentVideoPosition;

    if (currentPosition < 1) {
      return 0.0;
    } else {
      return MainHelper.getCurrentVideoPercentage(
          videoLength: videoLength, currentPosition: currentPosition);
    }
  }

  @override
  void initState() {
    _initVideoPlayer(widget.ad.getFile!.url!);
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ContainerCorner(
        borderWidth: 0,
        onTap: (){
          widget.ad.setClick = 1;
          widget.ad.save();

          launchUrl(Uri.parse(widget.ad.getLink!));
        },
        child: Center(
          child: _controller.value.isInitialized
              ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                  aspectRatio: _controller.value.aspectRatio,
                  child: VideoPlayer(_controller)),
                  SingleChildScrollView( // This avoid the overflow of the row
                    scrollDirection: Axis.horizontal,
                    child: Stack(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            ContainerCorner(
                              height: 3,
                              width: _currentVideoPosition == 0 ||
                                  _currentVideoPosition >= _videoDuration
                                    ? 0 : size.width * _getVideoPercentage(),
                              color: Colors.white,
                            ),
                            Visibility(
                              visible:_currentVideoPosition < _videoDuration,
                              child: const ContainerCorner(
                                height: 5,
                                width: 5,
                                color: Colors.white,
                                borderRadius: 50,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              )
              : const CircularProgressIndicator(),
        ),
      ),
    );
  }

}
