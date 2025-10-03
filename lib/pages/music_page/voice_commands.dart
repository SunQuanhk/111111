// lib/features/voice/voice_commands.dart

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';

class VoiceCommandService {
  static final VoiceCommandService _instance = VoiceCommandService._internal();
  factory VoiceCommandService() => _instance;
  VoiceCommandService._internal();
  
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  
  bool _isListening = false;
  bool _isInitialized = false;
  
  Function(VoiceCommand)? onCommandDetected;
  
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    // Request permission
    final status = await Permission.microphone.request();
    if (!status.isGranted) return;
    
    // Initialize speech recognition
    _isInitialized = await _speech.initialize(
      onError: (error) => print('Speech recognition error: $error'),
      onStatus: (status) => print('Speech recognition status: $status'),
    );
    
    // Configure TTS
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
  }
  
  Future<void> startListening() async {
    if (!_isInitialized) await initialize();
    if (_isListening) return;
    
    _isListening = true;
    
    await _speech.listen(
      onResult: (result) {
        if (result.finalResult) {
          _processCommand(result.recognizedWords);
        }
      },
      listenMode: ListenMode.confirmation,
      cancelOnError: true,
      partialResults: true,
    );
  }
  
  Future<void> stopListening() async {
    if (!_isListening) return;
    
    _isListening = false;
    await _speech.stop();
  }
  
  void _processCommand(String text) {
    final command = _parseCommand(text.toLowerCase());
    
    if (command != null) {
      onCommandDetected?.call(command);
      _executeCommand(command);
    }
  }
  
  VoiceCommand? _parseCommand(String text) {
    // Play commands
    if (text.contains('play')) {
      if (text.contains('song')) {
        final songName = _extractSongName(text);
        return VoiceCommand(
          type: VoiceCommandType.playSong,
          parameter: songName,
        );
      } else if (text.contains('artist')) {
        final artistName = _extractArtistName(text);
        return VoiceCommand(
          type: VoiceCommandType.playArtist,
          parameter: artistName,
        );
      } else if (text.contains('playlist')) {
        final playlistName = _extractPlaylistName(text);
        return VoiceCommand(
          type: VoiceCommandType.playPlaylist,
          parameter: playlistName,
        );
      }
      return VoiceCommand(type: VoiceCommandType.play);
    }
    
    // Control commands
    if (text.contains('pause') || text.contains('stop')) {
      return VoiceCommand(type: VoiceCommandType.pause);
    }
    
    if (text.contains('next') || text.contains('skip')) {
      return VoiceCommand(type: VoiceCommandType.next);
    }
    
    if (text.contains('previous') || text.contains('back')) {
      return VoiceCommand(type: VoiceCommandType.previous);
    }
    
    if (text.contains('shuffle')) {
      return VoiceCommand(type: VoiceCommandType.shuffle);
    }
    
    if (text.contains('repeat')) {
      return VoiceCommand(type: VoiceCommandType.repeat);
    }
    
    // Volume commands
    if (text.contains('volume')) {
      if (text.contains('up') || text.contains('increase')) {
        return VoiceCommand(type: VoiceCommandType.volumeUp);
      } else if (text.contains('down') || text.contains('decrease')) {
        return VoiceCommand(type: VoiceCommandType.volumeDown);
      } else if (text.contains('mute')) {
        return VoiceCommand(type: VoiceCommandType.mute);
      }
    }
    
    // Search commands
    if (text.contains('search')) {
      final query = _extractSearchQuery(text);
      return VoiceCommand(
        type: VoiceCommandType.search,
        parameter: query,
      );
    }
    
    // Like/Unlike
    if (text.contains('like')) {
      return VoiceCommand(type: VoiceCommandType.like);
    }
    
    if (text.contains('dislike') || text.contains('unlike')) {
      return VoiceCommand(type: VoiceCommandType.unlike);
    }
    
    // Information commands
    if (text.contains('what') && text.contains('playing')) {
      return VoiceCommand(type: VoiceCommandType.whatIsPlaying);
    }
    
    if (text.contains('lyrics')) {
      return VoiceCommand(type: VoiceCommandType.showLyrics);
    }
    
    return null;
  }
  
  String _extractSongName(String text) {
    final pattern = RegExp(r'play (?:song |)(.+)');
    final match = pattern.firstMatch(text);
    return match?.group(1) ?? '';
  }
  
  String _extractArtistName(String text) {
    final pattern = RegExp(r'play artist (.+)');
    final match = pattern.firstMatch(text);
    return match?.group(1) ?? '';
  }
  
  String _extractPlaylistName(String text) {
    final pattern = RegExp(r'play playlist (.+)');
    final match = pattern.firstMatch(text);
    return match?.group(1) ?? '';
  }
  
  String _extractSearchQuery(String text) {
    final pattern = RegExp(r'search (?:for |)(.+)');
    final match = pattern.firstMatch(text);
    return match?.group(1) ?? '';
  }
  
  void _executeCommand(VoiceCommand command) {
    // Execute the command
    print('Executing command: ${command.type} with parameter: ${command.parameter}');
    
    // Provide voice feedback
    _provideVoiceFeedback(command);
  }
  
  Future<void> _provideVoiceFeedback(VoiceCommand command) async {
    String feedback = '';
    
    switch (command.type) {
      case VoiceCommandType.play:
        feedback = 'Playing music';
        break;
      case VoiceCommandType.pause:
        feedback = 'Music paused';
        break;
      case VoiceCommandType.next:
        feedback = 'Playing next song';
        break;
      case VoiceCommandType.previous:
        feedback = 'Playing previous song';
        break;
      case VoiceCommandType.playSong:
        feedback = 'Playing ${command.parameter}';
        break;
      case VoiceCommandType.playArtist:
        feedback = 'Playing songs by ${command.parameter}';
        break;
      case VoiceCommandType.playPlaylist:
        feedback = 'Playing playlist ${command.parameter}';
        break;
      case VoiceCommandType.search:
        feedback = 'Searching for ${command.parameter}';
        break;
      case VoiceCommandType.volumeUp:
        feedback = 'Volume increased';
        break;
      case VoiceCommandType.volumeDown:
        feedback = 'Volume decreased';
        break;
      case VoiceCommandType.mute:
        feedback = 'Volume muted';
        break;
      case VoiceCommandType.shuffle:
        feedback = 'Shuffle enabled';
        break;
      case VoiceCommandType.repeat:
        feedback = 'Repeat enabled';
        break;
      case VoiceCommandType.like:
        feedback = 'Song added to favorites';
        break;
      case VoiceCommandType.unlike:
        feedback = 'Song removed from favorites';
        break;
      case VoiceCommandType.whatIsPlaying:
        feedback = 'Now playing: [Song Title] by [Artist]';
        break;
      case VoiceCommandType.showLyrics:
        feedback = 'Showing lyrics';
        break;
    }
    
    await _tts.speak(feedback);
  }
  
  bool get isListening => _isListening;
  bool get isInitialized => _isInitialized;
}

class VoiceCommand {
  final VoiceCommandType type;
  final String? parameter;
  
  VoiceCommand({
    required this.type,
    this.parameter,
  });
}

enum VoiceCommandType {
  play,
  pause,
  next,
  previous,
  playSong,
  playArtist,
  playPlaylist,
  search,
  volumeUp,
  volumeDown,
  mute,
  shuffle,
  repeat,
  like,
  unlike,
  whatIsPlaying,
  showLyrics,
}

// Voice Command UI Widget
class VoiceCommandButton extends StatefulWidget {
  const VoiceCommandButton({super.key});
  
  @override
  State<VoiceCommandButton> createState() => _VoiceCommandButtonState();
}

class _VoiceCommandButtonState extends State<VoiceCommandButton>
    with SingleTickerProviderStateMixin {
  final _voiceService = VoiceCommandService();
  late AnimationController _animationController;
  bool _isListening = false;
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _voiceService.onCommandDetected = _handleCommand;
  }
  
  void _handleCommand(VoiceCommand command) {
    // Handle voice command
    print('Voice command detected: ${command.type}');
  }
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _startListening(),
      onTapUp: (_) => _stopListening(),
      onTapCancel: () => _stopListening(),
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: _isListening
                  ? [Colors.red.shade400, Colors.red.shade600]
                  : [Colors.purple.shade400, Colors.purple.shade600],
              ),
              boxShadow: [
                BoxShadow(
                  color: _isListening
                    ? Colors.red.withOpacity(0.4 + _animationController.value * 0.2)
                    : Colors.purple.withOpacity(0.3),
                  blurRadius: 20 + _animationController.value * 10,
                  spreadRadius: _animationController.value * 5,
                ),
              ],
            ),
            child: Icon(
              _isListening ? Icons.mic : Icons.mic_none,
              color: Colors.white,
              size: 30,
            ),
          );
        },
      ),
    );
  }
  
  Future<void> _startListening() async {
    await _voiceService.startListening();
    setState(() {
      _isListening = true;
    });
    _animationController.repeat(reverse: true);
  }
  
  Future<void> _stopListening() async {
    await _voiceService.stopListening();
    setState(() {
      _isListening = false;
    });
    _animationController.stop();
    _animationController.reset();
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
}