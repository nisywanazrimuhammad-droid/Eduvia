import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_badge.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../data/dummy_repository.dart';
import '../../../models/class_model.dart';
import 'assignment_grading_screen.dart';
import 'create_assignment_screen.dart';

class ClassDetailScreen extends StatefulWidget {
  final String classId;

  const ClassDetailScreen({super.key, required this.classId});

  @override
  State<ClassDetailScreen> createState() => _ClassDetailScreenState();
}

class _ClassDetailScreenState extends State<ClassDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ClassroomRepository _repository = ClassroomRepository.instance;
  final TextEditingController _announcementCtrl = TextEditingController();
  final Map<String, TextEditingController> _commentControllers = {};
  String _studentSearchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _announcementCtrl.dispose();
    for (var c in _commentControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Classroom? get _currentClass {
    try {
      return _repository.classrooms.firstWhere((c) => c.id == widget.classId);
    } catch (_) {
      return null;
    }
  }

  void _copyClassCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Kode kelas $code berhasil disalin!'),
        backgroundColor: AppColors.primaryDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _postAnnouncement() {
    final text = _announcementCtrl.text.trim();
    if (text.isEmpty) return;

    final newPost = ForumPost(
      id: 'fp-${DateTime.now().millisecondsSinceEpoch}',
      authorName: _repository.lecturer.name,
      authorRole: 'Dosen Pengampu',
      timeAgo: 'Baru saja',
      content: text,
      comments: [],
    );

    setState(() {
      _repository.addForumPost(widget.classId, newPost);
      _announcementCtrl.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengumuman berhasil dibagikan ke kelas!'),
        backgroundColor: AppColors.primaryDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _postComment(String postId) {
    final ctrl = _commentControllers[postId];
    if (ctrl == null) return;
    final text = ctrl.text.trim();
    if (text.isEmpty) return;

    final newComment = ForumComment(
      id: 'fc-${DateTime.now().millisecondsSinceEpoch}',
      authorName: _repository.lecturer.name,
      authorRole: 'Dosen Pengampu',
      timeAgo: 'Baru saja',
      content: text,
    );

    setState(() {
      _repository.addForumComment(widget.classId, postId, newComment);
      ctrl.clear();
    });
  }

  void _showAddMaterialDialog() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final linkCtrl = TextEditingController();
    String matType = 'PDF';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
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
                    const Text(
                      'Tambah Materi Kuliah',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 14),

                    Row(
                      children: ['PDF', 'Video', 'Slide'].map((t) {
                        final isSelected = matType == t;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(t),
                            selected: isSelected,
                            onSelected: (val) {
                              if (val) setModalState(() => matType = t);
                            },
                            selectedColor: AppColors.primary,
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : AppColors.textDark,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    CustomTextField(label: 'Judul Materi', hint: 'Contoh: Pertemuan 3 - Layouting Flutter', controller: titleCtrl),
                    const SizedBox(height: 10),
                    CustomTextField(label: 'Deskripsi Materi', hint: 'Uraian ringkas materi pertemuan ini...', controller: descCtrl),
                    const SizedBox(height: 10),
                    CustomTextField(label: 'Nama File / URL Tautan', hint: 'materi_pertemuan_3.pdf / https://...', controller: linkCtrl),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          final title = titleCtrl.text.trim();
                          if (title.isEmpty) return;

                          final newMat = MaterialItem(
                            id: 'mat-${DateTime.now().millisecondsSinceEpoch}',
                            title: title,
                            description: descCtrl.text.trim(),
                            type: matType,
                            dateAdded: 'Hari ini',
                            fileUrl: linkCtrl.text.trim().isNotEmpty ? linkCtrl.text.trim() : 'dokumen_eduvia.pdf',
                          );

                          setState(() {
                            _repository.addMaterial(widget.classId, newMat);
                          });

                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Materi kuliah baru berhasil ditambahkan!'),
                              backgroundColor: AppColors.primaryDark,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text('Simpan Materi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cls = _currentClass;
    if (cls == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kelas')),
        body: const Center(child: Text('Data kelas tidak ditemukan.')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: _tabController.index == 2
          ? FloatingActionButton.extended(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CreateAssignmentScreen(
                      classId: cls.id,
                      className: cls.name,
                    ),
                  ),
                );
                if (result == true) {
                  setState(() {});
                }
              },
              backgroundColor: AppColors.primary,
              icon: const Icon(Icons.add_task_rounded, color: Colors.white),
              label: const Text(
                'Buat Tugas / Kuis',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              ),
            )
          : null,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              elevation: 0,
              backgroundColor: AppColors.primary,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.share_outlined, color: Colors.white),
                  onPressed: () => _copyClassCode(cls.code),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [cls.bannerColor, cls.bannerColorEnd],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  padding: const EdgeInsets.only(left: 20, right: 20, bottom: 64, top: 70),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          CustomBadge(
                            label: cls.code,
                            textColor: Colors.white,
                            backgroundColor: Colors.white.withValues(alpha: 0.25),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            cls.semester,
                            style: const TextStyle(fontSize: 11, color: Colors.white70),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        cls.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, color: Colors.white70, size: 13),
                          const SizedBox(width: 4),
                          Text(
                            cls.room,
                            style: const TextStyle(fontSize: 11.5, color: Colors.white70),
                          ),
                          const SizedBox(width: 12),
                          const Icon(Icons.access_time_rounded, color: Colors.white70, size: 13),
                          const SizedBox(width: 4),
                          Text(
                            cls.schedule,
                            style: const TextStyle(fontSize: 11.5, color: Colors.white70),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(48),
                child: Container(
                  color: Colors.white,
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    labelColor: AppColors.primary,
                    unselectedLabelColor: AppColors.textGrey,
                    indicatorColor: AppColors.primary,
                    indicatorWeight: 3,
                    labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    onTap: (index) {
                      setState(() {});
                    },
                    tabs: const [
                      Tab(text: 'Forum'),
                      Tab(text: 'Materi / Video'),
                      Tab(text: 'Tugas / Kuis'),
                      Tab(text: 'Mahasiswa'),
                    ],
                  ),
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildForumTab(cls),
            _buildMateriTab(cls),
            _buildTugasTab(cls),
            _buildMahasiswaTab(cls),
          ],
        ),
      ),
    );
  }

  // TAB 1: FORUM
  Widget _buildForumTab(Classroom cls) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CustomCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.primaryLight,
                    child: Icon(Icons.person_rounded, color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _repository.lecturer.name,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _announcementCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Bagikan pengumuman atau topik diskusi ke mahasiswa kelas ini...',
                  hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.textLightGrey),
                  filled: true,
                  fillColor: AppColors.background,
                  contentPadding: const EdgeInsets.all(12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  onPressed: _postAnnouncement,
                  icon: const Icon(Icons.send_rounded, size: 16, color: Colors.white),
                  label: const Text('Kirim Pengumuman', style: TextStyle(color: Colors.white, fontSize: 13)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),
        const Text(
          'Postingan Forum & Diskusi',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
        const SizedBox(height: 10),

        if (cls.forumPosts.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Icon(Icons.forum_outlined, size: 40, color: AppColors.textLightGrey),
                  SizedBox(height: 8),
                  Text('Belum ada postingan diskusi.', style: TextStyle(color: AppColors.textGrey)),
                ],
              ),
            ),
          )
        else
          ...cls.forumPosts.map((post) => _buildPostCard(post)),
      ],
    );
  }

  Widget _buildPostCard(ForumPost post) {
    if (!_commentControllers.containsKey(post.id)) {
      _commentControllers[post.id] = TextEditingController();
    }
    final ctrl = _commentControllers[post.id]!;

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primary,
                child: Text(
                  post.authorName[0],
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.authorName,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    Text(
                      '${post.authorRole} • ${post.timeAgo}',
                      style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            post.content,
            style: const TextStyle(fontSize: 13, color: AppColors.textDark, height: 1.4),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              InkWell(
                onTap: () {
                  setState(() {
                    post.isLiked = !post.isLiked;
                    post.likes += post.isLiked ? 1 : -1;
                  });
                },
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        post.isLiked ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                        color: post.isLiked ? AppColors.redAlert : AppColors.textGrey,
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${post.likes}',
                        style: TextStyle(
                          fontSize: 12,
                          color: post.isLiked ? AppColors.redAlert : AppColors.textGrey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Row(
                children: [
                  const Icon(Icons.mode_comment_outlined, size: 18, color: AppColors.textGrey),
                  const SizedBox(width: 4),
                  Text(
                    '${post.comments.length} Komentar',
                    style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                  ),
                ],
              ),
            ],
          ),

          if (post.comments.isNotEmpty) ...[
            const Divider(height: 20, color: AppColors.border),
            ...post.comments.map((c) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            c.authorName,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textDark),
                          ),
                          Text(c.timeAgo, style: const TextStyle(fontSize: 10, color: AppColors.textLightGrey)),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(c.content, style: const TextStyle(fontSize: 12, color: AppColors.textDark)),
                    ],
                  ),
                )),
          ],

          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: ctrl,
                  decoration: InputDecoration(
                    hintText: 'Tulis balasan komentar...',
                    hintStyle: const TextStyle(fontSize: 12, color: AppColors.textLightGrey),
                    filled: true,
                    fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.send_rounded, color: AppColors.primary, size: 20),
                onPressed: () => _postComment(post.id),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // TAB 2: MATERI & VIDEO
  Widget _buildMateriTab(Classroom cls) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Modul & Video Kuliah',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
            ),
            ElevatedButton.icon(
              onPressed: _showAddMaterialDialog,
              icon: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
              label: const Text('Tambah Materi', style: TextStyle(color: Colors.white, fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (cls.materials.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Icon(Icons.folder_open_rounded, size: 44, color: AppColors.textLightGrey),
                  SizedBox(height: 8),
                  Text('Belum ada materi yang diunggah.', style: TextStyle(color: AppColors.textGrey)),
                ],
              ),
            ),
          )
        else
          ...cls.materials.map((m) {
            IconData icon = Icons.picture_as_pdf_rounded;
            Color iconColor = AppColors.redAlert;
            if (m.type == 'Video') {
              icon = Icons.play_circle_fill_rounded;
              iconColor = AppColors.blueInfo;
            } else if (m.type == 'Slide') {
              icon = Icons.slideshow_rounded;
              iconColor = AppColors.orangeRating;
            }

            return CustomCard(
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: iconColor, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.title,
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.textDark),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          m.description,
                          style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${m.type} • Ditambahkan ${m.dateAdded}',
                          style: const TextStyle(fontSize: 10.5, color: AppColors.textLightGrey),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.download_rounded, color: AppColors.primary, size: 20),
                ],
              ),
            );
          }),
      ],
    );
  }

  // TAB 3: TUGAS & KUIS
  Widget _buildTugasTab(Classroom cls) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Daftar Tugas & Kuis (${cls.assignments.length})',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CreateAssignmentScreen(
                      classId: cls.id,
                      className: cls.name,
                    ),
                  ),
                );
                if (result == true) {
                  setState(() {});
                }
              },
              icon: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
              label: const Text('Buat Tugas Baru', style: TextStyle(color: Colors.white, fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (cls.assignments.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Icon(Icons.assignment_outlined, size: 44, color: AppColors.textLightGrey),
                  SizedBox(height: 8),
                  Text('Belum ada tugas atau kuis yang diterbitkan.', style: TextStyle(color: AppColors.textGrey)),
                ],
              ),
            ),
          )
        else
          ...cls.assignments.map((asg) {
            final isQuiz = asg.type == 'Kuis';
            return CustomCard(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CustomBadge(
                              label: asg.type,
                              textColor: isQuiz ? AppColors.orangeRating : AppColors.primary,
                              backgroundColor: isQuiz ? AppColors.orangeLight : AppColors.primaryLight,
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                const Icon(Icons.timer_outlined, size: 14, color: AppColors.textGrey),
                                const SizedBox(width: 4),
                                Text(
                                  asg.deadline,
                                  style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          asg.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          asg.description,
                          style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            CustomBadge(
                              label: '${asg.submittedCount} Mengumpulkan',
                              icon: Icons.check_circle_outline_rounded,
                              textColor: AppColors.greenActive,
                              backgroundColor: AppColors.greenLight,
                            ),
                            const SizedBox(width: 8),
                            CustomBadge(
                              label: '${asg.gradedCount} Dinilai',
                              icon: Icons.grading_rounded,
                              textColor: AppColors.primary,
                              backgroundColor: AppColors.primaryLight,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AssignmentGradingScreen(
                            classId: cls.id,
                            assignmentId: asg.id,
                          ),
                        ),
                      ).then((_) {
                        setState(() {});
                      });
                    },
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFBFBFF),
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.edit_note_rounded, size: 18, color: AppColors.primary),
                              SizedBox(width: 6),
                              Text(
                                'Buka Lembar Penilaian Mahasiswa',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.primary),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        const SizedBox(height: 60),
      ],
    );
  }

  // TAB 4: MAHASISWA
  Widget _buildMahasiswaTab(Classroom cls) {
    final filtered = cls.students.where((s) {
      return s.name.toLowerCase().contains(_studentSearchQuery.toLowerCase()) ||
          s.nim.contains(_studentSearchQuery);
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: TextField(
            onChanged: (val) {
              setState(() {
                _studentSearchQuery = val;
              });
            },
            decoration: const InputDecoration(
              hintText: 'Cari nama atau NIM mahasiswa...',
              hintStyle: TextStyle(fontSize: 12.5, color: AppColors.textLightGrey),
              prefixIcon: Icon(Icons.search_rounded, color: AppColors.textGrey, size: 20),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
        ),
        const SizedBox(height: 14),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total Terdaftar: ${filtered.length} Mahasiswa',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
            ),
          ],
        ),
        const SizedBox(height: 10),

        ...filtered.map((s) => CustomCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      s.avatarText,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.name,
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.textDark),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'NIM: ${s.nim} • ${s.major}',
                          style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey),
                        ),
                      ],
                    ),
                  ),
                  const CustomBadge(
                    label: 'Aktif',
                    textColor: AppColors.greenActive,
                    backgroundColor: AppColors.greenLight,
                  ),
                ],
              ),
            )),
      ],
    );
  }
}

