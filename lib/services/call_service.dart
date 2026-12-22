import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'firebase_service.dart';

enum CallPhase { idle, outgoingRinging, incomingRinging, connected, ended }

/// 100% FREE Privacy-Masked In-App Audio Calling Service.
/// Uses WebRTC peer-to-peer audio (free Google STUN servers) with REAL-TIME
/// Cloud Firestore signaling snapshots (zero polling delay, zero PHP, zero phone numbers!).
class CallService extends ChangeNotifier {
  final FirebaseService firebase;
  final AudioPlayer _player = AudioPlayer();

  CallPhase phase = CallPhase.idle;
  String? activeCallDocId;
  String peerName = '';
  String orderRef = '';
  String role = 'customer';
  bool muted = false;
  bool speakerOn = true;
  int durationSec = 0;
  String statusNote = '';

  RTCPeerConnection? _pc;
  MediaStream? _localStream;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _incomingSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _callSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _candSub;
  Timer? _clockTimer;

  CallService(this.firebase);

  Future<void> _startRing() async {
    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.play(AssetSource('audio/ringtone.wav'), volume: 0.9);
    } catch (_) {}
  }

  Future<void> _stopRing() async {
    try {
      await _player.stop();
    } catch (_) {}
  }

  void _startClock() {
    _clockTimer?.cancel();
    durationSec = 0;
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      durationSec++;
      notifyListeners();
    });
  }

  /// Listen in real time for incoming WebRTC calls via Cloud Firestore snapshots!
  void startIncomingListener({required String userRole}) {
    role = userRole;
    _incomingSub?.cancel();
    final uid = firebase.uid;
    if (!firebase.ready || uid == null) return;

    _incomingSub = firebase.db
        .collection('calls')
        .where('calleeId', isEqualTo: uid)
        .where('status', isEqualTo: 'ringing')
        .snapshots()
        .listen((snap) async {
      if (snap.docs.isEmpty || phase != CallPhase.idle) return;
      final doc = snap.docs.first;
      final d = doc.data();
      activeCallDocId = doc.id;
      peerName = (d['callerName'] ?? 'FreshDrop Call').toString();
      orderRef = (d['orderRef'] ?? '').toString();
      phase = CallPhase.incomingRinging;
      statusNote = 'Incoming encrypted call (number hidden)...';
      await _startRing();
      notifyListeners();
    });
  }

  void stopIncomingListener() {
    _incomingSub?.cancel();
    _incomingSub = null;
  }

  Future<RTCPeerConnection> _createPc(String? callDocId) async {
    final pc = await createPeerConnection({
      'iceServers': [
        {'urls': 'stun:stun.l.google.com:19302'},
        {'urls': 'stun:stun1.l.google.com:19302'},
      ],
    });
    _localStream = await navigator.mediaDevices.getUserMedia({'audio': true, 'video': false});
    for (final track in _localStream!.getAudioTracks()) {
      await pc.addTrack(track, _localStream!);
    }
    pc.onIceCandidate = (cand) {
      if (callDocId != null && firebase.ready && cand.candidate != null) {
        firebase.db.collection('calls').doc(callDocId).collection('candidates').add({
          'from': role,
          'candidate': cand.candidate,
          'sdpMid': cand.sdpMid,
          'sdpMLineIndex': cand.sdpMLineIndex,
        });
      }
    };
    return pc;
  }

  void _watchCall(String callDocId, {required bool isCaller}) {
    _callSub?.cancel();
    _candSub?.cancel();
    _callSub = firebase.db.collection('calls').doc(callDocId).snapshots().listen((snap) async {
      final d = snap.data();
      if (d == null) return;
      final st = (d['status'] ?? '').toString();
      if (isCaller && st == 'accepted' && phase == CallPhase.outgoingRinging) {
        final ans = d['answer'] as Map<String, dynamic>?;
        if (ans != null && _pc != null) {
          await _pc!.setRemoteDescription(
            RTCSessionDescription(ans['sdp'].toString(), ans['type'].toString()),
          );
        }
        await _stopRing();
        phase = CallPhase.connected;
        statusNote = 'Encrypted private audio connected';
        _startClock();
        notifyListeners();
      } else if (st == 'rejected' || st == 'ended' || st == 'missed') {
        await _cleanup(statusMessage: st == 'rejected' ? 'Call declined' : 'Call ended');
      }
    });

    final wantFrom = isCaller ? 'callee' : 'caller';
    _candSub = firebase.db
        .collection('calls')
        .doc(callDocId)
        .collection('candidates')
        .where('from', isEqualTo: wantFrom)
        .snapshots()
        .listen((snap) async {
      for (final ch in snap.docChanges) {
        if (ch.type != DocumentChangeType.added || _pc == null) continue;
        final m = ch.doc.data();
        if (m == null) continue;
        try {
          await _pc!.addCandidate(RTCIceCandidate(
            m['candidate']?.toString(),
            m['sdpMid']?.toString(),
            (m['sdpMLineIndex'] as num?)?.toInt(),
          ));
        } catch (_) {}
      }
    });
  }

  /// Start a privacy-masked WebRTC audio call over Cloud Firestore (instant demo ring if offline).
  Future<void> startCall({
    required String targetName,
    required String referenceLabel,
    required String kind,
    required int targetRefId,
    required String callerRole,
    String? calleeUid,
  }) async {
    if (phase != CallPhase.idle) return;
    role = callerRole;
    peerName = targetName;
    orderRef = referenceLabel;
    muted = false;
    speakerOn = true;
    phase = CallPhase.outgoingRinging;
    statusNote = 'Ringing securely (number hidden)...';
    await _startRing();
    notifyListeners();

    if (firebase.ready && firebase.uid != null && calleeUid != null && calleeUid.isNotEmpty) {
      try {
        final callRef = firebase.db.collection('calls').doc();
        activeCallDocId = callRef.id;
        _pc = await _createPc(callRef.id);
        final offer = await _pc!.createOffer({'offerToReceiveAudio': true});
        await _pc!.setLocalDescription(offer);
        await callRef.set({
          'orderKind': kind,
          'refId': targetRefId,
          'orderRef': referenceLabel,
          'callerId': firebase.uid,
          'callerName': callerRole == 'rider' ? 'Delivery Partner' : 'Customer',
          'calleeId': calleeUid,
          'status': 'ringing',
          'offer': {'sdp': offer.sdp, 'type': offer.type},
          'createdAt': FieldValue.serverTimestamp(),
        });
        _watchCall(callRef.id, isCaller: true);
        await firebase.recordCallAudit(
          refLabel: referenceLabel,
          summary: '$callerRole called $targetName · Numbers Masked',
        );
        return;
      } catch (_) {}
    }

    // Demo Mode interactive ringing preview
    Future.delayed(const Duration(seconds: 3), () async {
      if (phase == CallPhase.outgoingRinging && activeCallDocId == null) {
        await _stopRing();
        phase = CallPhase.connected;
        statusNote = 'Demo Private Audio Call Active (No Phone Shared)';
        _startClock();
        notifyListeners();
      }
    });
  }

  Future<void> triggerDemoIncomingCall({required String fromName, required String refLabel}) async {
    if (phase != CallPhase.idle) return;
    peerName = fromName;
    orderRef = refLabel;
    phase = CallPhase.incomingRinging;
    statusNote = 'Incoming masked call (Phone number hidden)';
    await _startRing();
    notifyListeners();
  }

  Future<void> acceptIncoming() async {
    if (phase != CallPhase.incomingRinging) return;
    await _stopRing();
    final docId = activeCallDocId;
    if (firebase.ready && docId != null) {
      try {
        final snap = await firebase.db.collection('calls').doc(docId).get();
        final offer = snap.data()?['offer'] as Map<String, dynamic>?;
        _pc = await _createPc(docId);
        if (offer != null) {
          await _pc!.setRemoteDescription(
            RTCSessionDescription(offer['sdp'].toString(), offer['type'].toString()),
          );
        }
        final answer = await _pc!.createAnswer();
        await _pc!.setLocalDescription(answer);
        await firebase.db.collection('calls').doc(docId).update({
          'status': 'accepted',
          'answer': {'sdp': answer.sdp, 'type': answer.type},
          'answeredAt': FieldValue.serverTimestamp(),
        });
        _watchCall(docId, isCaller: false);
      } catch (_) {}
    }
    phase = CallPhase.connected;
    statusNote = 'Encrypted private audio connected';
    _startClock();
    notifyListeners();
  }

  Future<void> rejectOrEnd() async {
    final wasIncoming = phase == CallPhase.incomingRinging;
    final docId = activeCallDocId;
    await _cleanup(statusMessage: wasIncoming ? 'Call declined' : 'Call ended');
    if (firebase.ready && docId != null) {
      try {
        await firebase.db.collection('calls').doc(docId).update({
          'status': wasIncoming ? 'rejected' : 'ended',
          'endedAt': FieldValue.serverTimestamp(),
          'durationSec': durationSec,
        });
      } catch (_) {}
    }
  }

  void toggleMute() {
    muted = !muted;
    _localStream?.getAudioTracks().forEach((t) => t.enabled = !muted);
    notifyListeners();
  }

  void toggleSpeaker() {
    speakerOn = !speakerOn;
    if (!kIsWeb) Helper.setSpeakerphoneOn(speakerOn);
    notifyListeners();
  }

  String get formattedDuration {
    final m = (durationSec ~/ 60).toString().padLeft(2, '0');
    final s = (durationSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _cleanup({String statusMessage = ''}) async {
    await _stopRing();
    _clockTimer?.cancel();
    _callSub?.cancel();
    _candSub?.cancel();
    try {
      _localStream?.getTracks().forEach((t) => t.stop());
      await _localStream?.dispose();
      await _pc?.close();
    } catch (_) {}
    _localStream = null;
    _pc = null;
    activeCallDocId = null;
    statusNote = statusMessage;
    phase = CallPhase.idle;
    notifyListeners();
  }

  @override
  void dispose() {
    _incomingSub?.cancel();
    _callSub?.cancel();
    _candSub?.cancel();
    _clockTimer?.cancel();
    _player.dispose();
    super.dispose();
  }
}
