import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// Available Quran reciters. Mishari Alafasy is intentionally excluded.
enum QuranReciter {
  abdulBasit('Abdul_Basit_Murattal_192kbps', 'Abdul Basit Abd Al-Samad'),
  husary('Husary_128kbps', 'Mahmoud Khalil Al-Husary'),
  abuBakrShatri('Abu_Bakr_Ash-Shaatree_128kbps', 'Abu Bakr Al-Shatri'),
  haniRifai('Hani_Rifai_192kbps', 'Hani Ar-Rifai');

  const QuranReciter(this.folderId, this.displayName);
  final String folderId;
  final String displayName;
}

/// Streams single ayah recitations from everyayah.com.
///
/// Fires all playback via [just_audio]. Notifies listeners on every state
/// change so widgets can show play / pause / loading correctly.
///
/// Usage:
///   await audio.toggleAyah(surahId, ayahId);
///   bool active = audio.isThisAyahActive(surahId, ayahId);
class QuranAudioService extends ChangeNotifier {
  QuranAudioService() {
    _init();
  }

  static const String _base = 'https://everyayah.com/data';

  final AudioPlayer _player = AudioPlayer();
  QuranReciter _reciter = QuranReciter.abdulBasit;

  int? _activeSurahId;
  int? _activeAyahId;
  bool _loading = false;

  // ── Public getters ────────────────────────────────────────────────

  QuranReciter get reciter => _reciter;
  List<QuranReciter> get reciters => QuranReciter.values;

  bool get isLoading => _loading;

  /// True when this specific ayah is the active one AND the player is playing.
  bool isPlayingAyah(int surahId, int ayahId) =>
      _activeSurahId == surahId &&
      _activeAyahId == ayahId &&
      _player.playing;

  /// True when this ayah is loaded (playing or paused) — used to decide
  /// whether to show a pause or a play icon.
  bool isThisAyahActive(int surahId, int ayahId) =>
      _activeSurahId == surahId && _activeAyahId == ayahId;

  // ── Public actions ────────────────────────────────────────────────

  /// Play this ayah, or pause/resume if it is already the active one.
  Future<void> toggleAyah(int surahId, int ayahId) async {
    if (isThisAyahActive(surahId, ayahId)) {
      if (_player.playing) {
        await _player.pause();
      } else {
        await _player.play();
      }
      notifyListeners();
      return;
    }
    await _loadAndPlay(surahId, ayahId);
  }

  Future<void> stop() async {
    await _player.stop();
    _activeSurahId = null;
    _activeAyahId = null;
    notifyListeners();
  }

  void setReciter(QuranReciter r) {
    if (r == _reciter) return;
    _reciter = r;
    stop();
    notifyListeners();
  }

  // ── Internal ──────────────────────────────────────────────────────

  Future<void> _init() async {
    final AudioSession session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    _player.playerStateStream.listen((PlayerState state) {
      if (state.processingState == ProcessingState.completed) {
        _activeSurahId = null;
        _activeAyahId = null;
      }
      notifyListeners();
    });
  }

  Future<void> _loadAndPlay(int surahId, int ayahId) async {
    _loading = true;
    _activeSurahId = surahId;
    _activeAyahId = ayahId;
    notifyListeners();
    try {
      final String url = _buildUrl(surahId, ayahId);
      await _player.setUrl(url);
      await _player.play();
    } catch (_) {
      _activeSurahId = null;
      _activeAyahId = null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  String _buildUrl(int surahId, int ayahId) {
    final String s = surahId.toString().padLeft(3, '0');
    final String a = ayahId.toString().padLeft(3, '0');
    return '$_base/${_reciter.folderId}/$s$a.mp3';
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
