import 'package:just_audio/just_audio.dart';
import 'package:flutter/material.dart';
import 'package:spotify_clone/models/song.dart';
import 'package:permission_handler/permission_handler.dart';

class PlaylistProvider extends ChangeNotifier {
  //playlist of songs
  final List<Song> _playlist = [
    //song 1
    Song(
      songName: "K",
      artistName: "Cigarettes after sex",
      albumArtImagePath: "assets/images/cas.jpg",
      audioPath: "assets/audio/K.mp3",
    ),

    //song 2
    Song(
      songName: "Apocalypse",
      artistName: "Cigarettes after sex",
      albumArtImagePath: "assets/images/cas.jpg",
      audioPath: "assets/audio/Apocalypse.mp3",
    ),

    // song 3
    Song(
      songName: "Heavenly",
      artistName: "Cigarettes after sex",
      albumArtImagePath: "assets/images/cas.jpg",
      audioPath: "assets/audio/Heavenly.mp3",
    ),

    //song 4
    Song(
      songName: "Cry",
      artistName: "Cigarettes after sex",
      albumArtImagePath: "assets/images/cas.jpg",
      audioPath: "assets/audio/Cry.mp3",
    ),

    //song 5
    Song(
      songName: "Sunsetz",
      artistName: "Cigarettes after sex",
      albumArtImagePath: "assets/images/cas.jpg",
      audioPath: "assets/audio/Sunsetz.mp3",
    ),

        //song 6
    Song(
      songName: "Back to friends",
      artistName: "Sombr",
      albumArtImagePath: "assets/images/sombr.jpg",
      audioPath: "assets/audio/back-to-friends.mp3",
    ),

    Song(
      songName: "Glimpse of us",
      artistName: "Joji",
      albumArtImagePath: "assets/images/Joji.jpg",
      audioPath: "assets/audio/Glimpse of us.mp3",
    ),


    Song(
      songName: "Die for you",
      artistName: "Joji",
      albumArtImagePath: "assets/images/Joji.jpg",
      audioPath: "assets/audio/Die for you.mp3",
    ),

  ];

  //current song playing index
  int? _currentSongIndex;
  List<Song> get playlist => _playlist;

  //   A U D I O   P L A Y E R

  //audioplayer
  final AudioPlayer _audioPlayer = AudioPlayer();

  //durations
  Duration _currentDuration = Duration.zero;
  Duration _totalDuration = Duration.zero;

  //initially not playing
  bool _isplaying = false;
  
  //shuffle and repeat states
  bool _isShuffleEnabled = false;
  bool _isRepeatEnabled = false;
  
  //original playlist for shuffle
  List<Song> _originalPlaylist = [];

  //constructor
  PlaylistProvider() {
    print('PlaylistProvider initialized');
    print('Playlist contains ${_playlist.length} songs');
    for (int i = 0; i < _playlist.length; i++) {
      print('Song $i: ${_playlist[i].songName} - ${_playlist[i].audioPath}');
    }
    _originalPlaylist = List.from(_playlist);
    _initializeAudioPlayer();
  }

  //initialize audio player
  void _initializeAudioPlayer() async {
    try {
      print('Initializing audio player...');
      
      // Request audio permissions
      var status = await Permission.audio.request();
      print('Audio permission status: $status');
      
      // Set up audio player
      await _audioPlayer.setLoopMode(LoopMode.off);
      await _audioPlayer.setVolume(1.0);
      
      print('Audio player initialized successfully');
      
      // Set up listeners
      _setupAudioListeners();
      
      // Test audio loading
      await _testAudioLoading();
      
    } catch (e) {
      print('Error initializing audio player: $e');
    }
  }

  //setup audio listeners
  void _setupAudioListeners() {
    //listen to total duration
    _audioPlayer.durationStream.listen((newDuration) {
      if (newDuration != null) {
        print('Duration changed: ${newDuration.inSeconds} seconds');
        _totalDuration = newDuration;
        notifyListeners();
      }
    });

    //listen to current duration
    _audioPlayer.positionStream.listen((newPosition) {
      _currentDuration = newPosition;
      notifyListeners();
    });

    //listen for song complete
    _audioPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        print('Song completed');
        playNextSong();
      }
    });

    //listen for player state changes
    _audioPlayer.playerStateStream.listen((state) {
      print('Player state changed: ${state.processingState} - ${state.playing}');
      _isplaying = state.playing;
      notifyListeners();
    });
  }

  //test audio loading
  Future<void> _testAudioLoading() async {
    try {
      print('Testing audio loading...');
      final testPath = _playlist[0].audioPath;
      print('Test path: $testPath');
      
      // Stop any current playback
      await _audioPlayer.stop();
      
      // Set the source
      await _audioPlayer.setAsset(testPath);
      print('Audio source set successfully');
      
      // Wait for the source to load
      await Future.delayed(Duration(milliseconds: 1000));
      
      // Get duration
      final duration = _audioPlayer.duration;
      print('Audio duration: ${duration?.inSeconds} seconds');
      
      if (duration != null && duration.inSeconds > 0) {
        print('✅ Audio file loaded successfully!');
        _totalDuration = duration;
        notifyListeners();
      } else {
        print('❌ Audio file failed to load or has zero duration');
      }
      
    } catch (e) {
      print('❌ Error testing audio loading: $e');
    }
  }

  //play the song
  Future<void> play() async {
    if (_currentSongIndex == null) {
      print('❌ No song selected');
      return;
    }
    
    try {
      final String path = _playlist[_currentSongIndex!].audioPath;
      print('🎵 Playing audio: $path');
      
      // Stop any current playback
      await _audioPlayer.stop();
      
      // Set volume to maximum
      await _audioPlayer.setVolume(1.0);
      
      // Set the source
      await _audioPlayer.setAsset(path);
      print('✅ Audio source set for playback');
      
      // Wait for the source to load
      await Future.delayed(Duration(milliseconds: 500));
      
      // Start playing
      await _audioPlayer.play();
      print('✅ Audio playback started');
      
    } catch (e) {
      print('❌ Error playing audio: $e');
    }
  }

  //pause the song
  Future<void> pause() async {
    try {
      await _audioPlayer.pause();
      print('⏸️ Audio paused');
    } catch (e) {
      print('❌ Error pausing audio: $e');
    }
  }

  //resume
  Future<void> resume() async {
    try {
      await _audioPlayer.play();
      print('▶️ Audio resumed');
    } catch (e) {
      print('❌ Error resuming audio: $e');
    }
  }

  //pause and resume
  void pauseOrResume() {
    if (_isplaying) {
      pause();
    } else {
      resume();
    }
  }

  //seek to a specific position in the current song
  Future<void> seek(Duration position) async {
    try {
      await _audioPlayer.seek(position);
      print('🔍 Seeking to: ${position.inSeconds} seconds');
    } catch (e) {
      print('❌ Error seeking audio: $e');
    }
  }

  //play next song
  void playNextSong() {
    if (_currentSongIndex != null) {
      if (_currentSongIndex! < _playlist.length - 1) {
        //go to next song if its not the last song
        currentSongIndex = _currentSongIndex! + 1;
      } else {
        //if its the last song
        if (_isRepeatEnabled) {
          //loop back to the first song if repeat is enabled
          currentSongIndex = 0;
        } else {
          //stop playing if repeat is disabled
          pause();
        }
      }
    }
  }

  //play previous song
  void playPreviousSong() {
    //if more than 2 seconds have passed, restart the current song
    if (_currentDuration.inSeconds > 2) {
      seek(Duration.zero);
    } else {
      if (_currentSongIndex! > 0) {
        currentSongIndex = _currentSongIndex! - 1;
      } else {
        currentSongIndex = _playlist.length - 1;
      }
    }
  }

  //dispose audio player
  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  // getters
  int? get currentSongIndex => _currentSongIndex;
  bool get isplaying => _isplaying;
  Duration get currentDuration => _currentDuration;
  Duration get totalDuration => _totalDuration;
  bool get isShuffleEnabled => _isShuffleEnabled;
  bool get isRepeatEnabled => _isRepeatEnabled;

  //setters
  set currentSongIndex(int? newIndex) {
    _currentSongIndex = newIndex;

    if (newIndex != null) {
      print('🎯 Setting current song index to: $newIndex');
      play(); //play the song at the new index
    }

    //update UI
    notifyListeners();
  }

  //debug method to test audio
  Future<void> testPlayAudio() async {
    try {
      print('🧪 Testing audio playback...');
      await _audioPlayer.stop();
      await _audioPlayer.setVolume(1.0);
      
      // Try different approaches
      print('🔍 Attempting to play audio...');
      
      // Method 1: Direct play with just_audio
      try {
        await _audioPlayer.setAsset('assets/audio/K.mp3');
        await _audioPlayer.play();
        print('✅ Method 1 (just_audio setAsset + play) succeeded');
        return;
      } catch (e) {
        print('❌ Method 1 failed: $e');
      }
      
      // Method 2: Try with different path format
      try {
        await _audioPlayer.setAsset('audio/K.mp3');
        await _audioPlayer.play();
        print('✅ Method 2 (different path) succeeded');
        return;
      } catch (e) {
        print('❌ Method 2 failed: $e');
      }
      
      print('❌ All methods failed');
      
    } catch (e) {
      print('❌ Error in test audio: $e');
    }
  }

  //method to check asset accessibility
  void checkAssets() {
    print('📁 Checking asset accessibility...');
    for (int i = 0; i < _playlist.length; i++) {
      final song = _playlist[i];
      print('🎵 Song $i: ${song.songName}');
      print('   Audio path: ${song.audioPath}');
      print('   Image path: ${song.albumArtImagePath}');
    }
  }

  //method to force reload audio
  Future<void> forceReloadAudio() async {
    try {
      print('🔄 Force reloading audio...');
      await _audioPlayer.stop();
      await Future.delayed(Duration(milliseconds: 500));
      await _testAudioLoading();
    } catch (e) {
      print('❌ Error force reloading audio: $e');
    }
  }

  //toggle shuffle
  void toggleShuffle() {
    _isShuffleEnabled = !_isShuffleEnabled;
    if (_isShuffleEnabled) {
      //shuffle the playlist
      _playlist.shuffle();
      print('🔀 Shuffle enabled');
    } else {
      //restore original order
      _playlist.clear();
      _playlist.addAll(_originalPlaylist);
      print('🔀 Shuffle disabled');
    }
    notifyListeners();
  }

  //toggle repeat
  void toggleRepeat() {
    _isRepeatEnabled = !_isRepeatEnabled;
    print(_isRepeatEnabled ? '🔁 Repeat enabled' : '🔁 Repeat disabled');
    notifyListeners();
  }
}
