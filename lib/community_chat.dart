import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'i18n.dart';

class CommunityChatView extends StatefulWidget {
  final AppLang lang;
  final User? user;
  final String detectedCountry;

  const CommunityChatView({
    super.key,
    required this.lang,
    required this.user,
    required this.detectedCountry,
  });

  @override
  State<CommunityChatView> createState() => _CommunityChatViewState();
}

class _CommunityChatViewState extends State<CommunityChatView> {
  final _msgCtrl = TextEditingController();
  final _privateCtrl = TextEditingController();
  String? _activePeerUid;
  String? _activePeerName;
  List<String> _blockedUids = [];
  String _myName = 'Guest';
  String _myBio = '';
  String _myAvatar = '☸';
  String _myCountry = '';

  static final RegExp _urlRegex = RegExp(
    r'(https?:\/\/|www\.|[a-zA-Z0-9-]+\.(com|lk|net|org|io|me|ly|xyz|info|tv|app|dev|co)\b|t\.me\/|wa\.me\/)',
    caseSensitive: false,
  );

  static const List<String> _blockedWords = [
    // 18+ / Sexual / Adult (EN / SI / TA)
    '18+', 'xxx', 'porn', 'sex', 'nude', 'naked', 'onlyfans', 'nsfw', 'boobs', 'pussy', 'dick', 'cock', 'fuck', 'bitch', 'slut', 'whore', 'asshole', 'bastard', 'shit',
    'ලිංගික', 'අසභ්‍ය', 'නිරුවත්', 'වල්', 'හුත්ත', 'පක', 'කැරි', 'වේසි', 'බැල්ලි', 'පොන්න', 'අම්මට',
    'செக்ஸ்', 'ஆபாச', 'நிர்வாண',
    // Politics (EN / SI / TA)
    'politics', 'political', 'election', 'parliament', 'president', 'minister', 'vote', 'mp ', 'jvp', 'unp', 'slpp', 'sjb', 'npp',
    'දේශපාලන', 'පාර්ලිමේන්තු', 'ඡන්ද', 'මැතිවරණ', 'ජනාධිපති', 'ඇමති', 'අගමැති', 'පක්ෂ',
    'அரசியல்', 'தேர்தல்', 'பாராளுமன்றம்', 'அமைச்சர்',
  ];

  String get _myUid => widget.user?.uid ?? 'guest_local';

  @override
  void initState() {
    super.initState();
    _myName = widget.user?.displayName ?? 'Guest';
    _myCountry = widget.detectedCountry;
    _syncPresence(online: true);
  }

  Future<void> _syncPresence({required bool online}) async {
    if (widget.user == null) return;
    try {
      final docRef = FirebaseFirestore.instance.collection('users').doc(_myUid);
      final snap = await docRef.get().timeout(const Duration(seconds: 5));
      if (snap.exists) {
        final data = snap.data()!;
        _myName = (data['displayName'] as String?) ?? _myName;
        _myBio = (data['bio'] as String?) ?? '';
        _myAvatar = (data['avatar'] as String?) ?? '☸';
        _myCountry = (data['country'] as String?) ?? widget.detectedCountry;
        _blockedUids = List<String>.from((data['blockedUids'] as List<dynamic>?) ?? []);
      }
      await docRef.set({
        'uid': _myUid,
        'displayName': _myName,
        'bio': _myBio,
        'avatar': _myAvatar,
        'country': _myCountry.isNotEmpty ? _myCountry : widget.detectedCountry,
        'online': online,
        'lastSeen': DateTime.now().millisecondsSinceEpoch,
      }, SetOptions(merge: true));
      if (mounted) setState(() {});
    } catch (_) {}
  }

  @override
  void dispose() {
    _syncPresence(online: false);
    _msgCtrl.dispose();
    _privateCtrl.dispose();
    super.dispose();
  }

  String? _checkPublicModeration(String text, AppLang l) {
    if (_urlRegex.hasMatch(text)) {
      return l == AppLang.si
          ? '⚠ ප්‍රධාන චැට් එකේ ලින්ක් (Links) පළ කිරීම තහනම්ය.'
          : l == AppLang.ta
              ? '⚠ பொது அரட்டையில் இணைப்புகளைப் பகிர முடியாது.'
              : '⚠ Links/URLs are not allowed in Public Chat.';
    }
    final lower = text.toLowerCase();
    for (final w in _blockedWords) {
      if (lower.contains(w)) {
        return l == AppLang.si
            ? '⚠ ප්‍රධාන චැට් එකේ 18+, දේශපාලන හෝ පරුෂ වචන භාවිතය තහනම්ය.'
            : l == AppLang.ta
                ? '⚠ பொது அரட்டையில் 18+, அரசியல் அல்லது தகாத வார்த்தைகள் அனுமதிக்கப்படாது.'
                : '⚠ 18+, political, or offensive content is blocked in Public Chat.';
      }
    }
    return null;
  }

  Future<void> _sendPublic() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    if (widget.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.lang == AppLang.si
              ? 'චැට් කිරීමට කරුණාකර Google ගිණුමෙන් පිවිසෙන්න.'
              : 'Please sign in with Google to send messages.'),
        ),
      );
      return;
    }

    final violation = _checkPublicModeration(text, widget.lang);
    if (violation != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: const Color(0xFFB91C1C), content: Text(violation)),
      );
      return;
    }

    _msgCtrl.clear();
    try {
      await FirebaseFirestore.instance.collection('public_chat').add({
        'uid': _myUid,
        'senderName': _myName,
        'avatar': _myAvatar,
        'country': _myCountry,
        'text': text,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  String _privateChatId(String peerUid) {
    final pair = [_myUid, peerUid]..sort();
    return '${pair[0]}_${pair[1]}';
  }

  Future<void> _sendPrivate() async {
    if (_activePeerUid == null || widget.user == null) return;
    if (_blockedUids.contains(_activePeerUid)) return;
    final text = _privateCtrl.text.trim();
    if (text.isEmpty) return;
    _privateCtrl.clear();

    try {
      await FirebaseFirestore.instance
          .collection('private_chats')
          .doc(_privateChatId(_activePeerUid!))
          .collection('messages')
          .add({
        'uid': _myUid,
        'senderName': _myName,
        'text': text,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (_) {}
  }

  Future<void> _toggleBlock(String targetUid) async {
    if (widget.user == null) return;
    setState(() {
      if (_blockedUids.contains(targetUid)) {
        _blockedUids.remove(targetUid);
      } else {
        _blockedUids.add(targetUid);
      }
    });
    try {
      await FirebaseFirestore.instance.collection('users').doc(_myUid).set({
        'blockedUids': _blockedUids,
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  void _openEditProfileDialog(AppLang l) {
    final nameCtrl = TextEditingController(text: _myName);
    final bioCtrl = TextEditingController(text: _myBio);
    final countryCtrl = TextEditingController(text: _myCountry);
    var selectedAvatar = _myAvatar;
    const avatars = ['☸', '🌟', '🪐', '🦁', '🪷', '🔮', '🌙', '🦚'];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF101730),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFF5C451)),
          ),
          title: Text(
            l == AppLang.si ? '👤 පැතිකඩ යාවත්කාලීන කරන්න' : '👤 Update Profile',
            style: const TextStyle(color: Color(0xFFFDE68A), fontWeight: FontWeight.bold, fontSize: 16),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: 8,
                  children: avatars.map((a) {
                    final sel = selectedAvatar == a;
                    return GestureDetector(
                      onTap: () => setDialogState(() => selectedAvatar = a),
                      child: CircleAvatar(
                        backgroundColor: sel ? const Color(0xFFF5C451) : const Color(0x22FFFFFF),
                        child: Text(a, style: const TextStyle(fontSize: 20)),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: I18n.t(l, 'fullName'),
                    filled: true,
                    fillColor: const Color(0xBF070B19),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bioCtrl,
                  decoration: InputDecoration(
                    labelText: l == AppLang.si ? 'විස්තරය (Bio)' : 'Bio / Status',
                    filled: true,
                    fillColor: const Color(0xBF070B19),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: countryCtrl,
                  decoration: InputDecoration(
                    labelText: I18n.t(l, 'detectedCountry'),
                    filled: true,
                    fillColor: const Color(0xBF070B19),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(I18n.t(l, 'closeBtn'))),
            ElevatedButton(
              onPressed: () async {
                setState(() {
                  _myName = nameCtrl.text.trim().isEmpty ? _myName : nameCtrl.text.trim();
                  _myBio = bioCtrl.text.trim();
                  _myCountry = countryCtrl.text.trim();
                  _myAvatar = selectedAvatar;
                });
                try {
                  await widget.user?.updateDisplayName(_myName);
                  await FirebaseFirestore.instance.collection('users').doc(_myUid).set({
                    'uid': _myUid,
                    'displayName': _myName,
                    'bio': _myBio,
                    'country': _myCountry,
                    'avatar': _myAvatar,
                    'online': true,
                    'lastSeen': DateTime.now().millisecondsSinceEpoch,
                  }, SetOptions(merge: true));
                } catch (_) {}
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF5C451), foregroundColor: const Color(0xFF090D1E)),
              child: Text(l == AppLang.si ? 'සුරකින්න' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final wide = MediaQuery.of(context).size.width >= 820;

    final chatPanel = Container(
      height: 520,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xD1101730),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x47F5C451)),
      ),
      child: _activePeerUid == null ? _buildPublicChatPanel(l) : _buildPrivateChatPanel(l),
    );

    final onlinePanel = Container(
      height: 520,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xD1101730),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x47F5C451)),
      ),
      child: _buildOnlineUsersPanel(l),
    );

    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: chatPanel),
          const SizedBox(width: 16),
          Expanded(flex: 1, child: onlinePanel),
        ],
      );
    }
    return Column(
      children: [
        chatPanel,
        const SizedBox(height: 16),
        onlinePanel,
      ],
    );
  }

  Widget _buildPublicChatPanel(AppLang l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('💬 ${I18n.t(l, 'navCommunity')}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A))),
            TextButton.icon(
              onPressed: () => _openEditProfileDialog(l),
              icon: Text(_myAvatar),
              label: Text(l == AppLang.si ? 'පැතිකඩ' : 'Profile', style: const TextStyle(fontSize: 12)),
            ),
          ],
        ),
        Text(
          l == AppLang.si
              ? '🛡 18+, දේශපාලන, ලින්ක් සහ පරුෂ වචන ස්වයංක්‍රීයව අවහිර කෙරේ.'
              : '🛡 Safe chat: Links, 18+, politics & profanity are blocked.',
          style: const TextStyle(fontSize: 11, color: Color(0xFF6EE7B7)),
        ),
        const Divider(color: Color(0x1FFFFFFF)),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('public_chat')
                .orderBy('createdAt', descending: true)
                .limit(60)
                .snapshots(),
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snap.data!.docs.where((d) => !_blockedUids.contains(d.data()['uid'])).toList();
              if (docs.isEmpty) {
                return Center(
                  child: Text(
                    l == AppLang.si ? 'තවම පණිවිඩ නැත. පළමු පණිවිඩය එවන්න!' : 'No messages yet. Say hello!',
                    style: const TextStyle(color: Color(0xFF94A3B8)),
                  ),
                );
              }
              return ListView.builder(
                reverse: true,
                itemCount: docs.length,
                itemBuilder: (_, i) {
                  final d = docs[i].data();
                  final isMe = d['uid'] == _myUid;
                  return Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      constraints: const BoxConstraints(maxWidth: 420),
                      decoration: BoxDecoration(
                        color: isMe ? const Color(0x33F5C451) : const Color(0x14FFFFFF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${d['avatar'] ?? '☸'} ${d['senderName'] ?? 'User'} ${d['country'] != null && '${d['country']}'.isNotEmpty ? '· ${d['country']}' : ''}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                          ),
                          const SizedBox(height: 3),
                          Text('${d['text'] ?? ''}', style: const TextStyle(fontSize: 13.5)),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _msgCtrl,
                onSubmitted: (_) => _sendPublic(),
                decoration: InputDecoration(
                  hintText: l == AppLang.si ? 'පණිවිඩයක් ලියන්න...' : 'Write a message...',
                  filled: true,
                  fillColor: const Color(0xBF070B19),
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _sendPublic,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF5C451), foregroundColor: const Color(0xFF090D1E)),
              child: const Icon(Icons.send, size: 18),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPrivateChatPanel(AppLang l) {
    final isBlocked = _blockedUids.contains(_activePeerUid);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Color(0xFFFDE68A)),
              onPressed: () => setState(() {
                _activePeerUid = null;
                _activePeerName = null;
              }),
            ),
            Expanded(
              child: Text(
                '🔒 ${_activePeerName ?? 'Private Chat'}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFDE68A), fontSize: 15),
              ),
            ),
            TextButton.icon(
              onPressed: () => _toggleBlock(_activePeerUid!),
              icon: Icon(isBlocked ? Icons.check_circle : Icons.block, size: 16, color: const Color(0xFFFB7185)),
              label: Text(
                isBlocked ? (l == AppLang.si ? 'Unblock' : 'Unblock') : (l == AppLang.si ? 'Block' : 'Block'),
                style: const TextStyle(color: Color(0xFFFB7185), fontSize: 12),
              ),
            ),
          ],
        ),
        const Divider(color: Color(0x1FFFFFFF)),
        Expanded(
          child: isBlocked
              ? Center(
                  child: Text(
                    l == AppLang.si ? 'ඔබ මෙම පරිශීලකයා Block කර ඇත.' : 'You have blocked this user.',
                    style: const TextStyle(color: Color(0xFFFDA4AF)),
                  ),
                )
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('private_chats')
                      .doc(_privateChatId(_activePeerUid!))
                      .collection('messages')
                      .orderBy('createdAt', descending: true)
                      .limit(60)
                      .snapshots(),
                  builder: (context, snap) {
                    if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                    final docs = snap.data!.docs;
                    return ListView.builder(
                      reverse: true,
                      itemCount: docs.length,
                      itemBuilder: (_, i) {
                        final d = docs[i].data();
                        final isMe = d['uid'] == _myUid;
                        return Align(
                          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isMe ? const Color(0x3338BDF8) : const Color(0x14FFFFFF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text('${d['text'] ?? ''}', style: const TextStyle(fontSize: 13.5)),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
        if (!isBlocked) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _privateCtrl,
                  onSubmitted: (_) => _sendPrivate(),
                  decoration: InputDecoration(
                    hintText: l == AppLang.si ? 'පෞද්ගලික පණිවිඩයක් ලියන්න...' : 'Private message...',
                    filled: true,
                    fillColor: const Color(0xBF070B19),
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _sendPrivate,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8), foregroundColor: const Color(0xFF090D1E)),
                child: const Icon(Icons.send, size: 18),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildOnlineUsersPanel(AppLang l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l == AppLang.si ? '🟢 ඔන්ලයින් පරිශීලකයන්' : '🟢 Online Users',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF6EE7B7)),
        ),
        const Divider(color: Color(0x1FFFFFFF)),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance.collection('users').orderBy('lastSeen', descending: true).limit(40).snapshots(),
            builder: (context, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final nowMs = DateTime.now().millisecondsSinceEpoch;
              final docs = snap.data!.docs.where((d) => d.id != _myUid).toList();
              if (docs.isEmpty) {
                return Center(
                  child: Text(
                    l == AppLang.si ? 'වෙනත් පරිශීලකයන් නොමැත' : 'No other users online yet',
                    style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
                  ),
                );
              }
              return ListView.builder(
                itemCount: docs.length,
                itemBuilder: (_, i) {
                  final d = docs[i].data();
                  final uid = docs[i].id;
                  final name = (d['displayName'] as String?) ?? 'User';
                  final lastSeen = (d['lastSeen'] as num?)?.toInt() ?? 0;
                  final isOnline = (d['online'] == true) && (nowMs - lastSeen < 300000);
                  final isBlocked = _blockedUids.contains(uid);

                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      radius: 16,
                      backgroundColor: isOnline ? const Color(0x3334D399) : const Color(0x1FFFFFFF),
                      child: Text('${d['avatar'] ?? '☸'}', style: const TextStyle(fontSize: 15)),
                    ),
                    title: Text(
                      '${isOnline ? "🟢" : "⚪"} $name',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${d['country'] ?? ''} ${d['bio'] != null && '${d['bio']}'.isNotEmpty ? '· ${d['bio']}' : ''}',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chat_bubble_outline, size: 17, color: Color(0xFF38BDF8)),
                          tooltip: 'Private Chat',
                          onPressed: () => setState(() {
                            _activePeerUid = uid;
                            _activePeerName = name;
                          }),
                        ),
                        IconButton(
                          icon: Icon(isBlocked ? Icons.check : Icons.block, size: 17, color: const Color(0xFFFB7185)),
                          tooltip: isBlocked ? 'Unblock' : 'Block',
                          onPressed: () => _toggleBlock(uid),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
