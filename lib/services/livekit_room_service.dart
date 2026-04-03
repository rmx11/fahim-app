import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:record/record.dart';

enum LiveKitRoomStatus {
  idle,
  connecting,
  connected,
  reconnecting,
  disconnected,
}

class LiveKitRoomService extends ChangeNotifier {
  LiveKitRoomStatus _status = LiveKitRoomStatus.idle;
  String? _errorMessage;
  bool _isMicEnabled = false;
  bool _desiredMicEnabled = true;
  Room? _room;
  EventsListener<RoomEvent>? _roomListener;
  bool _isDisposed = false;
  Future<void>? _tearDownFuture;

  LiveKitRoomStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isMicEnabled => _isMicEnabled;
  Room? get room => _room;
  List<Participant> get joinedParticipants {
    final room = _room;
    if (room == null) return const [];

    final participants = <Participant>[];
    final localParticipant = room.localParticipant;
    if (localParticipant != null) {
      participants.add(localParticipant);
    }
    participants.addAll(room.remoteParticipants.values);
    return participants;
  }

  int get participantCount => joinedParticipants.length;

  void setConnecting() {
    _errorMessage = null;
    _setStatus(LiveKitRoomStatus.connecting);
  }

  Future<void> connect({
    required String serverUrl,
    required String token,
  }) async {
    if (_status == LiveKitRoomStatus.connected) {
      debugPrint(
        'LiveKit connect skipped. Current status: ${_status.name}, connected: ${_status == LiveKitRoomStatus.connected}',
      );
      return;
    }

    _errorMessage = null;
    _desiredMicEnabled = true;
    await _tearDownRoom(disconnectFromServer: true);
    _setStatus(LiveKitRoomStatus.connecting);
    debugPrint(
      'LiveKit joining room... status: ${_status.name}, connected: ${_status == LiveKitRoomStatus.connected}',
    );

    final hasPermission = await _requestMicrophonePermission();
    if (!hasPermission) {
      _errorMessage = 'Microphone permission denied.';
      debugPrint('LiveKit microphone permission denied. Join aborted.');
      _setStatus(LiveKitRoomStatus.disconnected);
      return;
    }
    debugPrint('LiveKit microphone permission granted.');

    final room = Room(
      roomOptions: const RoomOptions(
        adaptiveStream: false,
        dynacast: false,
        defaultAudioOutputOptions: AudioOutputOptions(speakerOn: true),
      ),
    );
    _room = room;
    _bindRoomEvents(room);

    try {
      debugPrint('LiveKit connect starting...');
      await room.connect(
        serverUrl,
        token,
        connectOptions: const ConnectOptions(autoSubscribe: true),
        fastConnectOptions: FastConnectOptions(
          microphone: const TrackOption(enabled: true),
          camera: const TrackOption(enabled: false),
        ),
      );
      await _ensureAudioReady(room, reason: 'post-connect');
      _setStatus(LiveKitRoomStatus.connected);
      _logLocalParticipantState(room, context: 'post-connect');
      _logRemoteAudioState(room, reason: 'post-connect');
      debugPrint('LiveKit: joined room successfully');
      debugPrint(
        'LiveKit join done. connected: ${_status == LiveKitRoomStatus.connected}, '
            'connectionState: ${room.connectionState}, '
            'participants: $participantCount',
      );
    } catch (error, stackTrace) {
      debugPrint('LiveKit connect failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      _errorMessage = error.toString();
      await _tearDownRoom(disconnectFromServer: true);
      _setStatus(LiveKitRoomStatus.disconnected);
    }
  }

  Future<void> toggleMicrophone() async {
    final room = _room;
    if (room == null || _status != LiveKitRoomStatus.connected) {
      return;
    }

    final nextValue = !_isMicEnabled;
    _desiredMicEnabled = nextValue;

    try {
      final publication = await room.localParticipant?.setMicrophoneEnabled(
        nextValue,
      );
      _isMicEnabled = room.localParticipant?.isMicrophoneEnabled() ?? nextValue;
      debugPrint(
        'LiveKit: local mic ${_isMicEnabled ? 'unmuted' : 'muted'}; '
            'publicationSid: ${publication?.sid ?? _firstPublicationSid(room.localParticipant?.audioTrackPublications) ?? 'none'}',
      );
      notifyListeners();
    } catch (error, stackTrace) {
      debugPrint('LiveKit microphone toggle failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      _errorMessage = error.toString();
      notifyListeners();
    }
  }

  Future<void> disconnect() async {
    debugPrint('LiveKit disconnect requested.');
    await _tearDownRoom(disconnectFromServer: true);
    _errorMessage = null;
    _isMicEnabled = false;
    _desiredMicEnabled = true;
    _setStatus(LiveKitRoomStatus.disconnected);
  }

  void setDisconnectedError(String message) {
    _errorMessage = message;
    _isMicEnabled = false;
    _setStatus(LiveKitRoomStatus.disconnected);
  }

  Future<void> refreshAudioState({String reason = 'manual-refresh'}) async {
    final room = _room;
    if (room == null) return;

    try {
      await _ensureAudioReady(room, reason: reason);
      notifyListeners();
    } catch (error, stackTrace) {
      debugPrint('LiveKit audio refresh failed ($reason): $error');
      debugPrintStack(stackTrace: stackTrace);
      _errorMessage = error.toString();
      notifyListeners();
    }
  }

  void _bindRoomEvents(Room room) {
    if (_roomListener != null) {
      unawaited(_roomListener!.dispose());
    }
    _roomListener = room.createListener()
      ..on<RoomConnectedEvent>((_) {
        unawaited(_ensureAudioReady(room, reason: 'room-connected-event'));
        _setStatus(LiveKitRoomStatus.connected);
        _logLocalParticipantState(room, context: 'room-connected-event');
        debugPrint('LiveKit: room connected');
        debugPrint(
          'LiveKit room connected. connected: ${_status == LiveKitRoomStatus.connected}, '
              'connectionState: ${room.connectionState}, '
              'participants: $participantCount',
        );
      })
      ..on<RoomReconnectingEvent>((_) {
        _setStatus(LiveKitRoomStatus.reconnecting);
        debugPrint('LiveKit: reconnecting');
        debugPrint(
          'LiveKit reconnecting. connected: ${_status == LiveKitRoomStatus.connected}, '
              'connectionState: ${room.connectionState}',
        );
      })
      ..on<RoomAttemptReconnectEvent>((event) {
        debugPrint(
          'LiveKit reconnect attempt ${event.attempt}/${event.maxAttemptsRetry}. '
              'nextDelayMs: ${event.nextRetryDelaysInMs}',
        );
      })
      ..on<RoomReconnectedEvent>((_) {
        unawaited(_ensureAudioReady(room, reason: 'room-reconnected-event'));
        _setStatus(LiveKitRoomStatus.connected);
        _logLocalParticipantState(room, context: 'room-reconnected-event');
        _logRemoteAudioState(room, reason: 'room-reconnected-event');
        debugPrint('LiveKit: reconnected');
        debugPrint(
          'LiveKit reconnected. connected: ${_status == LiveKitRoomStatus.connected}, '
              'connectionState: ${room.connectionState}, '
              'participants: $participantCount',
        );
      })
      ..on<RoomDisconnectedEvent>((event) {
        debugPrint('LiveKit: disconnected from room. reason: ${event.reason}');
        _isMicEnabled = false;
        _setStatus(LiveKitRoomStatus.disconnected);
      })
      ..on<ParticipantConnectedEvent>((event) {
        debugPrint(
          'LiveKit: remote participant joined: ${_participantLabel(event.participant)}',
        );
        debugPrint(
          'LiveKit remote participant joined: ${_participantLabel(event.participant)}. '
              'connected: ${_status == LiveKitRoomStatus.connected}, participants: $participantCount',
        );
        unawaited(
          _subscribeRemoteAudioPublications(room, reason: 'participant-joined'),
        );
        _logParticipantAudioPublications(
          event.participant,
          reason: 'participant-joined',
        );
        notifyListeners();
      })
      ..on<ParticipantDisconnectedEvent>((event) {
        debugPrint(
          'LiveKit participant left: ${_participantLabel(event.participant)}. '
              'connected: ${_status == LiveKitRoomStatus.connected}, participants: $participantCount',
        );
        notifyListeners();
      })
      ..on<ActiveSpeakersChangedEvent>((_) {
        notifyListeners();
      })
      ..on<ParticipantNameUpdatedEvent>((_) {
        notifyListeners();
      })
      ..on<ParticipantMetadataUpdatedEvent>((_) {
        notifyListeners();
      })
      ..on<TrackPublishedEvent>((event) {
        if (event.publication.kind == TrackType.AUDIO) {
          debugPrint(
            'LiveKit remote audio published. participant: ${_participantLabel(event.participant)}, '
                'trackSid: ${event.publication.sid}',
          );
          unawaited(
            _subscribeRemoteAudioPublications(room, reason: 'track-published'),
          );
          _logParticipantAudioPublications(
            event.participant,
            reason: 'track-published',
          );
        }
        notifyListeners();
      })
      ..on<LocalTrackPublishedEvent>((event) {
        _isMicEnabled = room.localParticipant?.isMicrophoneEnabled() ?? true;
        if (event.publication.kind == TrackType.AUDIO) {
          debugPrint('LiveKit: local microphone published');
          debugPrint(
            'LiveKit local mic published. sid: ${event.publication.sid}, muted: ${event.publication.muted}',
          );
        }
        notifyListeners();
      })
      ..on<LocalTrackUnpublishedEvent>((_) {
        _isMicEnabled = room.localParticipant?.isMicrophoneEnabled() ?? false;
        notifyListeners();
      })
      ..on<TrackSubscribedEvent>((event) {
        if (event.track is RemoteAudioTrack) {
          debugPrint('LiveKit: remote audio track subscribed');
          debugPrint(
            'LiveKit remote audio subscribed. participant: ${_participantLabel(event.participant)}, '
                'trackSid: ${event.publication.sid}, subscribed: ${event.publication.subscribed}, muted: ${event.publication.muted}',
          );
          _logParticipantAudioPublications(
            event.participant,
            reason: 'track-subscribed',
          );
        }
        notifyListeners();
      })
      ..on<TrackUnsubscribedEvent>((event) {
        if (event.track is RemoteAudioTrack) {
          debugPrint(
            'LiveKit remote audio unsubscribed. participant: ${_participantLabel(event.participant)}, '
                'trackSid: ${event.publication.sid}',
          );
        }
        notifyListeners();
      })
      ..on<TrackSubscriptionExceptionEvent>((event) {
        debugPrint(
          'LiveKit remote audio subscription failed. participant: ${event.participant == null ? 'unknown' : _participantLabel(event.participant!)}, '
              'trackSid: ${event.sid}, reason: ${event.reason}',
        );
      })
      ..on<TrackMutedEvent>((event) {
        if (event.participant is LocalParticipant &&
            event.publication.kind == TrackType.AUDIO) {
          _isMicEnabled = false;
          debugPrint('LiveKit: local mic muted');
        }
        notifyListeners();
      })
      ..on<TrackUnmutedEvent>((event) {
        if (event.participant is LocalParticipant &&
            event.publication.kind == TrackType.AUDIO) {
          _isMicEnabled = true;
          debugPrint('LiveKit: local mic unmuted');
        }
        notifyListeners();
      })
      ..on<AudioPlaybackStatusChanged>((event) {
        debugPrint(
          'LiveKit: remote audio ${event.isPlaying ? 'playing / available' : 'playback unavailable'}',
        );
        if (!event.isPlaying) {
          unawaited(
            _ensureAudioPlaybackStarted(room, reason: 'playback-status'),
          );
        }
      });
  }

  Future<bool> _requestMicrophonePermission() async {
    final recorder = AudioRecorder();
    try {
      return await recorder.hasPermission();
    } catch (error, stackTrace) {
      debugPrint('LiveKit microphone permission request failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return false;
    } finally {
      await recorder.dispose();
    }
  }

  Future<void> _tearDownRoom({required bool disconnectFromServer}) async {
    final currentTearDown = _tearDownFuture;
    if (currentTearDown != null) {
      await currentTearDown;
      return;
    }

    final future = _tearDownRoomInternal(
      disconnectFromServer: disconnectFromServer,
    );
    _tearDownFuture = future;
    try {
      await future;
    } finally {
      if (identical(_tearDownFuture, future)) {
        _tearDownFuture = null;
      }
    }
  }

  Future<void> _tearDownRoomInternal({
    required bool disconnectFromServer,
  }) async {
    final listener = _roomListener;
    _roomListener = null;
    if (listener != null) {
      await listener.dispose();
    }

    final room = _room;
    _room = null;
    if (room == null) return;

    try {
      await room.localParticipant?.setMicrophoneEnabled(false);
    } catch (error) {
      debugPrint('LiveKit local audio stop failed: $error');
    }

    if (disconnectFromServer) {
      try {
        await room.disconnect();
      } catch (error) {
        debugPrint('LiveKit disconnect call failed: $error');
      }
    }

    try {
      await Hardware.instance.setSpeakerphoneOn(false);
    } catch (_) {}

    try {
      await room.dispose();
    } catch (error) {
      debugPrint('LiveKit room dispose failed: $error');
    }
  }

  Future<void> _ensureAudioReady(Room room, {required String reason}) async {
    debugPrint('LiveKit ensuring audio ready. reason: $reason');
    await _configureAudioOutput(room, reason: reason);
    await _ensureAudioPlaybackStarted(room, reason: reason);
    await room.localParticipant?.setCameraEnabled(false);
    final publication = await room.localParticipant?.setMicrophoneEnabled(
      _desiredMicEnabled,
    );
    _isMicEnabled =
        room.localParticipant?.isMicrophoneEnabled() ?? _desiredMicEnabled;
    if (_desiredMicEnabled) {
      debugPrint(
        'LiveKit: local mic enabled. publicationSid: ${publication?.sid ?? _firstPublicationSid(room.localParticipant?.audioTrackPublications) ?? 'none'}',
      );
    }
    _logLocalParticipantState(room, context: reason);
    await _subscribeRemoteAudioPublications(room, reason: reason);
    _logRemoteAudioState(room, reason: reason);
  }

  Future<void> _configureAudioOutput(
      Room room, {
        required String reason,
      }) async {
    try {
      await room.setSpeakerOn(true);
      debugPrint(
        'LiveKit audio output configured for speakerphone. reason: $reason',
      );
    } catch (error) {
      debugPrint('LiveKit speakerphone configuration failed ($reason): $error');
    }
  }

  Future<void> _ensureAudioPlaybackStarted(
      Room room, {
        required String reason,
      }) async {
    if (room.canPlaybackAudio) {
      debugPrint(
        'LiveKit remote audio playback already available. reason: $reason',
      );
      return;
    }

    try {
      await room.startAudio();
      debugPrint(
        'LiveKit remote audio playback start requested. reason: $reason',
      );
    } catch (error, stackTrace) {
      debugPrint(
        'LiveKit remote audio playback start failed ($reason): $error',
      );
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _subscribeRemoteAudioPublications(
      Room room, {
        required String reason,
      }) async {
    for (final participant in room.remoteParticipants.values) {
      for (final publication in participant.audioTrackPublications) {
        if (!publication.subscriptionAllowed) {
          debugPrint(
            'LiveKit remote audio subscription not allowed. participant: ${_participantLabel(participant)}, '
                'trackSid: ${publication.sid}, reason: $reason',
          );
          continue;
        }
        if (publication.subscribed) {
          debugPrint(
            'LiveKit remote audio already subscribed. participant: ${_participantLabel(participant)}, '
                'trackSid: ${publication.sid}, muted: ${publication.muted}, reason: $reason',
          );
          continue;
        }
        try {
          await publication.subscribe();
          debugPrint(
            'LiveKit remote audio subscribe requested. participant: ${_participantLabel(participant)}, '
                'trackSid: ${publication.sid}, reason: $reason',
          );
        } catch (error, stackTrace) {
          debugPrint(
            'LiveKit remote audio subscribe request failed. participant: ${_participantLabel(participant)}, '
                'trackSid: ${publication.sid}, reason: $reason, error: $error',
          );
          debugPrintStack(stackTrace: stackTrace);
        }
      }
    }
  }

  void _setStatus(LiveKitRoomStatus value) {
    if (_status != value) {
      debugPrint('LiveKit status changed: ${_status.name} -> ${value.name}');
    }
    _status = value;
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  String _participantLabel(Participant participant) {
    final name = participant.name.trim();
    if (name.isNotEmpty) return name;

    final identity = participant.identity.trim();
    if (identity.isNotEmpty) return identity;

    return participant.sid;
  }

  void _logLocalParticipantState(Room room, {required String context}) {
    final participant = room.localParticipant;
    if (participant == null) {
      debugPrint('LiveKit local participant unavailable. context: $context');
      return;
    }

    final audioPublication = participant.audioTrackPublications.isEmpty
        ? null
        : participant.audioTrackPublications.first;
    debugPrint(
      'LiveKit: local participant identity: ${participant.identity}, name: ${participant.name}',
    );
    debugPrint(
      'LiveKit local audio state. context: $context, '
          'micEnabled: ${participant.isMicrophoneEnabled()}, '
          'audioPublications: ${participant.audioTrackPublications.length}, '
          'publishedSid: ${audioPublication?.sid ?? 'none'}, '
          'muted: ${audioPublication?.muted ?? true}',
    );
  }

  void _logRemoteAudioState(Room room, {required String reason}) {
    debugPrint(
      'LiveKit remote audio state snapshot. participants: ${room.remoteParticipants.length}, reason: $reason',
    );
    for (final participant in room.remoteParticipants.values) {
      _logParticipantAudioPublications(participant, reason: reason);
    }
  }

  String? _firstPublicationSid(List<TrackPublication<Track>>? publications) {
    if (publications == null || publications.isEmpty) {
      return null;
    }
    return publications.first.sid;
  }

  void _logParticipantAudioPublications(
      RemoteParticipant participant, {
        required String reason,
      }) {
    final publications = participant.audioTrackPublications;
    if (publications.isEmpty) {
      debugPrint(
        'LiveKit remote audio unavailable. participant: ${_participantLabel(participant)}, reason: $reason',
      );
      return;
    }

    for (final publication in publications) {
      debugPrint(
        'LiveKit remote audio publication. participant: ${_participantLabel(participant)}, '
            'trackSid: ${publication.sid}, subscribed: ${publication.subscribed}, '
            'subscriptionAllowed: ${publication.subscriptionAllowed}, muted: ${publication.muted}, reason: $reason',
      );
    }
  }

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(_tearDownRoom(disconnectFromServer: true));
    super.dispose();
  }
}
