import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_badge.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../services/api_client.dart';
import '../../../services/learning_api_service.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final List<Map<String, dynamic>> _fallbackChats = [
    {
      'name': 'Rizky Ramadhan',
      'nim': '2201082001',
      'course': 'Pemrograman Mobile',
      'lastMessage': 'Selamat siang Bu, saya sudah mengunggah revisi Tugas 1.',
      'time': '10:45',
      'unreadCount': 2,
    },
    {
      'name': 'Siti Nur Aisyah',
      'nim': '2201082002',
      'course': 'Basis Data & SQL',
      'lastMessage':
          'Apakah ada materi tambahan untuk query subquery bertingkat Bu?',
      'time': 'Kemarin',
      'unreadCount': 0,
    },
    {
      'name': 'Ahmad Fadhilah',
      'nim': '2201082003',
      'course': 'UI/UX Design',
      'lastMessage':
          'Terima kasih atas masukan feedback desain wireframenya Bu.',
      'time': '03 Nov',
      'unreadCount': 0,
    },
    {
      'name': 'Budi Santoso',
      'nim': '2201082005',
      'course': 'Pemrograman Mobile',
      'lastMessage':
          'Izin bertanya mengenai batas deadline pengumpulan kuis Bu.',
      'time': '02 Nov',
      'unreadCount': 1,
    },
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (AppState.instance.isAuthenticated) {
        _refreshConversations();
      }
    });
  }

  Future<void> _refreshConversations() async {
    try {
      await AppState.instance.refreshConversations();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat percakapan: $e'),
            backgroundColor: AppColors.redAlert,
          ),
        );
      }
    }
  }

  List<Map<String, dynamic>> get _resolvedChats {
    if (!AppState.instance.isAuthenticated) {
      return _fallbackChats;
    }

    return AppState.instance.chatConversations.map((conv) {
      final peer = conv['peer'] as Map? ?? {};
      final lastMsg = conv['last_message'] as Map? ?? {};
      final courseObj = lastMsg['course'] as Map?;
      return {
        'peerId': (peer['id'] as num?)?.toInt(),
        'courseId': (lastMsg['course_id'] as num?)?.toInt(),
        'name': peer['name']?.toString() ?? 'Pengguna',
        'nim': peer['nip']?.toString() ?? peer['email']?.toString() ?? '-',
        'course': courseObj?['title']?.toString() ?? 'Konsultasi Umum',
        'lastMessage': lastMsg['body']?.toString() ?? '-',
        'time': AppState.formatDateLabel(lastMsg['created_at']?.toString()),
        'unreadCount': (conv['unread_count'] as num?)?.toInt() ?? 0,
      };
    }).toList();
  }

  Future<void> _openNewChatPicker() async {
    try {
      final users = await LearningApiService.instance.fetchUsers(role: 'student');
      if (!mounted) return;
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mulai Pesan dengan Siswa',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 12),
                if (users.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('Belum ada daftar siswa tersedia.'),
                  )
                else
                  ...users.take(8).map((u) => ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primaryLight,
                          child: Text(
                            (u['name']?.toString() ?? 'S')
                                .substring(0, 1)
                                .toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(u['name']?.toString() ?? 'Siswa'),
                        subtitle: Text(u['email']?.toString() ?? '-'),
                        onTap: () {
                          Navigator.pop(ctx);
                          _openChatDialog({
                            'peerId': (u['id'] as num?)?.toInt(),
                            'name': u['name']?.toString() ?? 'Siswa',
                            'nim': u['nip']?.toString() ??
                                u['email']?.toString() ??
                                '-',
                            'course': 'Konsultasi Siswa',
                            'lastMessage': 'Belum ada pesan sebelumnya.',
                            'unreadCount': 0,
                          });
                        },
                      )),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengambil daftar pengguna: $e'),
            backgroundColor: AppColors.redAlert,
          ),
        );
      }
    }
  }

  void _openChatDialog(Map<String, dynamic> chat) {
    final replyCtrl = TextEditingController();
    final peerId = chat['peerId'] as int?;
    final courseId = chat['courseId'] as int?;
    List<Map<String, dynamic>> threadMessages = [];
    bool loadingThread = AppState.instance.isAuthenticated && peerId != null;
    bool sending = false;
    bool startedLoad = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) {
          if (loadingThread && !startedLoad && peerId != null) {
            startedLoad = true;
            LearningApiService.instance
                .fetchMessages(peerId: peerId)
                .then((msgs) async {
              if ((chat['unreadCount'] as int? ?? 0) > 0) {
                await LearningApiService.instance.markConversationRead(peerId);
                await AppState.instance.refreshConversations();
              }
              if (modalCtx.mounted) {
                setModalState(() {
                  threadMessages = msgs;
                  loadingThread = false;
                });
              }
            }).catchError((_) {
              if (modalCtx.mounted) {
                setModalState(() => loadingThread = false);
              }
            });
          }

          return Container(
            padding: EdgeInsets.only(
              top: 20,
              left: 20,
              right: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.primary,
                      child: Text(
                        (chat['name'] as String)
                            .substring(0, (chat['name'] as String).length >= 2 ? 2 : 1)
                            .toUpperCase(),
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            chat['name'] as String,
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark),
                          ),
                          Text(
                            '${chat['nim']} • ${chat['course']}',
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textGrey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (loadingThread)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.buttonPurple,
                        strokeWidth: 2.2,
                      ),
                    ),
                  )
                else if (threadMessages.isNotEmpty)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 220),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: threadMessages.length,
                      itemBuilder: (_, idx) {
                        final msg = threadMessages[idx];
                        final isMine =
                            msg['sender_id'] == AppState.instance.currentUserId;
                        return Align(
                          alignment: isMine
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 9),
                            decoration: BoxDecoration(
                              color: isMine
                                  ? AppColors.primaryLight
                                  : AppColors.background,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              msg['body']?.toString() ?? '',
                              style: const TextStyle(
                                  fontSize: 13, color: AppColors.textDark),
                            ),
                          ),
                        );
                      },
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      chat['lastMessage'] as String,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.textDark),
                    ),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: replyCtrl,
                        decoration: InputDecoration(
                          hintText: 'Tulis balasan pesan...',
                          hintStyle: const TextStyle(
                              fontSize: 12.5, color: AppColors.textLightGrey),
                          filled: true,
                          fillColor: AppColors.background,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: sending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary,
                              ),
                            )
                          : const Icon(Icons.send_rounded,
                              color: AppColors.primary),
                      onPressed: sending
                          ? null
                          : () async {
                              final text = replyCtrl.text.trim();
                              if (text.isEmpty) return;

                              if (AppState.instance.isAuthenticated &&
                                  peerId != null) {
                                final messenger = ScaffoldMessenger.of(modalCtx);
                                setModalState(() => sending = true);
                                try {
                                  await LearningApiService.instance.sendMessage(
                                    receiverId: peerId,
                                    courseId: courseId,
                                    body: text,
                                  );
                                  await AppState.instance.refreshConversations();
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  messenger.showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          'Pesan balasan berhasil terkirim!'),
                                      backgroundColor: AppColors.greenActive,
                                    ),
                                  );
                                } on ApiException catch (e) {
                                  if (modalCtx.mounted) {
                                    setModalState(() => sending = false);
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text(e.message),
                                        backgroundColor: AppColors.redAlert,
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (modalCtx.mounted) {
                                    setModalState(() => sending = false);
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text('Gagal mengirim pesan: $e'),
                                        backgroundColor: AppColors.redAlert,
                                      ),
                                    );
                                  }
                                }
                              } else {
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'Pesan balasan berhasil terkirim!'),
                                    backgroundColor: AppColors.greenActive,
                                  ),
                                );
                              }
                            },
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final chats = _resolvedChats;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            title: const Text(
              'Pesan & Konsultasi',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            centerTitle: true,
            actions: [
              if (AppState.instance.isAuthenticated)
                IconButton(
                  icon: const Icon(Icons.edit_square, color: AppColors.primary),
                  tooltip: 'Pesan Baru',
                  onPressed: _openNewChatPicker,
                ),
            ],
          ),
          body: Column(
            children: [
              if (AppState.instance.isLoadingMessages)
                const LinearProgressIndicator(
                  minHeight: 2.5,
                  color: AppColors.buttonPurple,
                  backgroundColor: Color(0xFFF0EDFD),
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refreshConversations,
                  color: AppColors.buttonPurple,
                  child: chats.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(height: 80),
                            Center(
                              child: Text(
                                'Belum ada percakapan pesan.',
                                style: TextStyle(
                                    color: AppColors.textGrey, fontSize: 14),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          itemCount: chats.length,
                          itemBuilder: (context, index) {
                            final c = chats[index];
                            final unread = c['unreadCount'] as int;
                            final name = c['name'] as String;
                            return CustomCard(
                              onTap: () => _openChatDialog(c),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 22,
                                    backgroundColor: unread > 0
                                        ? AppColors.primary
                                        : AppColors.primaryLight,
                                    child: Text(
                                      name
                                          .substring(0, name.length >= 2 ? 2 : 1)
                                          .toUpperCase(),
                                      style: TextStyle(
                                        color: unread > 0
                                            ? Colors.white
                                            : AppColors.primary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                name,
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: unread > 0
                                                      ? FontWeight.bold
                                                      : FontWeight.w600,
                                                  color: AppColors.textDark,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              c['time'] as String,
                                              style: const TextStyle(
                                                  fontSize: 11,
                                                  color:
                                                      AppColors.textLightGrey),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          c['course'] as String,
                                          style: const TextStyle(
                                              fontSize: 11,
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w600),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          c['lastMessage'] as String,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: unread > 0
                                                ? AppColors.textDark
                                                : AppColors.textGrey,
                                            fontWeight: unread > 0
                                                ? FontWeight.w600
                                                : FontWeight.normal,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (unread > 0) ...[
                                    const SizedBox(width: 8),
                                    CustomBadge(
                                      label: '$unread',
                                      textColor: Colors.white,
                                      backgroundColor: AppColors.primary,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 2),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
