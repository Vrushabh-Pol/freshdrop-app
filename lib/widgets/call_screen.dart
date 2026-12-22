import 'package:material_ui/material_ui.dart';
import '../core/app_state.dart';
import '../core/theme.dart';
import '../services/call_service.dart';

/// Fullscreen Privacy-Masked In-App Call Overlay (Outgoing Ring, Incoming Ring, Active WebRTC Audio).
/// ZERO phone numbers are displayed or shared!
class CallOverlay extends StatelessWidget {
  final CallService calls;
  const CallOverlay({super.key, required this.calls});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: calls,
      builder: (context, _) {
        if (calls.phase == CallPhase.idle) return const SizedBox.shrink();
        final isIncoming = calls.phase == CallPhase.incomingRinging;
        final isConnected = calls.phase == CallPhase.connected;

        return Material(
          color: Colors.transparent,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF001C45), Color(0xFF004C9E), Color(0xFF007FFD)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.verified_user_rounded, color: FDColors.yellow, size: 16),
                          SizedBox(width: 6),
                          Text(
                            'Privacy Protected · Phone Number Hidden',
                            style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 118,
                      height: 118,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.16),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.45), width: 3),
                      ),
                      child: const Icon(Icons.person_rounded, size: 64, color: Colors.white),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      calls.peerName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      calls.orderRef,
                      style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isConnected ? calls.formattedDuration : calls.statusNote,
                      style: TextStyle(
                        color: isConnected ? FDColors.yellow : Colors.white,
                        fontSize: isConnected ? 28 : 15,
                        fontWeight: isConnected ? FontWeight.w800 : FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    if (isIncoming)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _RoundAction(
                            icon: Icons.call_end_rounded,
                            label: 'Decline',
                            color: FDColors.red,
                            onTap: calls.rejectOrEnd,
                          ),
                          _RoundAction(
                            icon: Icons.call_rounded,
                            label: 'Accept',
                            color: FDColors.green,
                            onTap: calls.acceptIncoming,
                          ),
                        ],
                      )
                    else
                      Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _RoundAction(
                                icon: calls.muted ? Icons.mic_off_rounded : Icons.mic_rounded,
                                label: calls.muted ? 'Unmute' : 'Mute',
                                color: calls.muted ? FDColors.yellow : Colors.white24,
                                iconColor: calls.muted ? FDColors.ink : Colors.white,
                                onTap: calls.toggleMute,
                              ),
                              _RoundAction(
                                icon: calls.speakerOn ? Icons.volume_up_rounded : Icons.hearing_rounded,
                                label: calls.speakerOn ? 'Speaker' : 'Earpiece',
                                color: calls.speakerOn ? Colors.white : Colors.white24,
                                iconColor: calls.speakerOn ? FDColors.navy : Colors.white,
                                onTap: calls.toggleSpeaker,
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),
                          _RoundAction(
                            icon: Icons.call_end_rounded,
                            label: 'End Call',
                            color: FDColors.red,
                            size: 72,
                            onTap: calls.rejectOrEnd,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RoundAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color iconColor;
  final double size;
  final VoidCallback onTap;

  const _RoundAction({
    required this.icon,
    required this.label,
    required this.color,
    this.iconColor = Colors.white,
    this.size = 64,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: size * 0.45),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

/// Privacy-Masked In-App Chat Bottom Sheet (auto-redacts any typed phone number!).
void showMaskedChatSheet({
  required BuildContext context,
  required AppState state,
  required String chatKey,
  required String peerName,
  required String myRole, // customer | rider
}) {
  final ctrl = TextEditingController();
  final quick = myRole == 'rider'
      ? ['I am at the gate', 'Please bring empty jars', 'Arriving in 3 mins']
      : ['Please leave at security', 'Don\'t ring bell', 'Coming down now'];

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => AnimatedBuilder(
      animation: state,
      builder: (_, _) {
        final msgs = state.chats[chatKey] ?? [];
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            height: MediaQuery.of(ctx).size.height * 0.68,
            decoration: BoxDecoration(
              color: Theme.of(ctx).cardColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 10, 10),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Color(0xFFE8F2FF),
                        child: Icon(Icons.lock_rounded, color: FDColors.blue, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(peerName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                            const Text('Phone numbers auto-hidden for privacy', style: TextStyle(fontSize: 11.5, color: FDColors.muted)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.call_rounded, color: FDColors.green),
                        onPressed: () {
                          Navigator.pop(ctx);
                          state.calls.startCall(
                            targetName: peerName,
                            referenceLabel: chatKey.toUpperCase(),
                            kind: chatKey.startsWith('tanker') ? 'tanker' : 'order',
                            targetRefId: int.tryParse(chatKey.split(':').last) ?? 1,
                            callerRole: myRole,
                          );
                        },
                      ),
                      IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: msgs.length,
                    itemBuilder: (_, i) {
                      final m = msgs[i];
                      final mine = m.sender == myRole;
                      return Align(
                        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                          constraints: const BoxConstraints(maxWidth: 260),
                          decoration: BoxDecoration(
                            color: mine ? FDColors.blue : FDColors.soft,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            m.text,
                            style: TextStyle(color: mine ? Colors.white : FDColors.ink, fontSize: 13.5),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    itemCount: quick.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => ActionChip(
                      label: Text(quick[i], style: const TextStyle(fontSize: 11.5)),
                      onPressed: () => state.sendChat(chatKey, myRole, quick[i]),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ctrl,
                          decoration: const InputDecoration(hintText: 'Type message...'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        style: IconButton.styleFrom(backgroundColor: FDColors.blue),
                        icon: const Icon(Icons.send_rounded, color: Colors.white),
                        onPressed: () {
                          final txt = ctrl.text.trim();
                          if (txt.isEmpty) return;
                          state.sendChat(chatKey, myRole, txt);
                          ctrl.clear();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
