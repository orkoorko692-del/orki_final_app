import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class VoiceCallService {
  Room? _room;
  EventsListener<RoomEvent>? _listener;
  bool _isConnected = false;
  static String lastError = '';

  bool get isConnected => _isConnected;

  /// Connect to LiveKit voice room
  /// Returns true if connected successfully
  Future<bool> connect({
    required String roomName,
    required String userId,
    required String userName,
  }) async {
    try {
      // ১. Supabase RPC থেকে LiveKit token নাও
      final response = await Supabase.instance.client.rpc(
        'get_livekit_token',
        params: {
          'p_room_name': roomName,
          'p_user_id': userId,
          'p_user_name': userName,
        },
      );

      final token = response['token'] as String;
      final url = response['url'] as String;

      // ২. LiveKit Room তৈরি করো
      final room = Room();

      // ৩. Events listener
      _listener = room.createListener();

      // ৪. Connect
      await room.connect(
        url,
        token,
        options: const RoomConnectOptions(
          // Force TCP to bypass UDP restrictions on mobile networks
          rtcConfig: {'iceTransportPolicy': 'relay'},
        ),
      );

      // ৫. মাইক enable করো
      await room.localParticipant?.setMicrophoneEnabled(true);

      _room = room;
      _isConnected = true;
      return true;
    } catch (e) {
      debugPrint('VoiceCallService connect error: $e');
      lastError = e.toString();
      _isConnected = false;
      return false;
    }
  }

  /// Disconnect from voice room
  Future<void> disconnect() async {
    try {
      await _room?.disconnect();
      await _listener?.dispose();
      _room = null;
      _listener = null;
      _isConnected = false;
    } catch (e) {
      debugPrint('VoiceCallService disconnect error: $e');
    }
  }

  /// Toggle microphone on/off
  Future<void> toggleMic(bool enabled) async {
    try {
      await _room?.localParticipant?.setMicrophoneEnabled(enabled);
    } catch (e) {
      debugPrint('Toggle mic error: $e');
    }
  }
}
