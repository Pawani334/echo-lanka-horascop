// ignore_for_file: use_build_context_synchronously
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'i18n.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// CONTENT FILTER — blocks sexual, political, phone numbers, links, 18+ content
// ═══════════════════════════════════════════════════════════════════════════════
class _ContentFilter {
  // Blocked patterns — extend as needed
  static final List<RegExp> _patterns = [
    // Phone numbers (Sri Lanka, India, international)
    RegExp(r'(\+?94|0)?[0-9\s\-]{9,15}', caseSensitive: false),
    // URLs / links
    RegExp(r'https?://|www\.|\.com|\.lk|\.net|\.org|bit\.ly|t\.me|wa\.me',
        caseSensitive: false),
    // Sexually explicit keywords (Sinhala transliteration + English)
    RegExp(
        r'\b(sex|porn|nude|naked|xxx|fuck|dick|pussy|ass\b|bitch|slut|whore|hentai|කෙල්ල|කාන්ත|ගෑනි\s*ගන්|ගෑනි\s*හොයන|රාත්‍රී\s*සේවා|night\s*service|call\s*girl|escort)\b',
        caseSensitive: false),
    // 18+ / adult services
    RegExp(r'\b(adult|18\+|only fans|onlyfans|massage\s*service|body\s*massage)\b',
        caseSensitive: false),
    // Political keywords (Sri Lanka parties + general)
    RegExp(
        r'\b(ශ්‍රී\s*ල\s*නිප|යෝජනා|ජාතික\s*ජනශක්ති|රනිල්|mahinda|sirisena|wickremesinghe|rajapaksa|anura\s*kumara|election|vote\s*for|parliament|mpp|slpp|slpfa|npp|jvp\s*party)\b',
        caseSensitive: false),
    // Hate speech / slurs (generic)
    RegExp(r'\b(kill|murder|terrorist|bomb|suicide|hang yourself|die)\b',
        caseSensitive: false),
    // Spam patterns
    RegExp(r'(buy\s*now|click\s*here|earn\s*money|investment\s*opportunity|කාලය\s*නාස්ති)',
        caseSensitive: false),
  ];

  static bool isBlocked(String text) {
    final t = text.trim();
    if (t.isEmpty) return false;
    for (final p in _patterns) {
      if (p.hasMatch(t)) return true;
    }
    return false;
  }

  static String reason(AppLang l) {
    return l == AppLang.si
        ? '⚠️ ඔබේ පණිවිඩය ලිංගික, දේශපාලන, දූරකථන අංක, සබැඳි (links) හෝ 18+ අන්තර්ගතය ඇතුළත් නිසා යැවිය නොහැකිය.'
        : l == AppLang.ta
            ? '⚠️ உங்கள் செய்தியில் பாலியல், அரசியல், தொலைபேசி எண்கள், இணைப்புகள் அல்லது 18+ உள்ளடக்கம் உள்ளது.'
            : '⚠️ Your message was blocked: sexual, political, phone numbers, links, or 18+ content is not allowed.';
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// ONLINE PRESENCE MANAGER
// ═══════════════════════════════════════════════════════════════════════════════
class _PresenceManager {
  static Timer? _timer;
  static const _col = 'chat_presence';

  static void startHeartbeat(String uid, String displayName, String avatar) {
    _update(uid, displayName, avatar);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      _update(uid, displayName, avatar);
    });
  }

  static void stopHeartbeat(String uid) {
    _timer?.cancel();
    FirebaseFirestore.instance.collection(_col).doc(uid).update({
      'online': false,
      'lastSeen': FieldValue.serverTimestamp(),
    }).catchError((_) {});
  }

  static void _update(String uid, String displayName, String avatar) {
    FirebaseFirestore.instance.collection(_col).doc(uid).set({
      'uid': uid,
      'displayName': displayName,
      'avatar': avatar,
      'online': true,
      'lastSeen': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true)).catchError((_) {});
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// USER PROFILE MODEL
// ═══════════════════════════════════════════════════════════════════════════════
class ChatUserProfile {
  final String uid;
  final String displayName;
  final String avatar;    // emoji
  final String bio;
  final String lagna;     // rashi name
  final bool online;

  const ChatUserProfile({
    required this.uid,
    required this.displayName,
    required this.avatar,
    required this.bio,
    required this.lagna,
    required this.online,
  });

  factory ChatUserProfile.fromMap(Map<String, dynamic> m) => ChatUserProfile(
        uid: m['uid'] as String? ?? '',
        displayName: m['displayName'] as String? ?? 'User',
        avatar: m['avatar'] as String? ?? '🪐',
        bio: m['bio'] as String? ?? '',
        lagna: m['lagna'] as String? ?? '',
        online: m['online'] as bool? ?? false,
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'displayName': displayName,
        'avatar': avatar,
        'bio': bio,
        'lagna': lagna,
        'online': online,
      };
}

// ═══════════════════════════════════════════════════════════════════════════════
// MAIN COMMUNITY CHAT VIEW
// ═══════════════════════════════════════════════════════════════════════════════
class CommunityChatView extends StatefulWidget {
  final AppLang lang;
  final User user;    // only logged-in users can chat

  const CommunityChatView({super.key, required this.lang, required this.user});

  @override
  State<CommunityChatView> createState() => _CommunityChatViewState();
}

class _CommunityChatViewState extends State<CommunityChatView>
    with TickerProviderStateMixin {
  late TabController _tabCtrl;
  ChatUserProfile? _myProfile;
  List<ChatUserProfile> _onlineUsers = [];
  List<String> _blockedUids = [];
  StreamSubscription? _presenceSub;
  bool _profileLoaded = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _loadMyProfile();
    _listenOnlineUsers();
    _loadBlockedList();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _presenceSub?.cancel();
    _PresenceManager.stopHeartbeat(widget.user.uid);
    super.dispose();
  }

  Future<void> _loadMyProfile() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('chat_profiles')
          .doc(widget.user.uid)
          .get()
          .timeout(const Duration(seconds: 5));

      ChatUserProfile profile;
      if (doc.exists && doc.data() != null) {
        profile = ChatUserProfile.fromMap(doc.data()!);
      } else {
        // Create default profile from Google Auth
        final name = widget.user.displayName ?? widget.user.email?.split('@').first ?? 'User';
        profile = ChatUserProfile(
          uid: widget.user.uid,
          displayName: name.length > 20 ? name.substring(0, 20) : name,
          avatar: '🪐',
          bio: '',
          lagna: '',
          online: true,
        );
        await FirebaseFirestore.instance
            .collection('chat_profiles')
            .doc(widget.user.uid)
            .set(profile.toMap());
      }

      if (mounted) setState(() { _myProfile = profile; _profileLoaded = true; });
      _PresenceManager.startHeartbeat(profile.uid, profile.displayName, profile.avatar);
    } catch (_) {
      if (mounted) setState(() => _profileLoaded = true);
    }
  }

  void _listenOnlineUsers() {
    _presenceSub = FirebaseFirestore.instance
        .collection('chat_presence')
        .where('online', isEqualTo: true)
        .snapshots()
        .listen((snap) {
      if (!mounted) return;
      final users = snap.docs
          .map((d) => ChatUserProfile.fromMap(d.data()))
          .where((u) => u.uid != widget.user.uid)
          .toList();
      setState(() => _onlineUsers = users);
    });
  }

  Future<void> _loadBlockedList() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('chat_blocks')
          .doc(widget.user.uid)
          .get();
      if (doc.exists) {
        final list = (doc.data()?['blocked'] as List?)?.cast<String>() ?? [];
        if (mounted) setState(() => _blockedUids = list);
      }
    } catch (_) {}
  }

  Future<void> _blockUser(String targetUid) async {
    final updated = [..._blockedUids, targetUid];
    setState(() => _blockedUids = updated);
    await FirebaseFirestore.instance
        .collection('chat_blocks')
        .doc(widget.user.uid)
        .set({'blocked': updated}, SetOptions(merge: true));
  }

  Future<void> _unblockUser(String targetUid) async {
    final updated = _blockedUids.where((u) => u != targetUid).toList();
    setState(() => _blockedUids = updated);
    await FirebaseFirestore.instance
        .collection('chat_blocks')
        .doc(widget.user.uid)
        .set({'blocked': updated}, SetOptions(merge: true));
  }

  void _openPrivateChat(ChatUserProfile other) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _PrivateChatScreen(
        lang: widget.lang,
        myProfile: _myProfile!,
        otherProfile: other,
        isBlocked: _blockedUids.contains(other.uid),
        onBlock: () => _blockUser(other.uid),
        onUnblock: () => _unblockUser(other.uid),
      ),
    ));
  }

  void _openEditProfile() {
    if (_myProfile == null) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _EditProfileScreen(
        lang: widget.lang,
        profile: _myProfile!,
        onSaved: (updated) async {
          await FirebaseFirestore.instance
              .collection('chat_profiles')
              .doc(widget.user.uid)
              .set(updated.toMap(), SetOptions(merge: true));
          setState(() => _myProfile = updated);
          _PresenceManager.startHeartbeat(updated.uid, updated.displayName, updated.avatar);
        },
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    if (!_profileLoaded) {
      return const Center(child: CircularProgressIndicator());
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xD1101730),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x47F5C451)),
      ),
      child: Column(
        children: [
          // ── Header ────────────────────────────────────────────────
          _buildHeader(l),
          // ── Tab Bar ───────────────────────────────────────────────
          Container(
            color: const Color(0xFF0A1229),
            child: TabBar(
              controller: _tabCtrl,
              indicatorColor: const Color(0xFFF5C451),
              labelColor: const Color(0xFFFDE68A),
              unselectedLabelColor: const Color(0xFF64748B),
              tabs: [
                Tab(
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.forum, size: 15),
                    const SizedBox(width: 5),
                    Text(l == AppLang.si ? 'පොදු' : l == AppLang.ta ? 'பொது' : 'Public',
                        style: const TextStyle(fontSize: 12.5)),
                  ]),
                ),
                Tab(
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.people, size: 15),
                    const SizedBox(width: 5),
                    Text(l == AppLang.si ? 'ඔන්ලයින්' : l == AppLang.ta ? 'ஆன்லைன்' : 'Online',
                        style: const TextStyle(fontSize: 12.5)),
                    const SizedBox(width: 4),
                    if (_onlineUsers.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: const Color(0xFF34D399),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text('${_onlineUsers.length}',
                            style: const TextStyle(fontSize: 10, color: Colors.black, fontWeight: FontWeight.bold)),
                      ),
                  ]),
                ),
                Tab(
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.block, size: 15),
                    const SizedBox(width: 5),
                    Text(l == AppLang.si ? 'බ්ලොක්' : l == AppLang.ta ? 'தடுத்தவர்' : 'Blocked',
                        style: const TextStyle(fontSize: 12.5)),
                  ]),
                ),
              ],
            ),
          ),
          // ── Tab Content ───────────────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                // Public chat room
                _myProfile != null
                    ? _PublicChatRoom(
                        lang: l,
                        myProfile: _myProfile!,
                        blockedUids: _blockedUids,
                        onBlockUser: _blockUser,
                      )
                    : const Center(child: Text('Loading...')),
                // Online users list
                _buildOnlineUsersList(l),
                // Blocked users management
                _buildBlockedList(l),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(AppLang l) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A2550), Color(0xFF0F1935)],
        ),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
      ),
      child: Row(
        children: [
          const Text('💬', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l == AppLang.si
                      ? 'ජ්‍යෝතිෂ් කතාබහ ශාලාව'
                      : l == AppLang.ta
                          ? 'ஜோதிட அரட்டை அரங்கம்'
                          : 'Astrology Community Chat',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                ),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(color: Color(0xFF34D399), shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${_onlineUsers.length + 1} ${l == AppLang.si ? 'ඔන්ලයින්' : l == AppLang.ta ? 'ஆன்லைன்' : 'online'}',
                      style: const TextStyle(fontSize: 11.5, color: Color(0xFF34D399)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_myProfile != null)
            GestureDetector(
              onTap: _openEditProfile,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0x33F5C451),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0x60F5C451)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_myProfile!.avatar, style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 6),
                    Text(
                      _myProfile!.displayName.length > 10
                          ? '${_myProfile!.displayName.substring(0, 10)}…'
                          : _myProfile!.displayName,
                      style: const TextStyle(fontSize: 12, color: Color(0xFFFDE68A)),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.edit, size: 12, color: Color(0xFF94A3B8)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOnlineUsersList(AppLang l) {
    if (_onlineUsers.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🌙', style: TextStyle(fontSize: 42)),
            const SizedBox(height: 10),
            Text(
              l == AppLang.si
                  ? 'දැනට වෙනත් ඔන්ලයින් සාමාජිකයන් නෙමෙයි'
                  : l == AppLang.ta
                      ? 'தற்போது வேறு ஆன்லைன் உறுப்பினர்கள் இல்லை'
                      : 'No other members online right now',
              style: const TextStyle(color: Color(0xFF64748B)),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _onlineUsers.length,
      itemBuilder: (ctx, i) {
        final u = _onlineUsers[i];
        final isBlocked = _blockedUids.contains(u.uid);
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0x0AFFFFFF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isBlocked ? const Color(0x44FB7185) : const Color(0x22FFFFFF)),
          ),
          child: Row(
            children: [
              Stack(
                children: [
                  Text(u.avatar, style: const TextStyle(fontSize: 28)),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: isBlocked ? const Color(0xFFFB7185) : const Color(0xFF34D399),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF0A1229), width: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(u.displayName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                    if (u.lagna.isNotEmpty)
                      Text('⭐ ${u.lagna}', style: const TextStyle(fontSize: 11.5, color: Color(0xFFF5C451))),
                    if (u.bio.isNotEmpty)
                      Text(u.bio, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8))),
                  ],
                ),
              ),
              if (!isBlocked)
                ElevatedButton.icon(
                  onPressed: () => _openPrivateChat(u),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E40AF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    minimumSize: Size.zero,
                  ),
                  icon: const Icon(Icons.chat, size: 13),
                  label: Text(l == AppLang.si ? 'Chat' : 'Chat',
                      style: const TextStyle(fontSize: 12)),
                )
              else
                TextButton(
                  onPressed: () => _unblockUser(u.uid),
                  child: Text(
                    l == AppLang.si ? 'Unblock' : 'Unblock',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF34D399)),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBlockedList(AppLang l) {
    if (_blockedUids.isEmpty) {
      return Center(
        child: Text(
          l == AppLang.si ? 'ඔබ කිසිවෙකු block කර නෑ' : l == AppLang.ta ? 'யாரையும் தடுக்கவில்லை' : 'You haven\'t blocked anyone',
          style: const TextStyle(color: Color(0xFF64748B)),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _blockedUids.length,
      itemBuilder: (ctx, i) {
        final uid = _blockedUids[i];
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance.collection('chat_profiles').doc(uid).get(),
          builder: (ctx, snap) {
            final name = snap.hasData && snap.data!.exists
                ? (snap.data!.data() as Map<String, dynamic>?)?['displayName'] as String? ?? uid
                : uid;
            final avatar = snap.hasData && snap.data!.exists
                ? (snap.data!.data() as Map<String, dynamic>?)?['avatar'] as String? ?? '🚫'
                : '🚫';
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0x0AFFFFFF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0x44FB7185)),
              ),
              child: Row(
                children: [
                  Text(avatar, style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  TextButton(
                    onPressed: () => _unblockUser(uid),
                    style: TextButton.styleFrom(foregroundColor: const Color(0xFF34D399)),
                    child: Text(l == AppLang.si ? 'Unblock' : 'Unblock'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// PUBLIC CHAT ROOM
// ═══════════════════════════════════════════════════════════════════════════════
class _PublicChatRoom extends StatefulWidget {
  final AppLang lang;
  final ChatUserProfile myProfile;
  final List<String> blockedUids;
  final Future<void> Function(String uid) onBlockUser;

  const _PublicChatRoom({
    required this.lang,
    required this.myProfile,
    required this.blockedUids,
    required this.onBlockUser,
  });

  @override
  State<_PublicChatRoom> createState() => _PublicChatRoomState();
}

class _PublicChatRoomState extends State<_PublicChatRoom> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _sending = false;
  String? _errorMsg;

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    final l = widget.lang;

    // Content filter
    if (_ContentFilter.isBlocked(text)) {
      setState(() => _errorMsg = _ContentFilter.reason(l));
      return;
    }

    setState(() { _sending = true; _errorMsg = null; });
    try {
      await FirebaseFirestore.instance.collection('public_chat').add({
        'uid': widget.myProfile.uid,
        'displayName': widget.myProfile.displayName,
        'avatar': widget.myProfile.avatar,
        'lagna': widget.myProfile.lagna,
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _msgCtrl.clear();
      // Scroll to bottom after send
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollCtrl.hasClients) {
          _scrollCtrl.animateTo(
            _scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    } catch (_) {
      setState(() => _errorMsg = 'Failed to send. Check your connection.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _showUserOptions(BuildContext ctx, Map<String, dynamic> msg) {
    final l = widget.lang;
    final uid = msg['uid'] as String? ?? '';
    if (uid == widget.myProfile.uid) return; // own messages — no options

    showModalBottomSheet(
      context: ctx,
      backgroundColor: const Color(0xFF131C3D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(width: 36, height: 4, decoration: BoxDecoration(color: const Color(0x44FFFFFF), borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 14),
            ListTile(
              leading: const Icon(Icons.chat, color: Color(0xFF38BDF8)),
              title: Text(l == AppLang.si ? 'Private Chat' : 'Private Chat'),
              onTap: () {
                Navigator.pop(ctx);
                // Find the user profile and open private chat
                final other = ChatUserProfile(
                  uid: uid,
                  displayName: msg['displayName'] as String? ?? 'User',
                  avatar: msg['avatar'] as String? ?? '🪐',
                  bio: '',
                  lagna: msg['lagna'] as String? ?? '',
                  online: true,
                );
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => _PrivateChatScreen(
                    lang: l,
                    myProfile: widget.myProfile,
                    otherProfile: other,
                    isBlocked: widget.blockedUids.contains(uid),
                    onBlock: () => widget.onBlockUser(uid),
                    onUnblock: () {},
                  ),
                ));
              },
            ),
            ListTile(
              leading: const Icon(Icons.block, color: Color(0xFFFB7185)),
              title: Text(
                l == AppLang.si
                    ? '${msg['displayName']} Block කරන්න'
                    : 'Block ${msg['displayName']}',
                style: const TextStyle(color: Color(0xFFFB7185)),
              ),
              onTap: () {
                Navigator.pop(ctx);
                widget.onBlockUser(uid);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${msg['displayName']} blocked')),
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    return Column(
      children: [
        // Chat messages stream
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('public_chat')
                .orderBy('createdAt', descending: false)
                .limitToLast(100)
                .snapshots(),
            builder: (ctx, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snap.data?.docs ?? [];
              // Filter blocked users
              final visible = docs
                  .where((d) => !widget.blockedUids.contains((d.data() as Map<String, dynamic>)['uid']))
                  .toList();

              if (visible.isEmpty) {
                return Center(
                  child: Text(
                    l == AppLang.si
                        ? '🌟 ආශ්‍රිතයන් ජ්‍යෝතිෂ් ගැන කතා කිරීමට ආරම්භ කරන්න!'
                        : l == AppLang.ta
                            ? '🌟 ஜோதிடம் பற்றி உரையாட ஆரம்பியுங்கள்!'
                            : '🌟 Start the astrology conversation!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
                  ),
                );
              }

              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (_scrollCtrl.hasClients) {
                  _scrollCtrl.jumpTo(_scrollCtrl.position.maxScrollExtent);
                }
              });

              return ListView.builder(
                controller: _scrollCtrl,
                padding: const EdgeInsets.all(12),
                itemCount: visible.length,
                itemBuilder: (ctx, i) {
                  final data = visible[i].data() as Map<String, dynamic>;
                  final isMe = data['uid'] == widget.myProfile.uid;
                  final ts = data['createdAt'] as Timestamp?;
                  final timeStr = ts != null
                      ? '${ts.toDate().hour.toString().padLeft(2, '0')}:${ts.toDate().minute.toString().padLeft(2, '0')}'
                      : '';
                  return _buildMessageBubble(ctx, data, isMe, timeStr);
                },
              );
            },
          ),
        ),

        // Error banner
        if (_errorMsg != null)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0x33FB7185),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0x60FB7185)),
            ),
            child: Row(
              children: [
                Expanded(child: Text(_errorMsg!, style: const TextStyle(fontSize: 12, color: Color(0xFFFDA4AF)))),
                IconButton(
                  icon: const Icon(Icons.close, size: 16, color: Color(0xFFFDA4AF)),
                  onPressed: () => setState(() => _errorMsg = null),
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),

        // Message input row
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          decoration: const BoxDecoration(
            color: Color(0xFF0A1229),
            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(0), bottomRight: Radius.circular(0)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _msgCtrl,
                  maxLines: 1,
                  maxLength: 300,
                  decoration: InputDecoration(
                    hintText: l == AppLang.si
                        ? 'ජ්‍යෝතිෂ් ගැන ලියන්න... (links/18+/දේශපාලන හෝ දූරකථන අංක ඉඩ නෑ)'
                        : l == AppLang.ta
                            ? 'ஜோதிடம் பற்றி எழுதுங்கள்...'
                            : 'Write about astrology... (no links, 18+, politics or phone numbers)',
                    hintStyle: const TextStyle(fontSize: 11.5, color: Color(0x66FFFFFF)),
                    filled: true,
                    fillColor: const Color(0xBF070B19),
                    isDense: true,
                    counterText: '',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _sending ? null : _send,
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: _sending ? const Color(0x44F5C451) : const Color(0xFFF5C451),
                    shape: BoxShape.circle,
                  ),
                  child: _sending
                      ? const Padding(padding: EdgeInsets.all(10), child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF090D1E)))
                      : const Icon(Icons.send, color: Color(0xFF090D1E), size: 20),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMessageBubble(BuildContext ctx, Map<String, dynamic> data, bool isMe, String time) {
    final avatar = data['avatar'] as String? ?? '🪐';
    final name = data['displayName'] as String? ?? 'User';
    final text = data['text'] as String? ?? '';
    final lagna = data['lagna'] as String? ?? '';

    return GestureDetector(
      onLongPress: isMe ? null : () => _showUserOptions(ctx, data),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(ctx).size.width * 0.75),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isMe) ...[
                Text(avatar, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isMe ? const Color(0xFF1E3A8A) : const Color(0xFF1E293B),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(14),
                      topRight: const Radius.circular(14),
                      bottomLeft: Radius.circular(isMe ? 14 : 4),
                      bottomRight: Radius.circular(isMe ? 4 : 14),
                    ),
                    border: Border.all(
                      color: isMe ? const Color(0x44F5C451) : const Color(0x22FFFFFF),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      if (!isMe)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(name, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFFF5C451))),
                            if (lagna.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              Text('· $lagna', style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                            ],
                          ],
                        ),
                      if (!isMe) const SizedBox(height: 2),
                      Text(text, style: const TextStyle(fontSize: 13, height: 1.4)),
                      const SizedBox(height: 2),
                      Text(time, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
              ),
              if (isMe) const SizedBox(width: 6),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// PRIVATE CHAT SCREEN
// ═══════════════════════════════════════════════════════════════════════════════
class _PrivateChatScreen extends StatefulWidget {
  final AppLang lang;
  final ChatUserProfile myProfile;
  final ChatUserProfile otherProfile;
  final bool isBlocked;
  final VoidCallback onBlock;
  final VoidCallback onUnblock;

  const _PrivateChatScreen({
    required this.lang,
    required this.myProfile,
    required this.otherProfile,
    required this.isBlocked,
    required this.onBlock,
    required this.onUnblock,
  });

  @override
  State<_PrivateChatScreen> createState() => _PrivateChatScreenState();
}

class _PrivateChatScreenState extends State<_PrivateChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _sending = false;
  String? _errorMsg;
  bool _isBlocked = false;

  String get _roomId {
    final ids = [widget.myProfile.uid, widget.otherProfile.uid]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  @override
  void initState() {
    super.initState();
    _isBlocked = widget.isBlocked;
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _isBlocked) return;
    final l = widget.lang;

    if (_ContentFilter.isBlocked(text)) {
      setState(() => _errorMsg = _ContentFilter.reason(l));
      return;
    }

    setState(() { _sending = true; _errorMsg = null; });
    try {
      await FirebaseFirestore.instance
          .collection('private_chats')
          .doc(_roomId)
          .collection('messages')
          .add({
        'uid': widget.myProfile.uid,
        'displayName': widget.myProfile.displayName,
        'avatar': widget.myProfile.avatar,
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Update room metadata for notification indicator
      await FirebaseFirestore.instance
          .collection('private_chats')
          .doc(_roomId)
          .set({
        'participants': [widget.myProfile.uid, widget.otherProfile.uid],
        'lastMessage': text.length > 50 ? '${text.substring(0, 50)}…' : text,
        'lastSender': widget.myProfile.uid,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      _msgCtrl.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollCtrl.hasClients) {
          _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
        }
      });
    } catch (_) {
      setState(() => _errorMsg = 'Failed to send.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    return Scaffold(
      backgroundColor: const Color(0xFF070B19),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A1229),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFFF5C451)),
        title: Row(
          children: [
            Text(widget.otherProfile.avatar, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.otherProfile.displayName,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                ),
                Row(
                  children: [
                    Container(
                      width: 7, height: 7,
                      decoration: BoxDecoration(
                        color: widget.otherProfile.online ? const Color(0xFF34D399) : const Color(0xFF64748B),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.otherProfile.online
                          ? (l == AppLang.si ? 'ඔන්ලයින්' : 'Online')
                          : (l == AppLang.si ? 'ඕෆ්ලයින්' : 'Offline'),
                      style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Color(0xFF94A3B8)),
            color: const Color(0xFF131C3D),
            onSelected: (v) {
              if (v == 'block') {
                setState(() => _isBlocked = true);
                widget.onBlock();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${widget.otherProfile.displayName} blocked')),
                );
              } else if (v == 'unblock') {
                setState(() => _isBlocked = false);
                widget.onUnblock();
              }
            },
            itemBuilder: (_) => [
              if (!_isBlocked)
                PopupMenuItem(
                  value: 'block',
                  child: Row(children: [
                    const Icon(Icons.block, color: Color(0xFFFB7185), size: 16),
                    const SizedBox(width: 8),
                    Text('Block ${widget.otherProfile.displayName}',
                        style: const TextStyle(color: Color(0xFFFB7185))),
                  ]),
                )
              else
                PopupMenuItem(
                  value: 'unblock',
                  child: Row(children: [
                    const Icon(Icons.check_circle, color: Color(0xFF34D399), size: 16),
                    const SizedBox(width: 8),
                    Text('Unblock ${widget.otherProfile.displayName}',
                        style: const TextStyle(color: Color(0xFF34D399))),
                  ]),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (_isBlocked)
            Container(
              padding: const EdgeInsets.all(12),
              color: const Color(0x33FB7185),
              child: Row(
                children: [
                  const Icon(Icons.block, color: Color(0xFFFDA4AF), size: 16),
                  const SizedBox(width: 8),
                  Text(
                    l == AppLang.si
                        ? 'ඔබ මෙම පුද්ගලයා block කර ඇත. chat කිරීමට unblock කරන්න.'
                        : 'You have blocked this user. Unblock to chat.',
                    style: const TextStyle(fontSize: 12, color: Color(0xFFFDA4AF)),
                  ),
                ],
              ),
            ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('private_chats')
                  .doc(_roomId)
                  .collection('messages')
                  .orderBy('createdAt', descending: false)
                  .limitToLast(200)
                  .snapshots(),
              builder: (ctx, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snap.data?.docs ?? [];
                if (docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(widget.otherProfile.avatar, style: const TextStyle(fontSize: 48)),
                        const SizedBox(height: 10),
                        Text(
                          l == AppLang.si
                              ? '${widget.otherProfile.displayName} සමඟ chat ආරම්භ කරන්න'
                              : 'Start chatting with ${widget.otherProfile.displayName}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  );
                }

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_scrollCtrl.hasClients) {
                    _scrollCtrl.jumpTo(_scrollCtrl.position.maxScrollExtent);
                  }
                });

                return ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (ctx, i) {
                    final data = docs[i].data() as Map<String, dynamic>;
                    final isMe = data['uid'] == widget.myProfile.uid;
                    final ts = data['createdAt'] as Timestamp?;
                    final timeStr = ts != null
                        ? '${ts.toDate().hour.toString().padLeft(2, '0')}:${ts.toDate().minute.toString().padLeft(2, '0')}'
                        : '';
                    final text = data['text'] as String? ?? '';
                    final avatar = data['avatar'] as String? ?? '🪐';

                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(ctx).size.width * 0.72),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (!isMe) ...[
                              Text(avatar, style: const TextStyle(fontSize: 20)),
                              const SizedBox(width: 6),
                            ],
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isMe ? const Color(0xFF1E3A8A) : const Color(0xFF1E293B),
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(14),
                                    topRight: const Radius.circular(14),
                                    bottomLeft: Radius.circular(isMe ? 14 : 4),
                                    bottomRight: Radius.circular(isMe ? 4 : 14),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                  children: [
                                    Text(text, style: const TextStyle(fontSize: 13, height: 1.4)),
                                    Text(timeStr, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          if (_errorMsg != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0x33FB7185),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(child: Text(_errorMsg!, style: const TextStyle(fontSize: 12, color: Color(0xFFFDA4AF)))),
                  IconButton(
                    icon: const Icon(Icons.close, size: 16, color: Color(0xFFFDA4AF)),
                    onPressed: () => setState(() => _errorMsg = null),
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          if (!_isBlocked)
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              color: const Color(0xFF0A1229),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      maxLines: 1,
                      maxLength: 300,
                      decoration: InputDecoration(
                        hintText: l == AppLang.si ? 'Private message...' : 'Private message...',
                        hintStyle: const TextStyle(fontSize: 12, color: Color(0x66FFFFFF)),
                        filled: true,
                        fillColor: const Color(0xBF070B19),
                        isDense: true,
                        counterText: '',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _sending ? null : _send,
                    child: Container(
                      width: 42, height: 42,
                      decoration: BoxDecoration(
                        color: _sending ? const Color(0x44F5C451) : const Color(0xFFF5C451),
                        shape: BoxShape.circle,
                      ),
                      child: _sending
                          ? const Padding(padding: EdgeInsets.all(10), child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF090D1E)))
                          : const Icon(Icons.send, color: Color(0xFF090D1E), size: 20),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// EDIT PROFILE SCREEN
// ═══════════════════════════════════════════════════════════════════════════════
class _EditProfileScreen extends StatefulWidget {
  final AppLang lang;
  final ChatUserProfile profile;
  final Future<void> Function(ChatUserProfile updated) onSaved;

  const _EditProfileScreen({
    required this.lang,
    required this.profile,
    required this.onSaved,
  });

  @override
  State<_EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<_EditProfileScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _bioCtrl;
  late String _avatar;
  int _lagnaIdx = 0;
  bool _saving = false;

  static const _avatars = [
    '🪐', '⭐', '🌙', '☀️', '🌟', '🔮', '🌸', '🦁', '🦋', '🐬', '🦅', '🌺',
    '🎭', '🧘', '🌊', '🔱', '🌈', '🎯', '💫', '🌠', '🏮', '🎪', '🦚', '🌴',
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.displayName);
    _bioCtrl = TextEditingController(text: widget.profile.bio);
    _avatar = widget.profile.avatar;
    // Find lagna index
    if (widget.profile.lagna.isNotEmpty) {
      final idx = I18n.rashis.indexWhere((r) =>
          r['si'] == widget.profile.lagna ||
          r['en']!.contains(widget.profile.lagna) ||
          r['ta'] == widget.profile.lagna);
      if (idx != -1) _lagnaIdx = idx;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty || name.length < 2) return;
    setState(() => _saving = true);
    final l = widget.lang;
    final lagnaName = I18n.rashis[_lagnaIdx][l.name]!;
    final updated = ChatUserProfile(
      uid: widget.profile.uid,
      displayName: name.length > 25 ? name.substring(0, 25) : name,
      avatar: _avatar,
      bio: _bioCtrl.text.trim().length > 100 ? _bioCtrl.text.trim().substring(0, 100) : _bioCtrl.text.trim(),
      lagna: lagnaName,
      online: true,
    );
    await widget.onSaved(updated);
    if (mounted) {
      setState(() => _saving = false);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final rashiIcons = ['♈', '♉', '♊', '♋', '♌', '♍', '♎', '♏', '♐', '♑', '♒', '♓'];

    return Scaffold(
      backgroundColor: const Color(0xFF070B19),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A1229),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFFF5C451)),
        title: Text(
          l == AppLang.si ? '👤 Profile සංස්කරණය' : l == AppLang.ta ? '👤 சுயவிவரம் திருத்து' : '👤 Edit Profile',
          style: const TextStyle(color: Color(0xFFFDE68A), fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(
              l == AppLang.si ? 'සුරකින්න' : l == AppLang.ta ? 'சேமி' : 'Save',
              style: const TextStyle(color: Color(0xFFF5C451), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          // Avatar preview + name
          Center(
            child: Column(
              children: [
                Text(_avatar, style: const TextStyle(fontSize: 64)),
                const SizedBox(height: 8),
                Text(_nameCtrl.text.isEmpty ? 'Your Name' : _nameCtrl.text,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Avatar picker
          _section(
            title: l == AppLang.si ? 'Avatar / නිරූපකය' : l == AppLang.ta ? 'அவதார்' : 'Avatar',
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _avatars.map((a) => GestureDetector(
                onTap: () => setState(() => _avatar = a),
                child: Container(
                  width: 46, height: 46,
                  decoration: BoxDecoration(
                    color: a == _avatar ? const Color(0x33F5C451) : const Color(0x0AFFFFFF),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: a == _avatar ? const Color(0xFFF5C451) : const Color(0x22FFFFFF),
                      width: a == _avatar ? 2 : 1,
                    ),
                  ),
                  child: Center(child: Text(a, style: const TextStyle(fontSize: 24))),
                ),
              )).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Display name
          _section(
            title: l == AppLang.si ? 'ඔබේ නම' : l == AppLang.ta ? 'உங்கள் பெயர்' : 'Display Name',
            child: TextField(
              controller: _nameCtrl,
              maxLength: 25,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l == AppLang.si ? 'Chat ශාලාවේ ඔබේ නම' : 'Your name in chat',
                filled: true,
                fillColor: const Color(0xBF070B19),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Lagna (rashi)
          _section(
            title: l == AppLang.si ? 'ඔබේ ලග්නය' : l == AppLang.ta ? 'உங்கள் ராசி' : 'Your Lagna (Rashi)',
            child: DropdownButtonFormField<int>(
              value: _lagnaIdx,
              dropdownColor: const Color(0xFF131C3D),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xBF070B19),
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              items: List.generate(12, (i) => DropdownMenuItem(
                value: i,
                child: Text('${rashiIcons[i]} ${I18n.rashis[i][l.name]!}'),
              )),
              onChanged: (v) { if (v != null) setState(() => _lagnaIdx = v); },
            ),
          ),
          const SizedBox(height: 16),

          // Bio
          _section(
            title: l == AppLang.si ? 'Bio / ඔබ ගැන (optional)' : l == AppLang.ta ? 'சுயவிவரம்' : 'Bio (optional)',
            child: TextField(
              controller: _bioCtrl,
              maxLines: 3,
              maxLength: 100,
              decoration: InputDecoration(
                hintText: l == AppLang.si ? 'ඔබ ගැන කෙටියෙන් ලියන්න...' : 'Write a short bio...',
                filled: true,
                fillColor: const Color(0xBF070B19),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Save button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF5C451),
                foregroundColor: const Color(0xFF090D1E),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: _saving
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF090D1E)))
                  : const Icon(Icons.save),
              label: Text(
                _saving
                    ? (l == AppLang.si ? 'සුරකිමින්...' : 'Saving...')
                    : (l == AppLang.si ? 'Profile සුරකින්න' : l == AppLang.ta ? 'சேமிக்கவும்' : 'Save Profile'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Privacy note
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0x0AFFFFFF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0x22FFFFFF)),
            ),
            child: Text(
              l == AppLang.si
                  ? '🔒 ඔබේ නම සහ avatar chat ශාලාවේ ඇත ආකාරයෙන් දිස් වේ. ඔබේ real නම, email හෝ phone number share නොකරන්න.'
                  : l == AppLang.ta
                      ? '🔒 உங்கள் பெயர் மற்றும் அவதார் அரட்டை அரங்கில் காட்டப்படும். உங்கள் உண்மையான பெயர் அல்லது தொலைபேசி எண்ணை பகிர வேண்டாம்.'
                      : '🔒 Your name and avatar are shown in the chat room. Never share your real name, email, or phone number.',
              style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8), height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section({required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8), fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}
